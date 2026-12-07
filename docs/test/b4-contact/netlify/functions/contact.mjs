import { createHash, createHmac, randomBytes } from 'node:crypto';

const backend = 'https://fhlommbvycoqxcxfyjrf.supabase.co';
const headers = { 'cache-control': 'private, no-store', 'referrer-policy': 'no-referrer',
  'x-content-type-options': 'nosniff', 'x-robots-tag': 'noindex, nofollow' };
const json = (body, status) => Response.json(body, { status, headers });

export function contact({ origin, hmac, key, rpcFetch = fetch }) {
  return async (request, context) => {
    if (!origin || !hmac || hmac.length < 32 || !key || !context.ip) return json({}, 503);
    if (new URL(request.url).origin !== origin ||
        request.headers.get('origin') !== origin) return json({}, 403);
    if (request.method !== 'POST') return json({}, 405);
    if (request.headers.get('content-type')?.split(';')[0] !== 'application/json') return json({}, 415);
    if (!request.body) return json({}, 400);
    const reader = request.body.getReader();
    let size = 0;
    const chunks = [];
    let body;
    try {
      for (;;) {
        const { done, value } = await reader.read();
        if (done) break;
        size += value.byteLength;
        if (size > 8192) { await reader.cancel(); return json({}, 413); }
        chunks.push(value);
      }
      body = JSON.parse(new TextDecoder('utf-8', { fatal: true }).decode(Buffer.concat(chunks)));
    } catch { return json({}, 400); }
    const action = body?.action;
    if (action !== 'submit' && action !== 'read') return json({}, 400);
    const submit = action === 'submit';
    const message = typeof body.message === 'string' ? body.message.trim() : '';
    if (submit && (!['privacy', 'assistenza'].includes(body.category) ||
        message.length < 10 || message.length > 1500 || body.website !== '')) return json({}, 400);
    if (!submit && (typeof body.receipt !== 'string' || !/^[\w-]{43}$/.test(body.receipt))) return json({}, 400);
    const receipt = submit ? randomBytes(32).toString('base64url') : body.receipt;
    try {
      const bucket = createHmac('sha256', hmac).update(action + ':' + context.ip).digest('hex');
      const response = await rpcFetch(backend + '/rest/v1/rpc/b4_contact_api', {
        method: 'POST', redirect: 'error', signal: AbortSignal.timeout(3500),
        headers: { apikey: key, authorization: 'Bearer ' + key, 'content-type': 'application/json' },
        body: JSON.stringify({ p_action: action, p_hash: createHash('sha256').update(receipt).digest('hex'),
          p_bucket: bucket, p_category: submit ? body.category : null, p_message: submit ? message : null }),
      });
      if (!response.ok) return json({}, 503);
      const result = await response.json();
      if (result.status === 429) return json({}, 429);
      if (submit && result.status === 201) return json({ receipt }, 201);
      if (!submit && result.status === 200) return json({ response: result.response }, 200);
      if (!submit && result.status === 404) return json({}, 404);
    } catch { return json({}, 503); }
    return json({}, 503);
  };
}

export default (request, context) => contact({
  origin: process.env.B4_CONTACT_ORIGIN,
  hmac: process.env.B4_CONTACT_HMAC,
  key: process.env.B4_CONTACT_SERVICE_ROLE_KEY,
})(request, context);
