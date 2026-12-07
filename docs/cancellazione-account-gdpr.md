# Cancellazione account e diritto alla cancellazione

**Stato.** Matrice operativa approvata dal titolare il 7 dicembre 2026. La validazione giuridica dei periodi di conservazione resta nel blocco 4 prima dell’uso con dati reali. La cancellazione definitiva documentata riguarda esclusivamente l’account fittizio di collaudo nello staging. La chiusura dell’account interrompe il servizio. La decisione sui singoli dati segue gli artt. 5, 6 e 17 GDPR.

| Dati | Trattamento proposto | Motivazione |
|---|---|---|
| Auth, profili, profili custode, avatar, animali, disponibilità, nomi chat, notifiche, preferenze, ruoli e contatori | Eliminare identificativi, recapiti, credenziali, preferenze e righe operative dopo aver risolto le dipendenze | Finita la finalità di erogazione del servizio, salvo eccezione documentata per singoli dati |
| Foto, allegati e oggetti Storage | Eliminare via API Storage prima di eliminare l’utente Auth. Inventariare proprietario, percorsi e riferimenti applicativi | Evitare oggetti orfani e accessi residui da link firmati. Conservare solo un eventuale allegato probatorio necessario in archivio ristretto |
| Annunci e commenti Solidale, recensioni | Rimuovere dalla vista pubblica i contenuti personali e quelli con testo libero. Conservare facoltativamente solo statistiche aggregate non riconducibili a persone | Testi, immagini, luoghi, date e combinazioni rare possono identificare anche senza nome |
| Chat, prenotazioni, eventi, segnalazioni e assistenza | Eliminare le copie operative dopo aver gestito le dipendenze. Se esiste una controversia o un obbligo specifico, estrarre solo i dati indispensabili in archivio ad accesso ristretto. Per statistiche usare solo aggregati che non permettono la reidentificazione | Tutelare i diritti delle parti senza conservare interi scambi per impostazione predefinita. Un UUID sostitutivo con collegamento rimane un dato pseudonimizzato |
| Registri amministrativi, moderazione e sospensioni | Rimuovere identificativi e testi superflui. Conservare solo evidenze indispensabili per una finalità di sicurezza, un obbligo o una controversia, con base documentata, scadenza e accesso ristretto | Evitare una conservazione generalizzata dei dati dopo la chiusura |
| Registro della richiesta | Conservare codice pratica, date, esito e motivazione delle eccezioni. Tenere un riferimento personale separato solo se necessario | Rendicontare l’esecuzione, gestire i ripristini e minimizzare la possibilità di collegamento |
| Backup e log gestiti | Proteggere le copie, limitarne l’uso al ripristino, applicare una scadenza verificabile. Prima di riaprire un ripristino, riapplicare le cancellazioni registrate e ricontrollare accessi e dati | Impedire che una copia reintroduca dati cancellati. Verificare anche la conservazione effettiva dei fornitori |

## Sequenza operativa

1. Ricevere la richiesta anche fuori dall’area autenticata. Assegnare un codice, verificare l’identità in modo proporzionato e usare un operatore autorizzato. Rispondere senza ingiustificato ritardo e comunque entro un mese. Le eventuali proroghe ammesse, fino a due ulteriori mesi, vanno comunicate e motivate entro il primo mese. Motivare l’eventuale diniego e indicare i rimedi.
2. Inventariare riferimenti diretti e indiretti, dati liberi, file, sessioni e destinatari. Se una prenotazione o una controversia è aperta, gestire obblighi e prove strettamente necessari e registrare motivazione, scadenza e responsabile per ogni eccezione. Valutare le comunicazioni ai destinatari ai sensi dell’art. 19 e, per dati resi pubblici, gli obblighi dell’art. 17 par. 2.
3. Al momento della chiusura bloccare le operazioni applicative dell’account e revocare globalmente le sessioni. Verificare che un JWT già emesso non consenta operazioni durante la sua validità residua tramite un controllo server-side applicato anche a RPC e Storage. Verificare il comportamento degli URL firmati separatamente. La sola cancellazione Auth non invalida immediatamente ogni JWT.
4. Adottare una procedura amministrativa server-side con identificatore univoco di richiesta e operazioni ripetibili. Rimuovere via API gli oggetti inventariati, trattare le dipendenze SQL in transazione e cancellare Auth via API amministrativa una volta risolte le dipendenze. In caso di errore lasciare l’account bloccato, registrare il passo incompleto e riprendere da quel punto. Escludere chiavi privilegiate dal frontend.
5. Ricontrollare residui SQL e Storage, accesso con vecchio token e refresh token, link firmati e accesso degli altri utenti. Comunicare l’esito e le sole eccezioni motivate all’interessato. Verificare il ripristino in ambiente isolato prima di qualsiasi riapertura.

## Decisioni da approvare

- **Chat, recensioni e Solidale.** Proposta di rimozione dei testi e delle copie operative, con eccezioni caso per caso per prove necessarie. Approvare il trattamento delle conversazioni visibili all’altra parte e delle recensioni prima di implementarlo.
- **Prenotazioni, assistenza e contestazioni.** Approvare le categorie con obbligo applicabile, eventuale estratto minimo, evento da cui decorre il termine e scadenza per ciascuna finalità. Nessuna durata standard assegnata senza verifica legale.
- **Registro pratiche, sicurezza e backup.** Approvare responsabilità, criteri di accesso e termini dopo aver verificato durata effettiva di backup e log, cancellabilità e procedura anti-reintroduzione. Separare le eccezioni documentate dalle copie operative.

## Evidenze e punti aperti

Angel Test Ripristino, due identità sintetiche e un messaggio fittizio in transazione. Confermato blocco FK della cancellazione diretta; puliti i collegamenti del solo caso di prova, rimosso l’utente bersaglio, secondo utente preservato, ripetizione senza effetti. Rollback finale con zero account, profili e messaggi del test. Il test dimostra l’ordine SQL su questo campione. Restano da collaudare la procedura applicativa, casi con prenotazioni e segnalazioni, API Storage, token già emessi, link firmati, conservazione limitata e ripristino dei backup. Nessun account reale coinvolto.

Fonti: [GDPR, artt. 5, 6, 12, 17, 19 e 32 e considerando 26](https://eur-lex.europa.eu/legal-content/IT/TXT/?uri=CELEX%3A32016R0679) · [Supabase, gestione utenti](https://supabase.com/docs/guides/auth/managing-user-data) · [Supabase, proprietà degli oggetti Storage](https://supabase.com/docs/guides/storage/security/ownership).

## Tempi proposti per l’approvazione prima del lancio

Sono soglie operative da validare con il titolare e chi segue la revisione legale. Verificare anche la fattibilità e i termini effettivi dei fornitori.

| Dati | Proposta | Motivo |
|---|---|---|
| Profilo, foto, preferenze, ruoli e altri dati operativi superflui | Avviare la rimozione appena verificata la richiesta. Obiettivo interno entro 7 giorni dalla verifica, rispettando comunque i termini dell’art. 12 e il requisito di agire senza ingiustificato ritardo | Ridurre la finestra di esposizione e avere margine per i controlli |
| Prenotazioni attive | Sospendere la rimozione delle sole informazioni indispensabili fino a chiusura o annullamento della prenotazione. Riesame entro 30 giorni e poi ogni 30 giorni fino alla risoluzione. Valutare singolarmente base giuridica ed eccezione applicabile | Evitare di interrompere una custodia o privare l’altra parte delle informazioni necessarie, senza trattenere i dati estranei |
| Prove per contestazioni o obblighi specifici | Conservare il minimo per la durata dell’obbligo o della necessità probatoria documentata. Riesame ogni 90 giorni; rimozione entro 30 giorni dalla cessazione della necessità, salvo diversa scadenza applicabile | Evitare un termine indistinto e fissare un controllo periodico su ogni eccezione |
| Log di sicurezza ordinari | 30 giorni, con estratto ristretto solo per un incidente o obbligo documentato | Consentire diagnosi e indagini recenti con esposizione limitata |
| Registro minimo delle richieste | 12 mesi dalla chiusura, con separazione o eliminazione dei riferimenti identificativi appena possibile e riesame prima di ogni proroga | Documentare l’esito e gestire contestazioni recenti; mantenere il riferimento tecnico per il ripristino solo per la vita delle copie interessate |
| Backup controllati direttamente | Rotazione massima proposta di 30 giorni. Registro di riapplicazione separato e disponibile fino alla scadenza dell’ultima copia rilevante. Confermare la durata di backup e log dei fornitori prima del lancio | Prevenire reintroduzioni limitando quante copie possono ancora contenere i dati |

Il collaudo SQL su Angel Test Ripristino ha confermato che una prenotazione fittizia accettata impedisce la cancellazione diretta del proprietario, preserva la prenotazione del custode e lascia zero residui del test dopo rollback. La gestione applicativa della chiusura e degli estratti da conservare resta da implementare e approvare.

## Collaudo integrato e recupero isolato

Il titolare ha approvato provvisoriamente i tempi per i soli collaudi. La verifica giuridica precede qualsiasi applicazione definitiva.

Il prototipo su Supabase effimero usa una lista di account in chiusura senza accesso diretto per i client, un controllo prima delle richieste Data API e una policy restrittiva su Storage. Il campione verifica un token emesso prima del blocco. Lo storico fittizio mantiene lo stato della prenotazione per la controparte, svuota la nota e stacca il riferimento all’account eliminato. Il campione non modifica lo schema e lo storico effettivi di Angel. Prima dell’integrazione verificare eventuali hook PostgREST già attivi, l’intero perimetro di RPC, Realtime, URL firmati e accesso ai file.

Per il ripristino completo, acquisire separatamente dump del database e di Auth, inventario degli oggetti Storage con bucket, percorso, proprietario e hash, copie dei file e registro delle cancellazioni più recente del dump. Ripristinare su istanza isolata con accesso client e invio email sospesi. Riapplicare le cancellazioni prima di abilitare l’accesso. Ripristinare via Storage API solo gli oggetti ammessi e verificare SHA-256, proprietà e policy per ogni file fittizio. Verificare che l’utente di controllo possa accedere e scaricare il file previsto, che l’account cancellato e le sue sessioni siano assenti, che i vecchi token e URL non diano accesso e che la controparte veda solo lo storico minimo. Un dump del database da solo non ripristina i file Storage.

## Regole sottoposte all’approvazione finale del titolare

1. **Custodie in corso.** Rinviare solo le operazioni di cancellazione che interromperebbero la custodia in sicurezza o eliminerebbero informazioni indispensabili. Documentare la base applicabile per ogni dato trattenuto, mantenere un canale alternativo e riesaminare entro 30 giorni e poi ogni 30 giorni finché il caso è aperto. Eliminare gli altri dati quando non servono.
2. **Storico della controparte.** Per una custodia conclusa, mostrare solo alla controparte le date essenziali, lo stato e l’esito necessari a documentare la sua custodia. Rimuovere note libere, recapiti, immagini e riferimenti navigabili all’account cancellato. Trattare lo storico come dato personale se rimane collegabile a qualcuno. Non applicare automaticamente il periodo del registro richieste allo storico delle custodie: finalità, base e termine o criterio di fine conservazione vanno validati per questo storico.
3. **Chat, recensioni e Solidale.** Rimuovere dalle viste e dalle copie operative i testi e i riferimenti personali dell’account cancellato. La controparte conserva i propri dati e lo storico minimo previsto, senza una conservazione generalizzata di intere conversazioni. Per statistiche conservare soltanto aggregati effettivamente anonimi. Estrarre singoli elementi probatori solo se necessari per una specifica eccezione.
4. **Contestazioni, obblighi e prove.** Conservare solo gli elementi strettamente necessari se si identifica un obbligo normativo preciso o una necessità concreta per accertare, esercitare o difendere un diritto. Archivio separato e riservato. Registrare ragione, base, categorie, accessi e scadenza; riesame ogni 90 giorni; rimozione appena cessa la necessità, con obiettivo operativo entro 30 giorni e salvo un termine di legge diverso. Comunicare all’interessato l’esito, le eventuali eccezioni e i rimedi applicabili.
5. **Registro, blocco e copie.** Registro minimo delle pratiche fino a 12 mesi dalla chiusura, con riferimenti identificativi separati o rimossi appena possibile. Copie manuali controllate entro 30 giorni. Tenere separati i riferimenti tecnici indispensabili per respingere token residui e riapplicare cancellazioni, solo per il periodo pertinente. Riapplicare il registro prima di riaprire un ripristino.

## Collaudo ospitato del caso semplice

Il titolare ha osservato diniego di un nuovo accesso con la credenziale usata prima della cancellazione: HTTP 400 e messaggio generico «Email o password non corrette». La finalizzazione precedente era stata verificata su Angel Test Ripristino: account Auth, identità, sessioni e notifiche di prova assenti; altri due account fittizi preservati. La Data API aveva respinto la vecchia sessione con HTTP 403 e codice 42501 e Realtime aveva negato B5-POST. Il flusso ospitato del caso senza dipendenze condivise è superato. Nessun altro collaudo necessario per questo caso. Il titolare ha approvato le regole operative sopra. Il blocco 5 è chiuso con 8 verifiche su 8; la validazione giuridica dei periodi resta nel blocco 4.
