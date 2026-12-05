
# Fase 5 — revisione legale e operativa

**Versione di lavoro del 5 dicembre 2026. Destinazione: revisione professionale prima dell’uso con dati reali.**

Le bozze [Privacy](../privacy.html), [Condizioni](../condizioni.html), [Community](../community.html) e [Assistenza](../assistenza.html) seguono le funzioni osservate nel ramo di prova. Il progetto mette in contatto proprietari e custodi, registra gli stati delle custodie e ospita contenuti e segnalazioni. Nel modello esaminato la piattaforma non incassa compensi, commissioni o donazioni. Il modello commerciale, l’identità giuridica del gestore, le modalità di verifica dell’età e i canali per chi è fuori dall’account restano da decidere.

## Registro iniziale dei trattamenti

Le basi proposte vanno confermate per singola finalità, con interesse legittimo documentato ove utilizzato e basi distinte per eventuali obblighi legali. Non raccogliere un consenso generale per coprire tutte le funzioni. L’accettazione delle condizioni e la presa visione dell’informativa sono azioni distinte. Per dati ricevuti da altri utenti verificare art. 14 GDPR, fonte, tempi di informazione ed eventuali eccezioni.

| Trattamento | Dati e accesso | Base candidata e limite |
| --- | --- | --- |
| Accesso e profilo | Identificativo, email, credenziali gestite da Auth, dati di sessione, nome, comune, ruolo, telefono privato. Accessi secondo funzione e ruolo. | Art. 6.1.b per la funzionalità richiesta e i soli dati necessari. Valutare opzionalità di telefono, avatar e informazioni esposte. |
| Custodia e comunicazioni | Profili custode, ricerca per comune, disponibilità, animali, richieste, modifiche di stato, recensioni, messaggi, notifiche. | Art. 6.1.b per la funzione richiesta. Valutare una base distinta per pubblicazione/realizzazione di statistiche, difesa di diritti o trattamenti ulteriori. Niente geolocalizzazione precisa o indirizzi privati nelle schede pubbliche. |
| Solidale e immagini | Titolo, comune, testo, foto, commenti, segnalazioni; revisione prima della visibilità nella community. | Funzione richiesta per l’autore, con valutazione separata per eventuali dati di terzi e moderazione. Evitare dati di persone, targhe, indirizzi ed EXIF non necessari. |
| Prevenzione abusi e assistenza | Contatori, log tecnici, segnalazioni, provvedimenti, contestazioni e risposte. | Art. 6.1.f se sostenuto da valutazione di necessità, bilanciamento e misure. Art. 6.1.c solo con obbligo identificato. Limitare accessi e dati acquisiti per singola pratica. |
| Diritti e incidenti | Richiesta, verifica minima dell’identità, esito, registro incidenti. | Adempimento degli obblighi GDPR applicabili. Non richiedere sistematicamente documenti e non usare chat o commenti per verificarli. |

### Conservazione proposta, da approvare

| Categoria | Inizio del termine e proposta | Eccezioni e attuazione |
| --- | --- | --- |
| Account, profilo, foto personali | Finché l’account è attivo. Alla chiusura, rimuovere dalla disponibilità ordinaria e trattare nella procedura di cancellazione. | Annotare separatamente dati ancora necessari e motivo. Niente mantenimento indefinito del profilo o delle foto. |
| Log tecnici e antispam | Proposta iniziale di 30 giorni per log operativi, con contatori limitati alla finestra necessaria e verifica della scadenza effettiva. | Conservazione aggiuntiva solo per incidenti concreti, accessi limitati e riesame documentato. Adeguare anche log gestiti dai fornitori. |
| Messaggi, notifiche, Solidale | Ipotesi da collaudare: 90 giorni per notifiche lette; rimozione dall’area visibile quando un annuncio è risolto e verifica della cancellazione dei relativi file entro la finestra operativa. | Per chat e commenti condivisi, decidere cosa eliminare, rendere non identificabile o limitare. Conservare solo i contenuti pertinenti a una pratica aperta. |
| Custodie, recensioni, richieste, moderazione | Valutare separatamente il periodo operativo dopo la chiusura e l’eventuale conservazione per legge o difesa di diritti. | Approvare durate per categoria, evento iniziale e riesame. Niente conservazione uniforme sulla sola ipotesi di una futura controversia. |
| Backup | Proposta di una rotazione massima di 30 giorni per le copie ordinarie, da conciliare con archivi oggi esistenti e contratti. | Crittografia, accessi limitati, inventario e scadenza. Prima di riaprire un ripristino, riapplicare cancellazioni e limitazioni con un registro minimo segregato. |

Le durate sono obiettivi di progetto, non impostazioni attive o termini imposti dalla legge. Approvare la matrice, includere backup dei fornitori e copie locali, configurare le scadenze e provare la cancellazione con fixture. Un dato pseudonimizzato resta personale se ricollegabile.

## Procedura operativa per cancellazione, chiusura e altri diritti

1. **Ricezione.** Mantenere il percorso Assistenza → Privacy e aprire un recapito utilizzabile fuori dall’account. Registrare ricezione, scadenza e azione richiesta. Chiusura account, cancellazione e portabilità sono richieste distinte.
2. **Identità e perimetro.** Usare sessione o canale verificato; richiedere elementi ulteriori solo in caso di dubbio ragionevole. Rispondere senza ritardo e di norma entro un mese; in caso di proroga motivata darne notizia entro il primo mese. Consegnare eventuali esportazioni tramite canale protetto e tenere conto dei dati delle altre parti.
3. **Custodie in corso e conservazione mirata.** Coordinare sicurezza, riconsegna e continuità del contatto per il servizio in corso. Ciò non sospende i termini GDPR. Motivare l’eventuale conservazione strettamente necessaria per legge o difesa di diritti, limitare l’accesso e fissare il riesame.
4. **Esecuzione autorizzata.** Bloccare la nuova visibilità, revocare sessioni rinnovabili e verificare finestra dei token già emessi. Inventariare dipendenze Auth e chiavi esterne, profili/animali, file nei quattro bucket e link già emessi, chat, annunci, recensioni, segnalazioni, cronologie e backup. Eliminare gli oggetti tramite l’API Storage autorizzata prima di eliminare un utente proprietario di file. Gestire in modo idempotente gli errori intermedi e verificare che una richiesta ripetuta non riapra visibilità o lasci orfani. Riservare ogni chiave privilegiata al backend.
5. **Verifica e riscontro.** Controllare login, accesso residuo con sessioni precedenti, RLS, eventuali URL firmati, record orfani e ripristino da backup. Comunicare l’esito, le eventuali eccezioni e le modalità di reclamo. Valutare la notifica ai destinatari ai sensi dell’art. 19 GDPR. Conservare nel registro solo la prova necessaria e la data di scadenza.

La richiesta è già raccoglibile; eliminazione effettiva, blocco coerente dell’accesso, esportazione e cancellazione dei backup non sono collaudati.

## Custodia, controversie e moderazione

| Evento | Canale e azione proposta | Verifica prima del lancio |
| --- | --- | --- |
| Richiesta in attesa o custodia confermata | Prima dell’inizio operano annullamenti secondo gli stati disponibili. Fornire alle parti riepilogo di condizioni, tempi, luogo, compensi eventualmente concordati, salute dell’animale, autorizzazioni e recapiti di emergenza. | Momento di conclusione dell’accordo, valore della conferma digitale, regole sui rimborsi o sul recesso se applicabili. Non promettere coperture assicurative non verificate. |
| Custodia in corso o evento urgente | Contatto diretto tra le parti, veterinario o autorità secondo il caso. Annotare la custodia interessata; evitare la pubblicazione di prove o dati personali. | Procedura per sospensione di un partecipante, riconsegna, continuità dei contatti e incidenti. Nessun presidio 24/7 promesso. |
| Servizio non svolto o contestato | Ticket collegato. Acquisire fatti pertinenti da entrambe le parti, separare eventuale conflitto di interessi, registrare motivazione ed esito operativo. La classificazione amministrativa non decide rimborsi o responsabilità. | Termini e responsabilità di gestione, tutela nei casi già completati, ticket multipli, impugnazione e canali esterni. |
| Contenuto illecito o in violazione delle regole | Segnalazione con URL/ID, spiegazione ed elementi essenziali. Prevedere ricevuta, valutazione umana proporzionata, decisione motivata, eccezioni legali e riesame. Proteggere dati del segnalante e fonti. | Qualificazione DSA; disponibilità del canale senza account e procedure di risposta alle autorità. Definire ruoli, istruzioni e regole contro uso ritorsivo. |

## Verifiche da sottoporre a professionisti

- **Titolare e gestore.** Identità, sede, recapiti pubblici, contatto privacy fuori dall’account, condizioni accettate con versione e tracciabilità e preavviso delle modifiche. Verificare obblighi del prestatore di servizi della società dell’informazione, incluso l’art. 7 del d.lgs. 70/2003 se applicabile.
- **GDPR e Codice privacy.** Approvare basi giuridiche, minimizzazione, informativa artt. 13–14, valutazione del legittimo interesse, tempi, diritti, politica sui minori e proporzionalità degli accertamenti. Verificare se occorrono registro ex art. 30, DPIA, DPO o altri adempimenti in base al rischio e all’attività effettiva. Il limite italiano di 14 anni riguarda il consenso nell’offerta diretta di servizi della società dell’informazione ai minori; non decide la capacità di stipulare custodie. La proposta di accesso per maggiorenni va adottata e verificata coerentemente.
- **Fornitori, trasferimenti e memoria browser.** Accordi art. 28 ove necessari; per ciascun fornitore verificare ruolo, regioni, supporto, subfornitori e trasferimenti ai sensi del capo V, comprese garanzie e valutazioni quando necessarie. Inventariare sessione, cache PWA e connessioni esterne ai fini dell’art. 122 del Codice privacy. Valutare i limiti di GitHub Pages per autenticazione e uso commerciale prima del lancio. Nessun cambio hosting effettuato.
- **Sicurezza misurabile.** Ruoli minimi, protezione di accessi amministrativi, credenziali segregate, backup cifrati, verifica delle scadenze dei link, logging proporzionato e test di incidente. Registrare le violazioni; notificare al Garante quando dovuto senza ritardo e, ove possibile, entro 72 ore dalla conoscenza; comunicare agli interessati se il rischio è elevato salvo eccezioni. Definire chi decide e chi esegue.
- **DSA.** Determinare se e per quali funzioni il gestore agisce come intermediario, hosting o piattaforma online, inclusa la diffusione di contenuti agli iscritti. Valutare artt. 11–12, 14, 16–18 e obblighi ulteriori di reclamo e marketplace. Le esclusioni per micro e piccole imprese degli artt. 19 e 29 hanno ambito distinto; non esentano in blocco dagli obblighi di base. Valutare anche trasparenza, motivazione, eccezioni e comunicazione del canale AGCOM art. 53. Separare moderazione da controversie sul servizio.
- **Titolo della custodia e responsabilità.** Valutare la concreta qualificazione dell’accordo e il ruolo della piattaforma. Codice civile: diligenza, inadempimento, clausole limitative, danno e responsabilità per il fatto dell’animale (artt. 1176, 1218, 1229, 2043 e 2052), con le regole eventualmente applicabili a custodia e prestazione. Non assegnare automaticamente ogni danno a una sola parte. Verificare requisiti regionali/comunali, licenze e assicurazione ove pertinenti, tutela dell’animale, trasporto e adozioni.
- **Consumatori, professionisti e futuro modello.** Verificare classificazione professionista/privato, eventuale mercato online, obblighi informativi compresi art. 49-bis Codice del consumo, clausole vessatorie, foro inderogabile e ADR ove applicabili. Valutare obblighi per recensioni e rapporti con custodi professionisti, compreso P2B se ricorrono i presupposti. La vecchia piattaforma europea ODR è stata dismessa; non inserire il vecchio collegamento. Se si attivano pagamenti, commissioni o adozioni con contributo, rivalutare obblighi commerciali, fiscali e di pagamento prima di abilitarli.

### Evidenze richieste prima dell’uso pubblico

- Dati del gestore e canali alternativi attivi, testi approvati e versionati, accettazione separata dalla presa visione privacy e da eventuali consensi.
- Inventario dei dati, fornitori, trasferimenti, retention approvata, istruzioni ai ruoli e prova di gestione di una violazione.
- Collaudo con dati fittizi di cancellazione, richieste di diritti, ripristino con riapplicazione delle cancellazioni, reclami e controversia con custodia attiva.
- Flussi Auth e Storage end-to-end collaudati in ambiente di prova. Valutazione delle clausole per custodi professionisti e del canale senza login per reclami e segnalazioni.

### Fonti ufficiali consultate

- [GDPR, Regolamento (UE) 2016/679](https://eur-lex.europa.eu/eli/reg/2016/679/oj?locale=it)
- [Codice privacy, testo coordinato del Garante](https://www.garanteprivacy.it/documents/10160/0/Codice%2Bin%2Bmateria%2Bdi%2Bprotezione%2Bdei%2Bdati%2Bpersonali%2B%28Testo%2Bcoordinato%29.pdf/b1787d6b-6bce-07da-a38f-3742e3888c1d?version=6.0)
- [Diritti degli interessati](https://www.garanteprivacy.it/Regolamentoue/diritti-degli-interessati), [Linee guida cookie](https://www.garanteprivacy.it/home/docweb/-/docweb-display/docweb/9677876), [Violazioni di dati](https://www.garanteprivacy.it/data-breach)
- [Digital Services Act](https://eur-lex.europa.eu/eli/reg/2022/2065/) e [Reclami DSA presso AGCOM](https://www.agcom.it/competenze/piattaforme-online/digital-service-act/reclami-articolo-53-regolamento-servizi-digitali-DSA)
- [Codice civile](https://www.normattiva.it/eli/stato/REGIO_DECRETO/1942/03/16/262/CONSOLIDATED), [Codice del consumo](https://www.normattiva.it/eli/stato/DECRETO_LEGISLATIVO/2005/09/06/206/CONSOLIDATED), [D.lgs. 70/2003](https://www.normattiva.it/uri-res/N2Ls?urn:nir:stato:decreto.legislativo:2003-04-09;70), [Legge 82/2025](https://www.normattiva.it/eli/id/2025/06/16/25G00089/ORIGINAL)
- [Regolamento P2B](https://eur-lex.europa.eu/eli/reg/2019/1150/oj?locale=it) e [Abrogazione della disciplina ODR](https://eur-lex.europa.eu/eli/reg/2024/3228/oj?locale=it)
- [Supabase: gestione utenti](https://supabase.com/docs/guides/auth/managing-user-data), [subfornitori Supabase](https://supabase.com/legal/customer-resources/subprocessor-list), [limiti GitHub Pages](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits)
