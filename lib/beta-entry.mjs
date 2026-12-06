const entryScript = String.raw`
const settings = JSON.parse(document.getElementById('settings').textContent);
const form = document.querySelector('form');
const status = document.querySelector('output');
const tokens = new URLSearchParams(location.hash.slice(1));
const recovering = tokens.get('type') === 'recovery' && !!tokens.get('access_token');
const recoveryToken = recovering ? tokens.get('access_token') : '';
history.replaceState(null, '', location.pathname);
if (recovering) {
  form.email.required = false;
  form.email.closest('label').hidden = true;
  form.password.autocomplete = 'new-password';
  form.querySelector('button').textContent = 'Salva nuova password';
}
form.addEventListener('submit', async (event) => {
  event.preventDefault();
  const button = form.querySelector('button');
  button.disabled = true;
  status.textContent = '';
  try {
    const headers = { apikey: settings.key, 'content-type': 'application/json' };
    if (recovering) {
      const session = await fetch('/__beta/session', {
        method: 'POST', headers: { authorization: 'Bearer ' + recoveryToken },
      });
      if (!session.ok) throw new Error();
      try {
        const response = await fetch(settings.url + '/auth/v1/user', {
          method: 'PUT', headers: { ...headers, authorization: 'Bearer ' + recoveryToken },
          body: JSON.stringify({ password: form.password.value }),
        });
        if (!response.ok) throw new Error();
      } finally {
        await fetch('/__beta/session', { method: 'DELETE' });
      }
      location.replace('/__beta/ingresso?recuperato=1');
      return;
    }
    const response = await fetch(settings.url + '/auth/v1/token?grant_type=password', {
      method: 'POST', headers,
      body: JSON.stringify({ email: form.email.value, password: form.password.value }),
    });
    if (!response.ok) throw new Error();
    const session = await response.json();
    const access = await fetch('/__beta/session', {
      method: 'POST', headers: { authorization: 'Bearer ' + session.access_token },
    });
    if (!access.ok) throw new Error();
    session.expires_at = Math.floor(Date.now() / 1000) + session.expires_in;
    localStorage.setItem(settings.storageKey, JSON.stringify(session));
    location.replace('/');
  } catch {
    status.textContent = 'Accesso o aggiornamento non riuscito. Riprova o contatta l’assistenza.';
  } finally {
    button.disabled = false;
  }
});
`;

export function betaEntry({ url, key, storageKey }) {
  const backend = new URL(url).origin;
  if (!/^https:\/\/[a-z0-9-]+\.supabase\.co$/.test(backend) &&
      backend !== 'http://127.0.0.1:54321') throw new Error('Backend beta non valido');
  const nonce = crypto.randomUUID();
  const settings = JSON.stringify({ url: backend, key, storageKey }).replaceAll('<', '\\u003c');
  const html = `<!doctype html><html lang="it"><head><meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1"><title>Accesso beta Angel</title></head>
  <body><main><h1>Accesso beta Angel</h1><form>
  <label>Email <input type="email" name="email" autocomplete="username" required></label>
  <label>Password <input type="password" name="password" autocomplete="current-password" required></label>
  <button>Accedi</button><output role="status"></output></form>
  <p>Per recuperare l’accesso, contatta chi gestisce la beta.</p></main>
  <script nonce="${nonce}" type="application/json" id="settings">${settings}</script>
  <script nonce="${nonce}">${entryScript}</script></body></html>`;
  return new Response(html, { headers: {
    'content-type': 'text/html; charset=utf-8',
    'cache-control': 'private, no-store',
    'referrer-policy': 'no-referrer',
    'x-robots-tag': 'noindex, nofollow',
    'content-security-policy': `default-src 'none'; script-src 'nonce-${nonce}'; connect-src 'self' ${backend}; base-uri 'none'; frame-ancestors 'none'; form-action 'none'`,
  } });
}
