
# Fase 9 — Programma di beta testing a inviti

**Bozza operativa, 5 dicembre 2026.** Nessun partecipante invitato e nessuna raccolta avviata. La beta proposta usa un ambiente di prova separato, senza pagamenti, pubblicazione sul sito originale o appuntamenti reali di custodia.

## Gruppo, ruoli e calendario

Proposta: **9 partecipanti** per un ciclo di **5 giorni di prova**. I numeri sono una scelta organizzativa, non un impegno. Assegnare codici P01–P03, C01–C03 e A01–A03, senza pubblicare nominativi o recapiti. Un partecipante non usa due identità nello stesso flusso. Il fondatore mantiene il solo account con il ruolo fondatore; i profili amministratore e moderatore devono avere permessi distinti.

| Gruppo | Compiti assegnati |
| --- | --- |
| 3 proprietari | Registrarsi e recuperare l’accesso, creare animale fittizio, cercare custode, prenotare, scambiare messaggi, controllare notifiche, lasciare recensione e chiedere assistenza. |
| 3 custodi | Completare il profilo, impostare disponibilità e comune, accettare o rifiutare richieste, controllare annullamenti, chattare e verificare ciò che vedono utenti e parti. |
| 3 ruoli amministrativi | Fondatore, amministratore e moderatore con account distinti. Provare autorizzazioni positive e negative, segnalazioni e storico. Nessun accesso amministrativo al sito originale. |

Prima del ciclo, assegnare coppie P01/C01, P02/C02 e P03/C03. Prima giornata orientamento, accesso e profili; seconda e terza custodia, chat, notifiche e recensioni; quarta Solidale, amministrazione, privacy e mobile; quinta ripetizione dei problemi risolti e riepilogo. Usare almeno un Android con Chrome, un iPhone con Safari e un desktop. Annotare browser, sistema e viewport senza seriali o identificatori di dispositivo.

Usare nomi, animali, foto, date e conversazioni fittizi. Nessun indirizzo di casa, recapito personale nel prodotto, pagamento, appuntamento reale o immagine di terzi. Per iscrizione e recupero usare solo caselle di test controllate. Le foto di collaudo sono immagini sintetiche. Non copiare dati dal database originale.

## Scenari da svolgere

Priorità **critica** indica un flusso che deve passare per ampliare la beta. Accettazione, rifiuto e conclusione usano richieste distinte. Per una custodia già terminata usare una fixture datata in prova, senza cambiare l’orologio di produzione o aspettare la fine di una custodia reale.

| ID e ruolo | Azione | Risultato osservabile | Priorità |
| --- | --- | --- | --- |
| B01 · tutti | Registrazione, conferma email, login, logout e recupero password. Provare link usato/scaduto, rete lenta e doppio invio. | Email raggiunge la casella di prova; callback resta sull’host di prova; password precedente respinta; errori comprensibili, nessuna duplicazione. | Critica |
| B02 · P/C | Compilare i profili, aggiornare comune e foto, creare l’animale fittizio e impostare indisponibilità del custode. | Validazione corretta, dati persistenti al rientro e visibilità limitata al ruolo; date occupate segnalate. | Critica |
| B03 · P01/C01 | Cercare custode, inviare richiesta, accettarla, poi annullare prima del giorno di inizio. | Stati coerenti su entrambi i dispositivi, notifiche corrette, aggiornamento della disponibilità e storico verificabile. | Critica |
| B04 · P02/C02 | Usare una seconda richiesta per rifiuto; tentare l’accesso col codice P03 senza essere parte. | Il rifiuto raggiunge il proprietario. L’estraneo non vede dettagli, notifiche o azioni. | Critica |
| B05 · P03/C03 | Concludere la custodia fittizia trascorsa, pubblicare recensione, tentare un doppio invio e recensione anticipata. | Conclusione riservata al ruolo previsto. Un solo voto accettato, recensione anticipata respinta e cronologia leggibile. | Critica |
| B06 · coppie e terzo utente | Inviare e ricevere messaggi, riaprire la conversazione, leggere le notifiche; provare l’accesso come estraneo con i normali percorsi dell’app. | Messaggi e notifiche visibili solo agli aventi diritto; lettura e cronologia conservate; nessun invio implicito durante la disconnessione. | Critica |
| B07 · P/C + moderatore | Pubblicare annuncio, verificare invisibilità prima della revisione, approvarlo, commentarlo, segnalarlo e chiuderlo. | Stati e visibilità corretti, commento moderabile, esito motivato, annuncio risolto escluso dalla bacheca normale. | Critica |
| B08 · A01/A02/A03 + iscritto | Provare accesso al pannello, moderazione, assistenza e storico; replicare una vista con permesso non concesso. | Accessi coerenti con ruoli, azioni registrate e diniego a chi non ha permessi. Nessun dato di produzione presente. | Critica |
| B09 · P/C/A | Aprire assistenza da una prenotazione e provare richiesta di cancellazione con account fittizio. | Ticket collegato e conferma chiara. L’effettiva cancellazione, se implementata nel test, va controllata su account, accessi, dati e file; una semplice presa in carico non vale come PASS. | Critica per l’apertura con dati reali |
| B10 · Android/iPhone | Installare via browser, avviare dall’icona, perdere rete, premere Riprova e riaprire dopo un aggiornamento. | Icona e avvio riconoscibili, fallback corretto, ripresa online e aggiornamento alla riapertura senza azioni duplicate. | Critica per distribuzione PWA |
| B11 · P/C e terzo utente | Usare foto fittizie nelle funzioni consentite; provare download, URL firmato e rimozione dall’account titolare e da uno estraneo. | Upload e download previsti funzionano; estraneo e anonimo non leggono né alterano foto private; esito documentato sulla configurazione reale di prova. | Critica |

Per ogni scenario registrare **PASS, FAIL, BLOCCATO o NON ESEGUITO**, commit, ruolo, dispositivo e ID della prova. Un flusso bloccato non vale come PASS. Registrare esito SQL, browser simulato, servizi locali o dispositivo reale nella colonna «livello di prova».

## Raccolta e classificazione delle segnalazioni

Usare la [scheda di segnalazione](beta-scheda-segnalazione.md), conservata in un canale privato di prova da designare. Non aprire issue pubbliche con screenshot, URL firmati o dati di account. Nel registro di progetto usare solo ID e riassunti depurati. Eliminare token, email, indirizzi, dati sulle persone e immagini identificative. Un solo problema per scheda. Nessun messaggio ai partecipanti è stato inviato.

| Gravità | Esempio | Gestione proposta |
| --- | --- | --- |
| P0 · critica | Accessi o file visibili a estranei, perdita dati, rischio per una persona o un animale, uso accidentale della produzione. | Interrompere lo scenario e l’ampliamento della beta; preservare evidenza minima in privato; correggere e riprovare controllo negativo e positivo. |
| P1 · alta | Login, recupero, prenotazione, autorizzazione, moderazione o ripresa offline bloccano un percorso critico; azione duplicata o stato incoerente. | Riprodurre, assegnare responsabile, correggere e far ripetere a un ruolo diverso. Blocca il via libera. |
| P2 · media | Funzione degradata con soluzione alternativa praticabile, errore informativo o accessibilità insufficiente su un percorso secondario. | Correggere, oppure documentare impatto, responsabilità e rinvio prima dell’ampliamento. Un P2 senza alternativa su un percorso critico va trattato come P1. |
| P3 · bassa | Refuso o difetto grafico senza ostacolo all’azione. | Raggruppare senza rallentare il collaudo critico. |

Stati: **nuovo → riprodotto → assegnato → corretto → da riverificare → chiuso**. Registrare separatamente duplicati, rinvii motivati e non riproducibili. Obiettivo di lavoro: revisione del registro ad ogni giornata di test. Non promettere presidio continuo.

## Criteri di via libera proposti

- **Prima di invitare:** indirizzo HTTPS di prova distinto e non collegato al database originale, Auth/Storage end-to-end collaudati su quell’ambiente, mittente di prova funzionante, profili e dati fittizi, istruzioni su privacy e segnalazioni, responsabilità del team definite e turni sostenibili. Confermare procedura privacy e di cancellazione prima di persone e dati reali; le bozze della fase 5 restano soggette ad approvazione. Nessuna spesa.
- **Prima di ampliare il gruppo o proporre il lancio:** 100% degli scenari critici eseguiti e superati per i ruoli pertinenti. B01, B03, B07, B08, B10 e B11 ripetuti su una seconda sessione indipendente; B10 superato sia su Android sia su iPhone fisici. Nessun P0/P1 aperto. P2 valutati con motivazione e responsabilità, senza impedire l’accesso o la sicurezza dei flussi chiave. Nessun dato fittizio inatteso residuo dopo la prova.
- **Rilascio separato:** esito annotato sul commit candidato, verifica regressioni, privacy/termini approvati, recapiti e procedura contestazioni attivi, capacità e costo verificati entro fase 6. Ogni eventuale beta pubblica o pubblicazione richiede autorizzazione distinta.

## Operazioni che richiedono il fondatore

1. **Approvare composizione e inviti.** Indicare quali persone coinvolgere e assegnare il titolare del ruolo fondatore. Dare il via libera agli inviti solo quando l’ambiente di prova è pronto. Nessuna selezione di persone o invito automatico.
2. **Autorizzare o rendere disponibili le risorse sotto il suo controllo.** Confermare l’uso di un indirizzo HTTPS di prova e, se necessario, di un dominio/mittente già controllato a costo zero. Se occorre accedere a un pannello di cui solo lui ha controllo, eseguire il passaggio dal proprio account o autorizzare accesso idoneo. Non inviare password, token o codici in chat.
3. **Confermare identità, recapiti e gestione del test.** Decidere chi riceve le segnalazioni in privato e chi può seguire assistenza e privacy. Approvare con chi di competenza le condizioni della fase 5 prima di coinvolgere persone o dati reali. Confermare la disponibilità di Android e iPhone, propri o dei futuri tester; la prova fisica può essere delegata a loro.
4. **Dare il via libera alle decisioni esterne.** Confermare la partenza e in seguito l’eventuale pubblicazione, ampliamento o spesa. Al momento nessuna di queste autorizzazioni è richiesta per terminare la preparazione.

## Evidenze raccolte

- **Servizi effettivi locali, senza utenti reali.** Due account sintetici creati e confermati tramite Mailpit; login, recupero password, accettazione della nuova password e rifiuto della precedente. Storage API locale superata per upload/download, firma URL, diniego ad anonimo e terzo, diniego di scrittura nel percorso altrui, rimozione autorizzata. Stack Supabase effimero con una policy proprietario/percorso per il bucket fittizio, non copia integrale delle policy Angel. Mailpit non consegna email a indirizzi esterni. [Workflow Auth e Storage](https://github.com/angelzampettaamica-creator/angel-zampetta-amica/actions/runs/47568389227).
- **Progetto Angel Test Ripristino.** Controllo in sola lettura: zero account, file, prenotazioni e amministratori, quattro bucket privati. Le prove precedenti RLS e SQL con rollback restano documentate nella fase 4.
- **Ramo di prova.** Confermati il workflow [mobile e accessibilità](https://github.com/angelzampettaamica-creator/angel-zampetta-amica/actions/runs/47568064725) e la suite [funzionale con risposte simulate](https://github.com/angelzampettaamica-creator/angel-zampetta-amica/actions/runs/47568064763); [PWA su Chromium e WebKit](https://github.com/angelzampettaamica-creator/angel-zampetta-amica/actions/runs/47567934685) già verificata. I test automatizzati non sostituiscono i collaudi su dispositivi fisici e contro Auth/Storage della configurazione HTTPS di Angel.
- **Aperti per inviti:** URL HTTPS di prova, configurazione SMTP e recapito esterno, flussi autenticati del sito reale di prova, cancellazione e prove su telefoni fisici. Nessun dato di produzione coinvolto.

I risultati di ambiente locale, SQL, mock browser e installazione fisica sono evidenze distinte. Nessuna simulazione assume il ruolo di collaudo HTTPS su staging reale.

Il [piano operativo beta privata](beta-privata-10-giorni.md) aggiorna la proposta di dimensione e durata a 8 partecipanti per 10 giorni e contiene informativa, assistenza, accesso e revoca. Restano da approvare date, recapiti e accesso. Nessun invito o servizio attivato.
