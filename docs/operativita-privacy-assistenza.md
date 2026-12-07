# Privacy e assistenza prima del lancio

Bozza operativa per il ramo di prova. Compilare i campi tra parentesi quadre e far verificare i testi prima della pubblicazione.

## Canali e decisioni

| Elemento | Proposta operativa | Validazione |
|---|---|---|
| Titolare e contatti | [denominazione o nome del titolare], [recapito privacy], [recapito assistenza]. Esporre i recapiti anche fuori dall’area autenticata | Il titolare indica soggetto e caselle effettive e approva chi può accedervi |
| Richieste privacy | Casella dedicata o indirizzo condiviso con coda riservata e separata. Identità e documenti soltanto se necessari, tramite canale appropriato | Il titolare assegna responsabile e sostituto. Revisione giuridica di verifica identità, risposte e termini |
| Assistenza e moderazione | Usare il modulo esistente per utenti autenticati e un recapito esterno per chi non accede. Separare controversie di custodia, sicurezza animale, abusi e normali problemi di accesso | Il titolare approva responsabili, tempi interni e procedura di escalation |
| Informativa | Elencare finalità, basi, destinatari, trasferimenti, periodi o criteri, diritti, reclamo, provenienza e obbligatorietà dei dati ove pertinenti | Revisione giuridica di informativa, ruoli e accordi fornitori, trasferimenti, basi e conservazione |
| Chiusura account | Applicare la matrice di cancellazione con eccezioni specifiche e registro separato per i backup | Riesame legale dei tempi provvisori, dello storico di controparte e delle eccezioni per obblighi o controversie |

## Gestione di una richiesta

1. Assegnare un riferimento e classificare come assistenza, moderazione, esercizio di un diritto o incidente. Annotare data, canale, categoria, assegnatario e scadenza. Raccogliere solo le informazioni necessarie per trattarla.
2. Confermare la ricezione usando il modello sotto. Per i diritti GDPR rispondere senza ingiustificato ritardo e comunque entro un mese, con eventuale proroga motivata nei limiti applicabili e comunicata entro il primo mese. Se necessario, verificare l’identità in modo proporzionato. Motivare il mancato accoglimento e indicare le possibilità di reclamo e ricorso.
3. Per la cancellazione inventariare contenuti, file e destinatari. Separare dati da rimuovere, eventuali prove da conservare e storico necessario all’altra parte. Documentare esclusivamente le eccezioni motivate, la base, la scadenza, il riesame e il responsabile. Valutare le comunicazioni ai destinatari ai sensi dell’art. 19.
4. Escalare prontamente sospetti incidenti al titolare. Valutare rischio, notifica all’autorità entro 72 ore ove dovuta e comunicazione agli interessati ove applicabile. Per emergenze legate alla salute o alla sicurezza indirizzare ai servizi competenti.
5. Registrare esito e data, chiudere la pratica e applicare scadenze. Prima del lancio collaudare un caso fittizio dall’esterno dell’account e un caso dal modulo, con recapito autorizzato e senza dati reali di terzi.

## Modelli

**Ricezione:** «Abbiamo ricevuto la tua richiesta il [data]. Il riferimento è [codice]. La esaminerà [funzione responsabile]. Per eventuali integrazioni, cita il riferimento e usa il canale indicato.»

**Esito:** «Abbiamo concluso la richiesta [codice] il [data]. Esito: [azioni eseguite]. Eventuali dati conservati, motivo e termine: [solo elementi applicabili]. Per chiarimenti puoi contattare [recapito]. [Indicazioni su reclamo e rimedi, se applicabili].»

**Registro minimo:** riferimento, categoria, data di ricezione, scadenza, verifica identità eseguita sì/no, assegnatario, stato, esito, eccezione e scadenza, data di chiusura. Conservare separatamente gli eventuali riferimenti personali necessari e limitare gli accessi.

[Riferimento GDPR, artt. 12–14, 17, 19, 28, 33–34 e 44 e seguenti](https://eur-lex.europa.eu/legal-content/IT/TXT/?uri=CELEX%3A32016R0679) · [Procedura di cancellazione](cancellazione-account-gdpr.md) · [Sessione finale](sessione-finale-pre-lancio.md)

## Verifica preliminare del blocco 4 — 7 dicembre 2026

Il titolare ha confermato che agirà personalmente come titolare del trattamento e gestirà privacy e assistenza. La casella Gmail dedicata è proposta, in attesa di identificazione esatta, conferma del tipo di account e collaudo. Nessun recapito reale inserito nel repository. La prova tecnica su staging ha verificato invio, isolamento del ticket e rollback. Restano il riscontro del modulo ospitato e la ricezione del messaggio fittizio dall’esterno.

| Testo recuperato | Esito preliminare e prove da acquisire |
|---|---|
| [Informativa](../privacy.html) | Integrare identità e recapiti del titolare, finalità e basi distinte anche per Solidale e beta, durata o criteri per categoria, e destinatari effettivi. La bozza cita GitHub Pages: ricostruire hosting effettivo per ciascun ambiente, includendo Netlify dove usato, Supabase, eventuali CDN e casella operativa. Verificare ruoli, contratti applicabili, subfornitori e trasferimenti. Documentare il bilanciamento se si usa il legittimo interesse. Controllare i flussi indiretti e l’art. 14 ove pertinente. |
| [Condizioni](../condizioni.html) e [Community](../community.html) | Confermare gestore e recapiti. Far qualificare il servizio e l’eventuale applicabilità del DSA a Solidale, incluse segnalazione e motivazione delle decisioni. Verificare gli obblighi applicabili alle dimensioni e al modello effettivi. |
| [Procedura di cancellazione](cancellazione-account-gdpr.md) e [informativa beta](beta-privata-10-giorni.md) | Riconciliare la matrice di cancellazione con lo storico effettivamente conservato e distinguere i tempi operativi dai tempi effettivi di log, backup e posta. Motivare i periodi, verificare cancellazione e ripristino, completare i campi della beta solo con dati approvati. |
| Memoria del browser | Inventariare sessione, cache e risorse offline. Verificare finalità ed esenzione per gli strumenti tecnici. Eventuali strumenti non necessari richiedono valutazione prima dell’attivazione. |
| Recapito Gmail | Accertare se l’account è personale o Workspace e quali condizioni si applicano concretamente. Verificare ruolo del fornitore e, se tratta per conto del titolare, termini ex art. 28 e trasferimenti ove pertinenti. Usare il recapito per dati reali solo dopo tale verifica. |

Per il collaudo esterno usare un messaggio fittizio con oggetto «Collaudo blocco 4 — recapito privacy e assistenza», da un mittente distinto, senza allegati o dati di terzi. Registrare solo invio, ricezione e presa in carico. Tenere separata la prova del modulo autenticato. La verifica preliminare resta distinta dalla validazione giuridica e dall’approvazione dei testi e della conservazione.

[GDPR, artt. 5, 6, 12–14, 17, 28, 44 e seguenti](https://eur-lex.europa.eu/eli/reg/2016/679/oj) · [DSA, artt. 14, 16, 17 e 19](https://eur-lex.europa.eu/eli/reg/2022/2065/oj) · [Garante, linee guida sul tracciamento](https://www.garanteprivacy.it/web/guest/home/docweb/-/docweb-display/docweb/9677876) · [Google, condizioni sul trattamento dei dati](https://admin.google.com/terms/apps/8/2/en/dpa_terms.html)

## Recapito approvato e prova di ricezione

Il titolare ha approvato la Gmail dedicata come recapito unico. L'indirizzo è stato comunicato in sede operativa. L'approvazione individua il recapito per il collaudo; la validazione per l'uso con dati reali resta parte della verifica giuridica.

Per Gmail consumer si applicano i Termini di servizio e l'Informativa sulla privacy Google. L'addendum Cloud Data Processing è legato ai servizi e accordi contemplati e non risulta acquisito per questa casella. Prima dell'uso operativo documentare il ruolo di Google per questo flusso, i trasferimenti eventuali e, se Google opera come responsabile per conto del titolare, il relativo accordo ai sensi dell'art. 28 GDPR. Non è stato attivato alcun servizio.

Prova predisposta: da una casella distinta e senza sessione Angel, inviare alla casella approvata un messaggio con oggetto «Collaudo blocco 4 — ricezione esterna» e corpo «Messaggio fittizio di collaudo. Nessun dato personale nel contenuto. Codice B4-R01.». Nella casella Angel verificare la ricezione e registrare presa in carico con il solo codice. Il modulo ospitato va verificato separatamente con un ticket fittizio autenticato. Nessuna prova è contabilizzata prima dell'esito.

## Riscontro preliminare sui criteri di conservazione

| Voce | Criterio da validare | Prova o decisione mancante |
|---|---|---|
| Presa in carico e rimozione operativa | Obiettivo interno di rimozione entro 7 giorni dalla verifica della richiesta, salvi casi motivati; termine di risposta distinto | Verificare che informativa e procedura distinguano i due termini e indichino eccezioni specifiche |
| Prenotazioni attive e controversie | Solo dati indispensabili; riesami proposti rispettivamente ogni 30 e 90 giorni; fine conservazione al cessare della necessità o del vincolo | Identificare i campi che lo storico mantiene, la base e il criterio di scadenza per ogni eccezione |
| Log, registro e backup | Proposte: log ordinari 30 giorni, registro minimo 12 mesi, backup controllati 30 giorni | Riscontrare durate effettive dei fornitori, rotazione delle copie e rimozione dei riferimenti identificativi |
| Casella di progetto | Svincolare il contenuto della posta dal registro minimo e definirne un termine distinto per categoria e finalità | Approvare il termine della corrispondenza e verificare la procedura di rimozione. In Gmail la normale eliminazione sposta nel Cestino fino a 30 giorni, salvo eliminazione definitiva anticipata. |

Riportare nell'informativa i periodi o i criteri validati, con fornitori effettivi e basi documentate. I termini sopra sono proposte tecniche e non risultano approvati per l'uso reale.

[Condizioni per Gmail consumer e servizi aziendali](https://support.google.com/policies/answer/9581826?hl=en) · [Eliminazione e Cestino Gmail](https://support.google.com/mail/answer/7401?hl=it) · [GDPR, artt. 5, 12, 13 e 28](https://eur-lex.europa.eu/eli/reg/2016/679/oj)

## Esiti e riscontri documentali — 7 dicembre 2026

- B4-R01: ricezione esterna confermata dal titolare alle 13:29, ora italiana. Registrato il solo codice e l'esito.
- B4-M01: baseline staging in sola lettura, zero richieste corrispondenti. L’utente fittizio inserisce nella categoria Privacy «Collaudo fittizio del modulo privacy. Codice B4-M01.» dalla pagina Assistenza dello staging privato. Verificare riscontro UI e riga sul solo database di prova. Il codice non identifica una richiesta effettiva di cancellazione.
- Netlify: il DPA pubblicato contempla il contratto self-service ove applicabile. Conservare evidenza del contratto dell’account effettivo, della versione applicabile e dei trasferimenti. Supabase: DPA pubblico individuato; verificare copertura per il progetto e l’account effettivi. La documentazione Free esclude il backup giornaliero automatico gestito; i backup effettivamente creati e le scadenze dei log e delle copie vanno verificati separatamente. La bozza non deve attribuire un backup gestito al Free. Gmail consumer resta da qualificare per l'uso con dati reali.
- La conformità dei testi e dei termini resta aperta fino a verifica delle evidenze contrattuali, dei flussi effettivi e delle scadenze documentate. La ricezione del messaggio fittizio verifica il funzionamento del recapito.

[Netlify DPA](https://www.netlify.com/pdf/netlify-dpa.pdf/) · [Supabase DPA](https://supabase.com/legal/customer-resources/data-processing-addendum) · [Backup Supabase Free](https://supabase.com/kb/faqs/platform/free-plan-backups)

### B4-M01 — verifica della categoria

Il messaggio ospitato B4-M01 è presente una sola volta nello staging, aperto e associato a un utente. La categoria registrata è Accesso e profilo (`accesso`), senza prenotazione collegata. L’invio dal modulo è verificato; per il collaudo Privacy serve una prova distinta selezionando esplicitamente Privacy, codice B4-M02. Conservare solo esiti e codici nel registro.

Per la validazione giuridica sottoporre a un’unica revisione le bozze già censite e le evidenze sui fornitori: termini effettivi degli account e trasferimenti, qualificazione della casella consumer, tempi di log, backup, posta e ticket, criteri per le eccezioni. Il titolare approva i testi e i periodi soltanto dopo aver risolto i punti applicabili. La scelta del recapito per il collaudo non approva automaticamente il trattamento della corrispondenza reale.

### B4-M02 — canali collaudati e ultimo criterio

B4-M02 confermato dall’interfaccia e verificato in sola lettura nello staging: un ticket aperto della categoria Privacy, associato a un utente. Con B4-R01 la prova fittizia dei canali è superata.

La tabella ufficiale Supabase Free indica un giorno di conservazione per log API e Database e nessun backup automatico. I 30 giorni già proposti per i log ordinari si riferiscono a eventuali registri controllati dal titolare e richiedono giustificazione e riscontro, senza estenderli ai log gestiti. La documentazione Netlify distingue i log delle funzioni (almeno 24 ore, fino a 7 giorni su alcuni piani); non usare questa durata per log di traffico, altri log o account specifici senza riscontro. Inventariare solo copie e registri effettivamente creati prima di fissare i termini nell’informativa.

Per l’ultimo criterio occorre verificare la copertura contrattuale degli account effettivi e i trasferimenti applicabili, qualificare Gmail consumer prima di usarlo con dati reali, validare i criteri su posta, ticket, eccezioni e copie e approvare i testi coerenti con tali evidenze. Presentare questi punti insieme per la validazione giuridica. Nessun ulteriore collaudo dei canali richiesto.

[Tabella dei piani Supabase](https://supabase.com/pricing) · [Log delle funzioni Netlify](https://docs.netlify.com/build/functions/logs/)

## Dossier per l’approvazione finale del blocco 4

| Fornitore e uso osservato | Riscontro documentale | Evidenza dell’account ancora necessaria |
|---|---|---|
| Netlify, staging e beta | Il DPA pubblicato il 13 novembre 2026 si integra nel contratto Self-Serve ove applicabile. Prevede clausole e condizioni per i trasferimenti. | Versione del contratto accettato, eventuale accordo prevalente, configurazione effettiva, subfornitori e trasferimenti pertinenti. |
| Supabase, autenticazione, database e file | Termini e DPA pubblici. Free documenta un giorno per i log API e Database e nessun backup automatico. | Riferimento al contratto applicabile all’account, regione effettiva, accessi e trasferimenti pertinenti, copie manuali e registri realmente creati. |
| Google, Gmail gratuito dedicato | Google dichiara che Gmail consumer è soggetto ai suoi Termini e all’Informativa. L’addendum per i servizi aziendali non è evidenza di copertura per questa casella. | Qualificare il ruolo per ogni finalità. Se Google tratta su istruzioni del titolare, verificare un accordo applicabile ai sensi dell’art. 28 prima di inviarvi richieste reali. |
| GitHub Pages e jsDelivr | GitHub Pages è l’hosting citato per il sito precedente; la bozza aggiornata lo distingue dagli ambienti Netlify. Nel ramo di prova resta il riferimento al CDN jsDelivr. | Verificare che cosa sarà servito ai partecipanti e documentare il CDN se presente. Alternativa gratuita: distribuire la libreria dal sito, conservando versione e integrità e verificando il build. |

**Opzione gratuita proposta per il recapito.** Tenere Gmail disponibile per i collaudi sintetici. Per le richieste reali di chi non accede, valutare un modulo minimale senza account su Netlify e Supabase già disponibili, dopo verifica della copertura contrattuale dei due fornitori. Il modulo deve essere accessibile senza superare il gate della beta: solo la pagina di contatto, con separazione dall’app privata. Invio server-side, campi essenziali, niente allegati, limiti antiabuso, nessuna lettura pubblica e consultazione riservata al titolare. L’implementazione e la verifica richiedono approvazione separata. In alternativa usare un recapito già disponibile con copertura documentabile, senza acquisti. In caso di rinvio, mantenere la prova con dati sintetici.

**Criteri da validare.** Proposta: testo di email e ticket ordinari entro 90 giorni dalla chiusura, con estrazione delle sole evidenze motivate per obblighi o controversie; registro minimo per 12 mesi, con riferimenti identificativi separati o rimossi appena possibile; copie manuali controllate entro 30 giorni salvo eccezione documentata. I log API/Database gestiti di Supabase Free seguono un giorno; un termine fino a 30 giorni per log di sicurezza propri si applica solo se tali log esistono e se motivato. Le durate del Cestino e di eventuali copie della posta vanno conteggiate nel processo di dismissione. Per profili, chat e prenotazioni ancora attivi definire criteri per finalità e inventariare lo storico mantenuto dopo la chiusura dell’account. I valori sono una proposta operativa; verificare proporzionalità e fattibilità prima di pubblicarli.

**Decisioni del titolare.** Scegliere l’opzione per il contatto esterno e approvare i testi e la matrice dei tempi dopo riscontro contrattuale e giuridico. Restano da fornire alla revisione i riferimenti dei contratti effettivi e i dati identificativi del titolare per la versione destinata agli utenti. Nessun dato personale va inserito nel repository di prova. Stato: 5/6, validazione aperta.

[Netlify DPA](https://www.netlify.com/pdf/netlify-dpa.pdf) · [Supabase Terms](https://supabase.com/terms) · [Supabase DPA](https://supabase.com/legal/customer-resources/data-processing-addendum) · [Gmail consumer](https://support.google.com/policies/answer/9581826?hl=en) · [Garante, informativa e conservazione](https://www.garanteprivacy.it/web/guest/home/principi-fondamentali-del-trattamento)

## Modulo senza account e testi per approvazione

Il titolare approva come base il modulo senza account, Gmail per soli collaudi e i periodi proposti. Schema dedicato installato esclusivamente in Angel Test Ripristino. Test SQL sullo staging con dati fittizi e rollback: invio, diniego all’utente ordinario, risposta del fondatore, ritiro con codice, diniego per codice errato e limite di richieste. Handler e pagina sono nel ramo di prova; il test locale dell’handler usa risposte simulate. Nessun deploy del modulo.

### Testo utente proposto

**Contatto privacy e assistenza.** Puoi scrivere al titolare [identità e recapiti da completare] anche senza un account. Scegli una categoria e descrivi solo quanto serve. Non inserire password, documenti o informazioni di terzi nel modulo. Dopo l’invio riceverai un codice privato per consultare la risposta su questa pagina. Conservalo in un luogo sicuro. Chi possiede il codice può leggere la risposta. Se la tua richiesta richiede l'identificazione, il titolare indicherà una modalità proporzionata prima di comunicare dati personali. Il modulo non richiede un indirizzo email.

**Finalità e conservazione.** I dati sono trattati per rispondere alle richieste di assistenza e di esercizio dei diritti, gestire le eventuali contestazioni e proteggere il modulo dagli abusi. La base giuridica va indicata per ciascuna finalità nella versione approvata. Il testo dei ticket ordinari è destinato a essere cancellato entro 90 giorni dalla chiusura. Il registro minimo delle richieste è destinato a essere conservato fino a 12 mesi dalla chiusura. Le copie manuali controllate ruotano entro 30 giorni. Per un obbligo specifico o una contestazione si conservano soltanto i dati necessari per il tempo motivato. I codici delle richieste chiuse scadono dopo 90 giorni. L’informativa completa deve indicare destinatari, trasferimenti pertinenti, diritti e modalità di reclamo.

### Riscontri contrattuali e limiti

Il connettore conferma la regione `eu-west-1` per il progetto Supabase di prova. Il DPA Supabase e quello Netlify prevedono garanzie per trasferimenti soggetti a restrizioni; i rispettivi elenchi e termini pubblici vanno collegati ai servizi effettivi. La regione del database non prova da sola la localizzazione dei log, del supporto o della rete di distribuzione. Non è stato possibile riscontrare i contratti effettivamente accettati nei due account, un eventuale accordo prevalente, né la valutazione dei trasferimenti concreta. Acquisire le versioni applicabili e documentare destinatari, finalità, Paesi e garanzie quando pertinenti, escludendo Gmail dalle richieste reali secondo la scelta approvata.

### Preparazione del deploy privato

La cartella del modulo è autonoma. Pubblicare `public` e usare `netlify/functions` dalla stessa base. Per il futuro collaudo HTTPS configurare, solo lato server, `B4_CONTACT_ORIGIN`, `B4_CONTACT_HMAC` e `B4_CONTACT_SERVICE_ROLE_KEY` del solo staging. Tenere disabilitati gli stessi segreti per contesti e deploy non autorizzati. L’operatore usa una sessione Supabase del fondatore per invocare `b4_contact_operator`: senza parametri legge la coda, con `p_id` e `p_reply` risponde e chiude. Non riportare dati personali nella risposta prima della verifica appropriata. Il modulo salva un hash del codice e un identificatore antispam derivato dall’IP; il codice si trasmette solo nel corpo POST e non viene conservato nel browser. La scadenza della lettura è implementata. La cancellazione periodica è attiva esclusivamente nello staging, come descritto sotto.

Stato finale del dossier: **5/6**, in attesa di riscontri degli account e validazione del testo. Nessuna apertura esterna.

## Cancellazione periodica e scheda di approvazione

Su Angel Test Ripristino è attivo il job `b4-contact-retention-staging`, ogni giorno alle 02:15 UTC. Cancella i soli ticket del nuovo modulo chiusi da almeno 90 giorni e i contatori antispam scaduti. Prova con fixture transazionali: ticket chiuso da 91 giorni rimosso; chiuso da 89 e aperto da 120 preservati; rollback verificato. Il job è registrato e attivo; il primo avvio automatico resta visibile nella cronologia Cron. Il registro minimo a 12 mesi e la rotazione delle copie manuali a 30 giorni sono criteri separati: il job non li attua. Il controllo si riferisce solo al nuovo schema di prova, senza pubblicazione.

Per Netlify, annotare team, piano, data/versione del Self-Serve e riferimento al DPA, o il riferimento a un eventuale accordo separato. Per Supabase, annotare organizzazione, piano, versione dei Terms e riferimento al DPA, o l’accordo separato applicabile. Le pagine pubbliche non attestano la versione accettata dall’account. Una schermata del piano e un riferimento contrattuale oscurato sono sufficienti per la verifica; se la versione non è visibile, verificare conferma di adesione o chiedere al fornitore. Non accettare nuovi termini per il solo collaudo.

Approvazione finale da registrare in un unico passaggio: conferma dell’identità del titolare (nome e cognome, oppure denominazione legale se agisce un ente), dei recapiti operativi per privacy e assistenza e dell’eventuale indirizzo di contatto destinato all’informativa; evidenza dei termini applicabili e delle garanzie di trasferimento pertinenti; approvazione del testo utente e della matrice dei periodi. Coordinare l’indirizzo o la sede eventualmente richiesta nelle condizioni del servizio con la validazione giuridica. Dati personali completi da scambiare fuori dal repository di prova. Stato: **5/6**, approvazione giuridica aperta.

## Netlify Free e registro dei trasferimenti — 7 dicembre 2026

Il titolare conferma dal pannello proprietà del team, piano Free e team creato il 6 dicembre 2026. Il [Self-Serve](https://www.netlify.com/pdf/self-serve-subscription-agreement.pdf) aggiornato il 4 novembre 2026 disciplina creazione dell’account o uso dei servizi e include espressamente la fascia gratuita. Il [DPA all’URL ufficiale](https://www.netlify.com/pdf/netlify-dpa.pdf) ora riporta 13 novembre 2026, mentre il riferimento fornito dal titolare indicava 9 giugno. Il PDF di novembre integra il Self-Serve ove applicabile, salvo un accordo scritto prevalente. Riscontro di applicabilità per il team Free acquisito su evidenze di pannello e condizioni pubblicate, in assenza di indicazioni di contratto speciale. La data di creazione del team non dimostra l’istante di accettazione o la revisione visualizzata alla registrazione. Non occorre recuperare la data esatta se non emerge un accordo divergente.

| Flusso | Paesi e garanzie documentati | Riscontro da chiudere per l’uso reale |
|---|---|---|
| Netlify Inc. — hosting, CDN/Edge, accesso e log tecnici. Funzione contatto prevista e non pubblicata: riceve testo e dati tecnici e inoltra solo i dati necessari a Supabase. | Netlify Inc. è negli USA. Il DPA §14 prevede EU–US DPF per trasferimenti coperti e SCC nelle condizioni indicate. Il Trust Center elenca AWS (hosting, calcolo, archiviazione) e altri fornitori negli USA, con finalità distinte. La scheda federale storica indica stato attivo non-HR ma mostra una data di rinnovo superata, quindi non basta a confermare oggi la certificazione operativa e il suo ambito. | Confermare dal registro DPF corrente validità e copertura del destinatario, oppure documentare l’alternativa SCC prevista dal contratto e la valutazione richiesta. Verificare solo i subfornitori e i Paesi effettivi per CDN, log, supporto e funzione. |
| Supabase — account, dati applicativi, foto private e ticket. | Database di prova in Irlanda (`eu-west-1`), controparte standard Supabase Pte. Ltd. a Singapore secondo i Terms, salvo acquisto via AWS Marketplace. Il DPA §12 e allegato 2 incorporano SCC per i trasferimenti coperti. Elenco dei sub-responsabili pubblicato dal fornitore. | Verificare per i servizi effettivi accessi remoti, destinatari di log e supporto e ulteriori trasferimenti. Documentare la valutazione e le misure supplementari se richieste per flussi basati su SCC. |
| Browser e strumenti ausiliari | Il ramo usa jsDelivr per una libreria, con richieste dirette dal browser. Gmail resta limitato a collaudi sintetici. | Per il deploy reale documentare il CDN effettivo o distribuire la libreria dal sito dopo verifica; non includere Gmail nei flussi reali. |

Misure già previste per il modulo: HTTPS, nessun invio di email, accesso riservato al fondatore, password o allegati esclusi dalle istruzioni, codice memorizzato solo come hash e rimozione periodica dei ticket chiusi. Prima dell’approvazione occorre collegare le garanzie ai flussi effettivi, completare identità e recapiti del titolare e approvare i testi e la matrice di conservazione coerenti con le evidenze. Google per collaudi sintetici non è un impedimento per la soluzione operativa scelta.

[Netlify Trust Center](https://www.netlify.com/trust-center/) · [Scheda federale storica Netlify](https://www.privacyshield.gov/ps/participant?id=a2zt00000008RhTAAU) · [DPA Supabase](https://supabase.com/legal/customer-resources/data-processing-addendum) · [Sub-responsabili Supabase](https://supabase.com/legal/customer-resources/subprocessor-list)

## Testi per approvazione e riscontro sui trasferimenti — 7 dicembre 2026

### Registro DPF e destinatari pertinenti

Il registro corrente del Dipartimento del Commercio USA richiede JavaScript. L'accesso interattivo dall'ambiente di lavoro è stato rifiutato con HTTP 403. La scheda federale storica indica Netlify, Inc. attiva per dati non-HR ma mostra una data di rinnovo del 2024; il DPA vigente dichiara la partecipazione. Stato corrente e ambito della certificazione non confermati. Per il flusso effettivo, conservare l'evidenza del registro attivo oppure documentare l'applicabilità delle SCC del DPA e le misure richieste, con valutazione del trasferimento se pertinente.

| Destinatari da mappare per il servizio | Evidenza | Limite dell’evidenza |
|---|---|---|
| Netlify Inc. (USA), rete di distribuzione, esecuzione della futura funzione di contatto, metadati tecnici | DPA §14. Nel Trust Center AWS è indicato per infrastruttura e Axiom per osservabilità, entrambi USA. | L’elenco globale non dimostra l’uso di ciascun subfornitore per il progetto. Confermare gli effettivi percorsi di funzione, supporto e log del piano Free. Il modulo applica il limite antispam sul proprio backend; nessuna integrazione Netlify Forms, Akismet o IA è necessaria al flusso progettato. |
| Supabase Pte. Ltd. (controparte standard), autenticazione, database, Storage, ticket | Database di prova in Irlanda. Il DPA §12 prevede SCC ove applicabili. L’elenco del 12 ottobre 2026 identifica Supabase Inc. negli USA per il supporto, AWS negli USA come impresa di hosting e Cloudflare negli USA come impresa di hosting/CDN. Elenca separatamente servizi di monitoraggio come Sentry. | Paese dell’impresa e luogo di trattamento sono dati distinti. La configurazione e gli eventuali accessi remoti effettivi devono essere confermati; non attribuire al progetto tutti i subfornitori dell’elenco generale. |
| jsDelivr; siti di mappa aperti dall’utente | Il frontend di prova usa jsDelivr per il caricamento della libreria; un browser che apre un link esterno contatta il relativo servizio. | Nel testo destinato agli utenti mantenere l’indicazione del CDN se presente nel build autorizzato; altrimenti rimuoverla solo dopo verifica del build. Gmail resta escluso dalla gestione delle richieste reali. |

### Approvazione del titolare

Se persona fisica, confermare nome e cognome completi e il recapito operativo pubblico per privacy e assistenza, in particolare l’URL del modulo senza account una volta autorizzato e qualsiasi recapito alternativo che si intende pubblicare. Se opera un ente, confermare denominazione legale e sede in luogo dei dati della persona fisica, oltre al recapito. Non inserire codice fiscale, documenti o indirizzi privati nel ramo di prova. Confermare un indirizzo postale solo se scelto per le comunicazioni o necessario secondo la validazione delle condizioni applicabili.

I periodi concordati come base sono riportati nella bozza informativa: 90 giorni dalla chiusura per ticket ordinari, 12 mesi per il registro minimo e 30 giorni per la rotazione delle copie manuali controllate. La cancellazione a 90 giorni è configurata per il nuovo modulo sullo staging. Il job non gestisce registro, copie manuali o corrispondenza. Le eccezioni sono circoscritte alla durata dell’obbligo o della necessità probatoria documentata. I log API/Database Supabase Free sono distinti dai registri propri del titolare.

[Registro DPF](https://www.dataprivacyframework.gov/list) · [DPA Netlify](https://www.netlify.com/pdf/netlify-dpa.pdf) · [Trust Center Netlify](https://www.netlify.com/trust-center/) · [Subfornitori Supabase, 12 ottobre 2026](https://supabase.com/legal/subprocessor-list/October-12-2026.pdf) · [DPA Supabase](https://supabase.com/legal/customer-resources/data-processing-addendum)

## Testi per approvazione e conferma del recapito

Il titolare, persona fisica, ha confermato il proprio nominativo e ha approvato il modulo senza account come recapito operativo, subordinato a validazione e autorizzazione alla pubblicazione. Il nominativo è già disponibile per la versione consegnata privatamente e resta fuori da questo repository. Il collegamento definitivo va inserito quando il modulo sarà autorizzato e disponibile. Gmail resta riservato ai collaudi.

### Riscontro supplementare Netlify

Il Trust Center Netlify pubblica le categorie di sub-responsabili e i Paesi. EUCSoft riporta Netlify Inc. attiva EU–US DPF per dati non-HR fino al 17 dicembre 2026, con osservazione del 25 ottobre e un riscontro successivo dell'indice pubblico il 7 dicembre. Il link all'API ufficiale fornito da EUCSoft è stato seguito: l'API non è accessibile dall'ambiente di verifica, come la pagina interattiva già provata. Questo riscontro rafforza l'evidenza del fornitore e della scheda storica; lo stato attuale del registro non è confermato indipendentemente. Il 17 dicembre è la data riportata dalla fonte secondaria; verificare il rinnovo prima di fare affidamento sulla certificazione oltre tale data. Se il DPF non è utilizzabile, verificare che le SCC previste dal DPA coprano il flusso e completare la valutazione e le misure pertinenti. I documenti pubblici non dimostrano quali subfornitori e Paesi siano effettivamente coinvolti per log, supporto e accessi remoti di questo ambiente.

### Versione candidata destinata agli utenti

I testi da approvare sono [informativa privacy](../privacy.html), [condizioni di utilizzo](../condizioni.html) e [regole della community](../community.html), con il nominativo confermato fornito in privato e il link del recapito da inserire dopo validazione. Nel modulo, usare il testo seguente.

> Puoi contattare il titolare per privacy e assistenza anche senza un account. Descrivi soltanto ciò che serve per trattare la richiesta. Evita di inserire password, documenti o dati di altre persone. Dopo l’invio ricevi un codice privato per consultare la risposta su questa pagina. Conservalo in un luogo sicuro e non condividerlo. Se per rispondere è necessario verificare la tua identità, il titolare ti indicherà una modalità appropriata.

> Il testo delle richieste ordinarie è cancellato entro 90 giorni dalla chiusura. Il registro minimo è conservato fino a 12 mesi. Le copie manuali controllate ruotano entro 30 giorni. In presenza di un obbligo di legge o di una contestazione conserviamo soltanto i dati necessari per il tempo motivato. Eventuali trasferimenti fuori dallo SEE e relative garanzie saranno indicati in base ai flussi effettivi nell’informativa autorizzata.

Approvare la versione completa solo dopo il riscontro del meccanismo e dell'ambito dei trasferimenti effettivi. L'approvazione dei testi e l'autorizzazione alla pubblicazione sono decisioni distinte. Stato **5/6**, nessuna pubblicazione.

[Netlify Trust Center](https://www.netlify.com/trust-center/) · [EUCSoft, riscontro supplementare](https://eucsoft.com/en/vendors/netlify/) · [Registro ufficiale DPF](https://www.dataprivacyframework.gov/list)

## DPF ufficiale e flussi del modulo — riscontro del 7 dicembre 2026

Il titolare ha consultato direttamente il registro del Dipartimento del Commercio USA. Netlify, Inc. risulta Active Participant per EU–U.S. DPF, Non-HR Data, certificazione iniziale 13 febbraio 2020 e prossimo rinnovo 17 dicembre 2026. Evidenza ufficiale acquisita tramite il titolare e coerente con il DPA Netlify §14. La data indicata è quella di rinnovo, non una conferma anticipata del rinnovo stesso. Per il trasferimento diretto a Netlify usare il DPF solo per dati e destinatari coperti. Controllo successivo programmato per la mattina del 18 dicembre, ora italiana.

| Flusso | Evidenza acquisita | Limite da rispettare prima dell'uso reale |
|---|---|---|
| Browser → futura funzione Netlify | La pagina di prova carica solo script propri e mantiene le chiamate sullo stesso origin. L’handler riceve messaggio e categoria all’invio, o il codice per consultare la risposta. Usa l’IP tecnico fornito dalla piattaforma per derivare la chiave antispam. | Il modulo non è pubblicato; non è possibile verificare su traffico reale i nodi di esecuzione, i log di piattaforma e i subfornitori effettivamente coinvolti. Il DPF di Netlify non si estende automaticamente a tutti i soggetti della filiera. |
| Funzione → Supabase staging | Il codice ha un unico endpoint a valle nel progetto Angel Test Ripristino in Irlanda. Passa categoria e messaggio all’invio, hash del codice e chiave antispam derivata, senza inoltrare l’IP in chiaro nel payload. Nessuna chiamata a Gmail nel modulo. Configurazione SQL verificata: RPC anonima negata, ruolo server abilitato, zero ticket del nuovo modulo e job di rimozione attivo. | Documentare eventuali accessi da paesi terzi per supporto, osservabilità e subfornitori; applicare la valutazione pertinente quando si usano SCC. L'elenco pubblico dei subfornitori non attribuisce ciascun servizio al singolo account. |
| Ritiro risposta e uso dello staging esistente | Il codice del ticket resta nella sessione del richiedente; al backend si usa un hash. Il pannello logico di gestione consente la risposta solo al fondatore. Lo staging applicativo è distinto dal nuovo modulo; eventuali dipendenze del sito, come jsDelivr, vanno valutate sul build distribuito. | Confermare la modalità operativa proporzionata di verifica dell'identità quando si esercitano diritti e la politica dei registri prima di trattare richieste reali. |

La verifica del flusso applicativo è documentata. Restano evidenze operative sui soli passaggi del fornitore che non sono osservabili nel codice, più approvazione dei testi con nominativo confermato e URL definitivo del modulo da inserire dopo autorizzazione. Il collaudo dei canali resta valido. Nessun deploy o nuovo servizio attivato.

[Registro ufficiale DPF](https://www.dataprivacyframework.gov/list) · [DPA Netlify](https://www.netlify.com/pdf/netlify-dpa.pdf)

## Domande ai fornitori e impedimento residuo

La [guida Netlify Functions](https://docs.netlify.com/build/functions/configuration/) indica Ohio (USA) come impostazione predefinita per nuove Functions e riserva la scelta della regione ai piani indicati nella guida. Il modulo Angel usa una Function serverless, distinta dall’Edge Function usata come barriera della beta. Ohio è un riscontro sul valore predefinito dichiarato, non una misurazione di un modulo non ancora distribuito. Per Supabase la [documentazione delle regioni](https://supabase.com/docs/guides/platform/regions) conferma Irlanda per `eu-west-1` e distingue i dati primari dagli altri flussi. I DPA e gli elenchi pubblici sono già acquisiti; mancano i dati operativi sotto elencati.

### Richiesta Netlify

**Oggetto — Free plan: processing locations and recipients for CDN, Functions and support**

Hello, we use a Netlify Free team for private staging and beta. We plan to use a standard Netlify Function (not an Edge Function) for a contact form that processes a short message and category and sends them to Supabase in `eu-west-1`. No Netlify Forms, analytics, AI or third-party log drains are planned. For this configuration, please confirm:

1. The default execution region for the Function on Free, and the countries where CDN, Edge and Function data can be processed or accessed, including failover where applicable.
2. Which legal entities or subprocessors receive IP addresses, request headers, request bodies, or platform/Function logs; whether bodies or headers are recorded by default; and the storage region, access locations and retention for each relevant log type.
3. Which legal entities and countries are involved in support or operational remote access to customer data, and the transfer safeguard applicable to any relevant onward transfer. The EU–U.S. DPF status of Netlify Inc. has already been checked; please clarify the safeguard for downstream recipients or flows outside that scope.

A service-specific table or a link to documentation that answers these points is sufficient. No upgrade or configuration change is requested.

### Richiesta Supabase

**Oggetto — Free project in eu-west-1: processing locations beyond primary data**

Hello, our Free project Angel Test Ripristino is in `eu-west-1` (Ireland). The planned service uses Postgres/Data API, Auth, Storage, Realtime and Cron. We already have the applicable DPA, subprocessor list and public plan retention for API/database logs. For this configuration, please confirm:

1. Which legal entities and countries are involved in storing or remotely accessing data outside the primary region, specifically for API, Auth, Storage and Realtime logs, diagnostics, support and operational incident response.
2. Which subprocessors in the public list are actually used for these flows, and what categories they can receive, for example IP, request metadata, identifiers or customer content. Please distinguish normal operation from support access on request and relevant failover.
3. What transfer mechanism applies to each relevant onward transfer and where we can find its scope or documented safeguards.

A service-specific table or a documentation link is sufficient. No upgrade or configuration change is requested.

Canali ufficiali: [assistenza Netlify](https://docs.netlify.com/manage/support/overview/) e [assistenza Supabase](https://supabase.com/support). Le richieste sono predisposte e non inviate. La verifica giuridica continua a dipendere da risposte esterne e dall'approvazione dei testi. Nessun nuovo collaudo del blocco 4 richiesto.
