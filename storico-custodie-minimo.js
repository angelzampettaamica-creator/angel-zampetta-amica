(() => {
  if (location.hostname !== 'endearing-capybara-2a31b9.netlify.app') return;
  const section = document.getElementById('storico-minimo');
  const status = document.getElementById('storico-minimo-esito');
  const list = document.getElementById('storico-minimo-lista');
  const labels = new Map([
    ['completata', 'Custodia completata'],
    ['rifiutata', 'Richiesta rifiutata'],
    ['annullata', 'Custodia annullata'],
    ['non_svolta', 'Custodia non svolta']
  ]);

  async function load() {
    try {
      const { data: sessionData, error: sessionError } = await db.auth.getSession();
      if (sessionError || !sessionData?.session) return;
      section.hidden = false;
      status.textContent = 'Caricamento…';
      const { data, error } = await db.rpc('storico_custodie_minimo');
      if (error || !Array.isArray(data)) throw new Error('Storico non disponibile');
      list.replaceChildren();
      for (const { stato } of data) {
        const label = labels.get(stato);
        if (!label) continue;
        const entry = document.createElement('li');
        entry.textContent = label;
        list.append(entry);
      }
      status.textContent = list.childElementCount ? '' : 'Nessuna custodia nello storico essenziale.';
    } catch {
      status.textContent = 'Storico essenziale non disponibile.';
    }
  }

  void load();
})();
