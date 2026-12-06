# Beta privata con l’infrastruttura esistente

Approvati 8 partecipanti per 10 giorni. Date, partecipanti e inviti da autorizzare separatamente. Nessuna modifica di configurazione prevista in questa valutazione.

## Esito

Con Netlify Free in modalità Private, il controllo Netlify ammette il solo Team Owner prima che Angel possa autenticare i visitatori. Una lista Supabase non estende l’accesso a quel deploy. Il sito attuale resta Private. Per un gruppo autonomo, l’opzione da verificare prima di Cloudflare è un secondo progetto Netlify nello stesso piano Free, se disponibile entro le quote, con una pagina di accesso essenziale raggiungibile pubblicamente e l’intero contenuto beta protetto da una Edge Function. La futura creazione del progetto e l’eventuale visibilità tecnica necessaria richiedono approvazione separata. Il progetto attuale non va reso pubblico. Il progetto di prova Supabase esistente resta l’unico backend, senza aggiungere partecipanti al team amministrativo.

## Disegno da provare in locale

- Accesso Angel su invito. Preferire per otto utenti il provisioning amministrativo da parte dell’operatore, con registrazione pubblica disabilitata solo sul backend di prova dopo autorizzazione. Un hook Before User Created con allowlist è l’alternativa se occorre consentire l’autoregistrazione. È disponibile sul piano Free. La consegna iniziale e il recupero devono avere un canale autorizzato: il mittente integrato Supabase è limitato ai membri del team, quindi testare prima un flusso di link monouso generati dall’amministrazione e trasmessi su canale individuale approvato. Nessuna chiave amministrativa nel frontend.
- Associare a ogni utente Auth una riga di ammissione non modificabile dal partecipante, con ruolo e termine. Il server valida la sessione e lo stato attuale dell’ammissione ad ogni accesso. Usare una sessione protetta e nessuna cache condivisa per contenuti riservati. Il login neutro è il solo contenuto pubblico deliberato. Proteggere anche file, percorsi diretti, permalink e anteprime. Un errore del controllo deve negare l’accesso.
- Proteggere la Data API e le RPC con controlli server-side indipendenti dall’Edge Function. Verificare regole equivalenti per Storage e notifiche Realtime. Mantenere RLS e limitare la durata dei link firmati. Revocare l’ammissione e le sessioni di rinnovo al ritiro o a T+10, e verificare che una sessione precedente e un nuovo accesso siano respinti.
- Collaudo in ordine: identità ammessa, identità estranea, accesso anonimo, scadenza, revoca con token già emesso, link e permalink diretti, recupero account. Solo dopo un test con contenuto neutro sul nuovo progetto e verifica delle quote autorizzare la copia beta. Usare deploy che includa davvero la Edge Function, con CLI o integrazione Git, e verificare che non esistano deploy accessibili con i soli file statici.

## Criterio di scelta

Preferire Netlify Free esistente se la verifica conferma configurazione, accessi e budget. I crediti Free sono limitati e senza ricarica automatica. Se l’accesso esterno non è fattibile senza spese o senza esporre contenuti, usare sessione guidata sull’hosting corrente. Cloudflare resta un’alternativa, senza avviare onboarding.

[Visibilità Netlify](https://docs.netlify.com/manage/security/secure-access-to-sites/project-visibility/) · [Dichiarazioni Edge](https://docs.netlify.com/build/edge-functions/declarations/) · [Limiti del piano](https://docs.netlify.com/manage/accounts-and-billing/billing/billing-for-credit-based-plans/credit-based-pricing-plans/) · [Auth Hooks Supabase](https://supabase.com/docs/guides/auth/auth-hooks) · [Piano beta](beta-privata-10-giorni.md)

## Implementazione sul ramo di prova

Il workflow dedicato avvia una pila Supabase locale con lo schema Angel. La migrazione di collaudo aggiunge ammissioni per UUID, date di validità e revoca. Applica la barriera a Data API, Storage e lettura delle notifiche. I file Edge e ingresso sono in `docs/test` e richiedono un progetto Netlify separato per un futuro collaudo ospitato. Il recupero amministrativo genera un link individuale senza invio di email. Il canale di consegna ai partecipanti resta da autorizzare. Il saldo reale si controlla in Netlify Team → Usage & billing. Il controllo completo sui domini e permalink Netlify e su connessioni Realtime già aperte resta da eseguire.
