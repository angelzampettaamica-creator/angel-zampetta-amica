# Accesso alla beta privata e decisioni da approvare

## Soluzione proposta

Usare un ambiente beta separato, Cloudflare Workers Free con URL HTTPS workers.dev e Cloudflare Access Zero Trust Free. Nessun dominio da acquistare. Access protegge sia l’URL del Worker sia eventuali anteprime. Usare una lista esplicita di indirizzi autorizzati con codice email monouso. Disattivare le anteprime se non servono e verificare che nessuna variante dell’URL serva il frontend senza autenticazione. I partecipanti non ricevono ruoli amministrativi Netlify, Cloudflare o Supabase. Il Netlify corrente rimane Private.

Il piano Access Free è indicato per un piccolo gruppo, fino a 50 utenti secondo Cloudflare. L’onboarding richiede dati di pagamento anche sul piano gratuito; Cloudflare indica che la scelta Free non comporta addebiti. Nessun dato di pagamento inserito e nessun servizio attivato. Prima di procedere serve la decisione del titolare su questo passaggio. Se i dati di pagamento sono esclusi, la modalità immediata a costo zero è una sessione guidata dal titolare sul Netlify esistente. Non è accesso remoto autonomo per il gruppo. Netlify Free Private limita la visione al Team Owner e Tailscale Personal è riservato all’uso non commerciale.

## Configurazione dopo approvazione

1. Creare un ambiente neutro separato, configurare Access e verificare diniego anonimo, diniego per indirizzo fuori lista e accesso per identità di controllo. Caricare il pacchetto beta solo dopo questi controlli.
2. Ricostruire il pacchetto per il nuovo hostname. Verificare che il frontend continui a usare esclusivamente Angel Test Ripristino. Sostituire anche il controllo hostname del modulo chiusura e dello storico e predisporre le callback Auth del solo progetto di prova, con URL esatti. Le prove Netlify già effettuate restano valide per il Netlify privato.
3. Separare Access, che protegge l’hosting, da Auth di Angel, che controlla i ruoli applicativi. Il mittente integrato Supabase è limitato ai membri del team, quindi verificare una modalità di creazione e recupero per gli esterni prima degli inviti. Nessun partecipante va aggiunto al team Supabase. Provare revoca dell’accesso e controllare i limiti del piano Free.
4. Approvare gruppo, durata, ruoli e inviti in un passaggio distinto. Nessun invitato, accesso aperto o distribuzione in questa fase.

## Approvazioni da raccogliere

| Decisione del titolare | Da sottoporre a verifica giuridica |
|---|---|
| Indicare titolare o denominazione e recapito privacy e assistenza, raggiungibile anche fuori dall’account | Contenuto, modalità e tempestività delle risposte sui diritti e delle informazioni fornite agli utenti |
| Nominare chi tratta richieste, moderazione, controversie e incidenti, con sostituto e accessi limitati | Ruoli privacy, accordi con Netlify, Supabase, Cloudflare e fornitore email, trasferimenti e misure |
| Approvare finalità operative della beta, gruppo, durata, canali e modalità di revoca | Basi giuridiche, destinatari, informativa e condizioni della beta |
| Approvare criteri per chiusura account, storico indispensabile per l’altra parte e sospensione per prenotazioni attive o controversie | Uso di anonimizzazione effettiva, limiti su chat, recensioni, foto ed evidenze condivise, obblighi ed eccezioni |
| Confermare i tempi proposti solo dopo revisione e decidere chi effettua riesame e cancellazione | Tempi per dati operativi, log, backup, registro richieste e prove; trattamento dei ripristini e delle eccezioni |
| Confermare il canale gratuito di accesso e autorizzare separatamente i singoli inviti | Adeguatezza della separazione tra identità di accesso e account applicativi e trattamento delle email |

[Cloudflare Access per Workers](https://developers.cloudflare.com/workers/configuration/cloudflare-access/) · [Onboarding Zero Trust](https://developers.cloudflare.com/cloudflare-one/setup/) · [PIN monouso](https://developers.cloudflare.com/cloudflare-one/integrations/identity-providers/one-time-pin/) · [Visibilità Netlify](https://docs.netlify.com/manage/security/secure-access-to-sites/project-visibility/) · [SMTP Supabase](https://supabase.com/docs/guides/auth/auth-smtp) · [Procedure privacy e assistenza](operativita-privacy-assistenza.md) · [Cancellazione e termini proposti](cancellazione-account-gdpr.md)
