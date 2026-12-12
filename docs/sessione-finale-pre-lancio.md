# Sessione finale pre-lancio

Ambiente: Netlify privato endearing-capybara-2a31b9 e Supabase Angel Test Ripristino. Zero spese o inviti. Nessuna operazione sul sito o database originali. Aprire una sola sessione coordinata dopo la preparazione tecnica, con due dispositivi e tre identità fittizie (proprietario, custode, estraneo), più un amministratore di prova separato ove autorizzato. Registrare esclusivamente esito, versione, ora, dispositivo e ID fittizi; omettere credenziali, link firmati e dati personali.

| Priorità | Blocco | Preparazione e dipendenze | Prova o decisione attesa |
|---|---|---|---|
| P0 | 3 · Percorsi e isolamento | Preparare account separati, profilo custode, animale e foto fittizia. Verificare che il build punti al solo backend di test. | Proprietario crea prenotazione; custode la gestisce; chat, notifiche e recensione seguono il flusso. Estraneo non legge né modifica. Solidale passa da revisione a moderazione sotto ruolo corretto. Verificare upload, download, firma, diniego e rimozione via API. Provare diniego amministrativo e accesso positivo con ruolo limitato. |
| P0 | 5 · Cancellazione e ripristino | Integrare lo storico minimo nello schema reale, predisporre procedura idempotente e ambiente isolato per il ripristino separato di Auth e file. Riutilizzare le identità dopo i percorsi del blocco 3. | Con prenotazione ancora attiva, validare gestione controllata. Account chiuso: Data API, Storage e notifica WebSocket verificati con sessione già aperta e token precedente. La controparte mantiene solo lo storico concordato. Backup precedente, registro cancellazioni e file vengono ripristinati in isolamento; controllare account assente e file di controllo leggibile prima della riapertura. |
| P1 | 6 · Telefoni e capacità | Predisporre Android e iPhone già disponibili e due sessioni Netlify autorizzate. Rilevare contatori di banda, Storage e Auth prima e dopo la sessione, senza traffico artificiale. | Installazione, avvio dall’icona, offline e ripresa, aggiornamento, tastiera e leggibilità; un percorso essenziale per telefono. Registrare delta delle quote e tempo di assistenza. |
| P1 | 4 · Titolare e assistenza | Predisporre testi e modello di registro minimo. Questa parte procede in parallelo con 3, 5 e 6. | Confermare titolare, unico recapito operativo accessibile fuori dall’account e responsabili di assistenza e moderazione. Provare con messaggio fittizio solo dopo autorizzazione del recapito. Revisione giuridica di testi e conservazione separata dal collaudo tecnico. |
| P2 | 7 · Beta | Usare la scheda segnalazioni e il programma beta già pronti. Dipende da percorsi critici, privacy e capacità. | Nella sessione confermare candidati, ruoli, canale e copertura minima per comune. La beta reale resta un’attività successiva soggetta ad autorizzazione distinta. |
| P2 | 8 · Decisione di lancio | Preparare la decisione usando risultati dei blocchi 3–7 e il rollback privato già collaudato. | Registrare versione, area e data solo dopo approvazione, con responsabile, soglie di arresto e rollback. Nessuna pubblicazione nella sessione. |

Ordine della sessione: accesso privato e verifica versione → percorsi con ruoli → prove mobile → cancellazione del solo account fittizio → esame esiti e decisioni. Per ogni prova registrare «superata», «fallita» o «non eseguita», allegando l’evidenza. Una prova SQL non sostituisce UI, API o WebSocket. Un esito locale non prova lo staging ospitato. Un blocco si chiude solo quando sono soddisfatti tutti i criteri del piano operativo.

Rilevazione iniziale dello staging: 15.275.699 byte database; zero oggetti e byte Storage secondo i metadati; zero bucket pubblici. Misura puntuale, non misura di egress o capacità mensile.

## Sequenza manuale aggiornata

1. Aprire il Netlify privato con le sessioni già autorizzate. Sulla prenotazione esistente verificare solo i nomi e i comuni corretti, i nomi in chat e la notifica non letta dopo un unico nuovo messaggio fittizio. Ricerca, invio, ricezione e accettazione già superati.
2. Usare una custodia di prova conclusa, da predisporre prima della sessione, per il percorso recensione dalla UI. Usare una foto sintetica per upload, visualizzazione consentita, diniego all’estraneo e rimozione concordata. Usare un ruolo amministrativo di prova autorizzato per moderare un annuncio Solidale di prova e controllare il diniego all’utente ordinario.
3. Su Android e iPhone già disponibili verificare installazione, avvio, offline, ripresa, aggiornamento, accessibilità e un percorso essenziale. Rilevare contatori prima e dopo.
4. Solo dopo i percorsi precedenti, provare la chiusura dell’account fittizio e la perdita di accesso nella sessione già aperta, quando l’orchestrazione definitiva sarà pronta. Conservare il risultato dello storico di controparte e del restore con schema applicativo integrato.
5. Chiudere con le decisioni su titolare, recapiti, revisione giuridica, beta e criteri di lancio. La beta reale e il lancio sono attività successive con autorizzazioni distinte.

## Sessione conclusiva MVP del titolare

1. Caricare il pacchetto aggiornato nel progetto Netlify privato esistente. Confermare versione e Private. Controllo esterno di diniego per il nuovo deploy.
2. Sulla prenotazione e sui due account fittizi esistenti, verificare solo nome/comune, nome in chat e notifica non letta di un nuovo messaggio. Verificare foto privata e diniego a un estraneo se la funzione resta abilitata. Usare Android e iPhone già disponibili per un percorso essenziale e leggibilità.
3. Con un account fittizio dedicato inviare la richiesta di chiusura dall’Area personale, conservare il riferimento, poi far eseguire all’operatore la procedura del caso semplice e verificare esito e accesso residuo. Provare il recapito per chi non accede quando approvato. Il restore integrato è già superato.

La decisione sull’accesso gratuito e privato per più partecipanti resta separata dalla sessione del titolare. Nessun invito durante il collaudo.

## Checklist definitiva MVP per il via libera alla beta privata

Questa checklist sostituisce le liste di prove manuali precedenti ai fini della beta. Usare soltanto dati fittizi fino al via libera. Nessuna ripetizione del ripristino, del rollback Netlify e dei percorsi di prenotazione, chat e notifiche già confermati.

- [ ] **Un’unica sessione sul sito ospitato.** Verificare un percorso essenziale e leggibilità su Android e iPhone già disponibili. Con un account fittizio dedicato inviare la richiesta di chiusura dall’Area personale e comunicare solo il riferimento all’operatore. L’operatore verifica ricezione, chiusura del caso semplice e accesso residuo. Se le foto restano abilitate, confermare una sola volta il diniego API sullo staging con il ruolo custode, senza comunicare token o URL firmati.
- [ ] **Titolare e assistenza.** Confermare titolare, recapiti raggiungibili anche da chi è fuori dall’account e responsabile per assistenza e privacy. Provare il recapito approvato con un caso fittizio. Far verificare e approvare testi, tempi di conservazione e trattamento dei dati condivisi prima di utenti reali.
- [ ] **Accesso e autorizzazione del gruppo.** Netlify Free Private resta riservato al Team Owner. Prima di invitare utenti, verificare un accesso privato gratuito per il gruppo con permessi limitati, decidere partecipanti, ruoli e perimetro del pilota, quindi dare via libera esplicito agli inviti. Nessuna apertura pubblica.

Il controllo automatico locale resta attivo sul ramo di prova per modifiche ai file del frontend, al collaudo e al SQL. Quando cambia lo schema di prova, aggiornare la copia strutturale usata dai test. Il collaudo avvia solo istanze effimere con dati fittizi.

## Blocco 5 — prova ospitata dedicata

Usare esclusivamente `angel-chiusura-test@example.invalid` in Angel Test Ripristino. Il controllo iniziale ha confermato che l’account manca. Crearlo da Authentication → Users → Add user → Create new user, con conferma automatica se disponibile, senza invito e senza privilegi applicativi. La password temporanea resta nella sessione del titolare. Il connettore disponibile non espone l’Auth Admin API per creare l’account in modo supportato.

1. Accedere come account dedicato sul Netlify privato. Mantenere aperta l’Area personale e avviare il seguente osservatore nella console; non copiare il token né i contenuti delle notifiche.
2. Quando la console indica SUBSCRIBED, l’operatore inserisce nello staging una notifica marcatore B5-PRE solo per l’account dedicato. Attendere il riscontro positivo. L’identità dispone così di una connessione attiva prima della chiusura.
3. Dall’interfaccia, inviare la richiesta di chiusura. Comunicare soltanto il riferimento della richiesta. L’operatore verifica corrispondenza, account fittizio, assenza di prenotazioni o dipendenze condivise e il percorso di blocco previsto, quindi inietta il marcatore B5-POST prima della finalizzazione.
4. Appurare che la connessione già aperta non riceva B5-POST. In parallelo l’operatore verifica lato database l’avvenuto inserimento del marcatore, e usa un destinatario fittizio di controllo se necessario a distinguere un diniego da un errore della connessione. Controllare anche il diniego Data API con la sessione precedente. Finalizzare soltanto l’account dedicato, poi verificare il diniego di un nuovo accesso. I collaudi già superati in isolamento non vanno ripetuti.

```js
(async () => {
  const db = supabaseClient;
  if (location.hostname !== 'endearing-capybara-2a31b9.netlify.app' ||
      db.supabaseUrl !== 'https://fhlommbvycoqxcxfyjrf.supabase.co') {
    return console.log('Ambiente di prova non riconosciuto');
  }
  const { data: { user }, error } = await db.auth.getUser();
  if (error || user?.email !== 'angel-chiusura-test@example.invalid') {
    return console.log('Serve l’account fittizio dedicato');
  }
  db.channel('b5-prova-' + crypto.randomUUID())
    .on('postgres_changes', {
      event: 'INSERT', schema: 'public', table: 'notifiche',
      filter: 'utente_id=eq.' + user.id
    }, ({ new: row }) => {
      if (['B5-PRE', 'B5-POST'].includes(row.messaggio)) console.log(row.messaggio);
    })
    .subscribe(status => console.log('B5 canale', status));
})();
```

Per l’operatore: verificare tipo consentito e trigger prima di inserire i marcatori. Le prove ospitate e la decisione sulle eccezioni ai dati condivisi restano aperte. Nessun costo o invito; database originale intatto.

## Blocco 6 — collaudo fisico e lettura dei consumi

Usare solo lo [staging privato](https://endearing-capybara-2a31b9.netlify.app/) e gli account fittizi esistenti. I test automatizzati Chromium/WebKit e la baseline sono già acquisiti. Rimangono i tre riscontri della roadmap.

1. **Android (Chrome).** Aprire il sito in una scheda normale e accedere con un account fittizio. Menu ⋮ → Aggiungi a schermata Home → Installa, se offerto. Avviare dall’icona, aprire Area personale → Prenotazioni e una scheda fittizia esistente, verificando leggibilità e navigazione senza modifiche. Spegnere temporaneamente la rete, verificare che lo stato offline sia comprensibile e che nessun dato riservato venga servito dalla cache; riattivare la rete e verificare la ripresa. Annotare se il sistema propone soltanto un collegamento. Non forzare un nuovo deploy per simulare un aggiornamento già verificato in CI.
2. **iPhone (Safari).** Usare un iPhone già disponibile o prestato, con il titolare del team alla tastiera e senza condividere credenziali. Aprire lo stesso sito in Safari → Condividi → Aggiungi alla schermata Home → Apri come app web, se presente. Ripetere solo il breve percorso di lettura e offline/ripresa. Nessun App Store o servizio a pagamento. Se non è disponibile un iPhone, la verifica fisica resta aperta.
3. **Consumi.** Prima e dopo la sessione rilevare piano, periodo e crediti Netlify da Usage & billing → Credit balance, tagliando dati non pertinenti; nell'organizzazione Supabase → Usage selezionare il progetto di prova per egress e verificare gli utenti attivi nel periodo. Quando disponibile registrare anche l’aggregato dell’organizzazione che consuma la quota. Annotare minuti effettivi di supporto. Se i contatori sono arrotondati o si aggiornano a intervalli, registrare «nessuna variazione visibile» o «aggiornamento in attesa» e non dedurre traffico zero. Nessun carico artificiale.

Lettura in sola lettura del 12 dicembre 2026: 15.947.443 byte PostgreSQL, 2 oggetti Storage per 211.645 byte da metadati, 0 bucket pubblici, 2 account Auth esistenti. Rispetto alla baseline: +671.744 byte PostgreSQL e +211.645 byte in Storage. Questa differenza misura lo spazio nel tempo, non il consumo attribuibile alla sessione. Gli account esistenti non equivalgono a utenti attivi mensili. Il saldo Netlify precedentemente riportato di 209 crediti non è una lettura corrente.

[Chrome Android](https://support.google.com/chrome/answer/9658361?co=GENIE.Platform%3DAndroid) · [Safari iPhone](https://support.apple.com/en-ie/guide/iphone/iphea86e5236/27/ios/27) · [Utilizzo Netlify](https://docs.netlify.com/manage/billing/billing-for-credit-based-plans/monitor-usage-for-credit-based-plans/) · [Utilizzo Supabase](https://supabase.com/docs/guides/platform/manage-your-usage/egress)

### Android Honor — esito e correzione manifest

Verificati su dispositivo fisico: accesso, scorciatoia Home, autenticazione Custode Test, consultazione prenotazioni, offline e ripresa. Chrome segnala PWA non installabile. I risultati positivi non vanno ripetuti. Il criterio Android resta parziale per la prova di installazione nativa.

Il 401 già osservato senza cookie è coerente con Netlify Private. Il markup non includeva `crossorigin="use-credentials"`: il caricamento del manifest protetto richiede l’attributo anche sullo stesso origin. Correzione sul ramo di prova, da distribuire esclusivamente sul Netlify privato. Verificare solo manifest HTTP 200 con sessione Netlify, 401 senza sessione, risposte delle icone e comando Installa su Chrome Android. Se il manifest continua a fallire, distinguere cookie/sessione dalla configurazione PWA prima di qualsiasi altra modifica. Non allentare Private e non aggiungere bypass per gli asset.

Consumi iniziali comunicati dal titolare: Netlify 194,2 crediti; Supabase staging egress 0,003 GB e 4 utenti attivi mensili. Resta la rilevazione finale e il tempo di assistenza. I consumi iniziali sono quelli riportati dal titolare, senza nuovo traffico di prova.

[Requisiti del manifest autenticato](https://developer.mozilla.org/en-US/docs/Web/Progressive_web_apps/Manifest)
