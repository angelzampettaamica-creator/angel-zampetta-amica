'use strict';

function bind(id, output, render) {
  const form = document.getElementById(id);
  const status = document.getElementById(output);
  form.addEventListener('submit', async event => {
    event.preventDefault();
    const button = form.querySelector('button');
    button.disabled = true;
    status.textContent = '';
    try {
      const result = await fetch('/.netlify/functions/contact', {
        method: 'POST',
        headers: { 'content-type': 'application/json' },
        body: JSON.stringify({ action: id, ...Object.fromEntries(new FormData(form)) }),
      });
      if (result.status === 429) status.textContent = 'Troppi tentativi. Riprova più tardi.';
      else if (result.status === 404) status.textContent = 'Codice non riconosciuto o scaduto.';
      else if (!result.ok) status.textContent = 'Richiesta non riuscita. Riprova più tardi.';
      else {
        status.textContent = render(await result.json());
        form.reset();
      }
    } catch { status.textContent = 'Connessione non disponibile.'; }
    finally { button.disabled = false; }
  });
}
bind('submit', 'submitted', data => 'Richiesta ricevuta. Conserva questo codice e non condividerlo: ' + data.receipt);
bind('read', 'answer', data => data.response ?? 'Risposta non ancora disponibile.');
