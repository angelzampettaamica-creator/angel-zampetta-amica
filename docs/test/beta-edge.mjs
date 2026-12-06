import { betaEntry } from './beta-entry.mjs';

const tokenFormat = /^[\w-]+\.[\w-]+\.[\w-]+$/;
const cookieName = '__Host-angel-beta';

function reply(status, message = null, headers = {}) {
  return new Response(message, { status, headers: { 'cache-control': 'private, no-store', ...headers } });
}

export function betaGate({ url, key, origin, storageKey, requestSupabase = fetch }) {
  async function allowed(token) {
    if (!tokenFormat.test(token)) return false;
    try {
      const result = await requestSupabase(new URL('/rest/v1/rpc/angel_beta_allowed', url), {
        method: 'POST',
        headers: { apikey: key, authorization: 'Bearer ' + token, 'content-type': 'application/json' },
        body: '{}',
        redirect: 'error',
        signal: AbortSignal.timeout(3500),
      });
      return result.ok && await result.json() === true;
    } catch {
      return false;
    }
  }

  return async (request, next) => {
    const target = new URL(request.url);
    if (target.origin !== origin) return reply(403, 'Accesso riservato');
    if (target.pathname === '/__beta/ingresso' && request.method === 'GET') {
      return betaEntry({ url, key, storageKey: storageKey ?? 'sb-' + new URL(url).hostname.split('.')[0] + '-auth-token' });
    }
    if (target.pathname === '/__beta/session') {
      if (request.headers.get('origin') !== origin) return reply(403, 'Accesso riservato');
      const attributes = '; Secure; HttpOnly; SameSite=Lax; Path=/; Max-Age=';
      if (request.method === 'DELETE') {
        return reply(204, null, { 'set-cookie': cookieName + '=' + attributes + '0' });
      }
      if (request.method !== 'POST') return reply(405);
      const token = request.headers.get('authorization')?.match(/^Bearer (.+)$/)?.[1] ?? '';
      if (!await allowed(token)) return reply(403, 'Accesso riservato');
      return reply(204, null, { 'set-cookie': cookieName + '=' + token + attributes + '3600' });
    }
    if (target.pathname === '/service-worker.js' || target.pathname === '/sw.js') return reply(404);
    const cookie = (request.headers.get('cookie') ?? '').split(';').map(value => value.trim())
      .find(value => value.startsWith(cookieName + '='));
    if (!await allowed(cookie?.slice(cookieName.length + 1) ?? '')) return reply(403, 'Accesso riservato');
    const response = await next();
    const headers = new Headers(response.headers);
    headers.set('cache-control', 'private, no-store');
    return new Response(response.body, { status: response.status, headers });
  };
}

export const config = { path: '/*', cache: 'manual' };
export default (request, context) => betaGate({
  url: Netlify.env.get('BETA_SUPABASE_URL'),
  key: Netlify.env.get('BETA_SUPABASE_PUBLISHABLE_KEY'),
  origin: Netlify.env.get('BETA_SITE_ORIGIN'),
})(request, () => context.next());
