(() => {
  if (location.hostname !== 'endearing-capybara-2a31b9.netlify.app') return;
  const panel = document.getElementById('richiesta-chiusura');
  const form = panel.querySelector('form');
  const button = form.querySelector('button');
  const status = panel.querySelector('[role="status"]');
  form.addEventListener('submit', async event => {
    event.preventDefault();
    if (button.disabled || !form.reportValidity()) return;
    button.disabled = true;
    status.textContent = 'Invio in corso…';
    try {
      const {data, error} = await supabaseClient.rpc('richiedi_chiusura_account');
      if (error || typeof data !== 'string') throw new Error('Invio non riuscito');
      status.textContent = 'Richiesta ricevuta. Riferimento: ' + data;
      form.reset();
    } catch {
      status.textContent = 'Richiesta non inviata. Accedi di nuovo e riprova.';
    } finally {
      button.disabled = false;
    }
  });
  panel.hidden = false;
})();
