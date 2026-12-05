(() => {
  const box = document.getElementById('installa-app');
  const button = document.getElementById('installa-pulsante');
  const instructions = document.getElementById('installa-istruzioni');
  const result = document.getElementById('installa-esito');
  const standaloneMode = window.matchMedia('(display-mode: standalone)');
  const standalone = () => standaloneMode.matches || navigator.standalone === true;
  let installPrompt;

  function updateInstallPanel() {
    if (box) box.hidden = standalone();
  }

  updateInstallPanel();
  standaloneMode.addEventListener?.('change', updateInstallPanel);

  if ('serviceWorker' in navigator && window.isSecureContext) {
    navigator.serviceWorker.register('./sw.js', { scope: './', updateViaCache: 'none' }).then(registration => {
      function announceUpdate() {
        if (!navigator.serviceWorker.controller || !registration.waiting || document.getElementById('aza-pwa-update')) return;
        const notice = document.createElement('p');
        notice.id = 'aza-pwa-update';
        notice.setAttribute('role', 'status');
        (document.querySelector('main') || document.body).prepend(notice);
        notice.textContent = 'Aggiornamento disponibile. Si attiverà quando chiuderai tutte le finestre di Angel e riaprirai l’app.';
      }

      announceUpdate();
      function watchInstallation() {
        registration.installing?.addEventListener('statechange', announceUpdate);
      }
      watchInstallation();
      registration.addEventListener('updatefound', watchInstallation);

      let lastCheck = Date.now();
      function checkForUpdate() {
        if (document.visibilityState !== 'visible' || !navigator.onLine || Date.now() - lastCheck < 30 * 60 * 1000) return;
        lastCheck = Date.now();
        registration.update().catch(() => {});
      }
      window.addEventListener('online', checkForUpdate);
      document.addEventListener('visibilitychange', checkForUpdate);
    }).catch(() => console.warn('Funzione offline non disponibile.'));
  }

  window.addEventListener('beforeinstallprompt', event => {
    if (!button || standalone()) return;
    event.preventDefault();
    installPrompt = event;
    button.textContent = 'Installa Angel Zampetta Amica';
  });

  window.addEventListener('appinstalled', () => {
    installPrompt = undefined;
    if (box) box.hidden = true;
  });

  button?.addEventListener('click', async () => {
    if (!installPrompt) {
      if (instructions) instructions.open = true;
      return;
    }
    const request = installPrompt;
    installPrompt = undefined;
    button.disabled = true;
    try {
      await request.prompt();
      const choice = await request.userChoice;
      if (result) result.textContent = choice.outcome === 'accepted'
        ? 'Installazione accettata.'
        : 'Puoi installarla anche dal menu del browser.';
      if (choice.outcome !== 'accepted' && instructions) instructions.open = true;
    } catch {
      if (instructions) instructions.open = true;
    } finally {
      button.disabled = false;
      updateInstallPanel();
    }
  });
})();
