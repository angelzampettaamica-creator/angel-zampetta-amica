import { betaGate } from '../../lib/beta-edge.mjs';

export function probe(request, next, read) {
  const path = new URL(request.url).pathname;
  if (request.method === 'GET' && path === '/') {
    const html = '<!doctype html><html lang="it"><meta charset="utf-8"><title>Collaudo HTTPS</title><h1>Collaudo HTTPS</h1><p>Ambiente tecnico di prova.</p></html>';
    return new Response(html, { headers: { 'content-type': 'text/html; charset=utf-8',
      'cache-control': 'private, no-store', 'x-robots-tag': 'noindex, nofollow',
      'x-angel-beta-probe': 'edge' } });
  }
  const url = read('BETA_SUPABASE_URL');
  const key = read('BETA_SUPABASE_PUBLISHABLE_KEY');
  const origin = read('BETA_SITE_ORIGIN');
  if (url !== 'https://fhlommbvycoqxcxfyjrf.supabase.co' ||
      !key?.startsWith('sb_publishable_') || !origin) {
    return new Response('Accesso riservato', { status: 403, headers: {
      'cache-control': 'private, no-store', 'x-angel-beta-probe': 'edge' } });
  }
  return betaGate({ url, key, origin })(request, next);
}

export default (request, context) =>
  probe(request, () => context.next(), name => Netlify.env.get(name));
