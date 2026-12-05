# Angel Zampetta Amica — Roadmap di lancio
Aggiornamento: 5 dicembre 2026.

Legenda: SVILUPPATO non equivale a COLLAUDATO. Un test SQL isolato non sostituisce una sessione browser con due account. Le attività già provate non vanno ripetute salvo regressioni.

## Evidenze già raccolte
- Pet sitting: ricerca geografica, profili, animali, disponibilità, prenotazioni, messaggistica, recensioni, notifiche implementati. 12 test SQL su vincoli e transizioni superati, ulteriori 7 sul completamento superati. Riferimento: collaudo-prenotazioni-2026-12-05.md.
- Solidale: secondo il resoconto della sessione del 4 dicembre, annuncio dimostrativo gatto smarrito a Palosco, approvazione, commenti, segnalazione e archiviazione come infondata dal pannello già provati. Evidenza riportata dalla sessione precedente; non rieseguita oggi.
- Amministrazione: funzioni di gestione collaboratori, moderazione e assistenza presenti; 13 test SQL di accesso non autorizzato superati oggi.
- PWA, condizioni, privacy, regole community e assistenza: pagine presenti, revisione finale ancora necessaria.

## Priorità prima della beta
- [ ] Completare il flusso di annullamento dopo accettazione e servizio non svolto; prevedere assistenza e regole chiare.
- [ ] Collaudo con due utenti: ricerca, richiesta, notifica, accettazione/rifiuto, annullamento, fine servizio, recensione, chat, avatar; accesso e recupero account.
- [ ] Solidale: verificare rifiuto annuncio, visibilità contenuti non approvati, chiusura/risoluzione annuncio, moderazione effettiva, foto, notifiche, limiti anti-spam; evitare di ripetere i casi già provati se invariati.
- [ ] Pannello amministrativo: verifica positiva con ruoli fondatore/amministratore/moderatore, sospensioni, assistenza, audit e recupero errori.
- [ ] Sicurezza: verifica storage, privilegi e ruoli, protezione password, configurazione Auth, rate limits, abuso, dipendenze, backup e ripristino.
- [ ] Revisione grafica e accessibilità mobile; uniformare navigazione, messaggi, notifiche, foto/nome custode.
- [ ] Verificare installazione PWA Android/iOS, aggiornamento cache, comportamento senza rete.
- [ ] Definire privacy, condizioni, responsabilità, contatti, cancellazione e gestione dati, con revisione professionale dove necessaria.
- [ ] Verificare costi reali, limiti dei piani, dominio e sostenibilità. Nessun acquisto o abbonamento senza autorizzazione.
- [ ] Test esterni, raccolta bug, correzioni, regressione, criteri di via libera.
- [ ] Lancio progressivo, monitoraggio, strategia acquisizione; eventuali store come fase distinta.

## Audit sicurezza — 5 dicembre
Supabase Security Advisor: 0 errori di livello ERROR, 11 WARN, 3 INFO. Non equivale a certificazione di sicurezza.
10 WARN: RPC SECURITY DEFINER accessibili ad authenticated; anon non dispone di EXECUTE per tutte e dieci. Esame statico: ricerca e valutazioni richiedono identità, dettagli prenotazioni filtrano per partecipante, gestione collaboratori e assistenza privacy limitate al fondatore, moderazione limitata alla tabella amministratori (da verificare granularità dei ruoli).
1 WARN: protezione password compromesse disattivata; verificare disponibilità e costi nel piano corrente prima di eventuale modifica.
3 INFO: limiti_attivita (private), registro_ruoli e registro_moderazione senza policy, chiusura intenzionale da confermare; accesso diretto ai due registri negato nella prova.
Test reali SQL sotto ruolo authenticated, UUID sintetico, transazione con rollback:
13/13 PASS: dettagli inviate/ricevute, elenco collaboratori, assegnazione ruolo, moderazione annunci/commenti, revisione segnalazione, verifica dati assistenza, lettura prenotazioni/notifiche/messaggi altrui, lettura registri ruoli/moderazione.
Primo tentativo interrotto per permission denied sul registro ruoli; secondo test gestisce correttamente il diniego come risultato atteso. Nessuna autorizzazione concessa, nessuna modifica a dati o schema. Test di identità senza righe proprie; non dimostrano ancora permessi positivi, autenticazione reale o sicurezza globale.
Riferimenti: https://supabase.com/docs/guides/database/database-linter?lint=0029_authenticated_security_definer_function_executable ; https://supabase.com/docs/guides/database/database-linter?lint=0008_rls_enabled_no_policy ; https://supabase.com/docs/guides/auth/password-security#password-strength-and-leaked-password-protection .


## Audit fotografie e Storage — 5 dicembre
Quattro bucket privati, limiti 5 MiB e MIME JPEG/PNG/WebP. Policy: foto animali leggibili e modificabili dal proprietario; avatar e foto custodi visibili agli autenticati per identificazione nella community, scrittura sul proprio percorso; foto Solidale accessibili ad autore, amministrazione e autenticati solo per annunci pubblicati. Nessun accesso anonimo. 4 test SQL di lettura metadati con ruoli anon/authenticated e claim simulati: PASS per anonimato, estraneo foto animali, foto Solidale non pubblicate e lettura proprietario; rollback. Il caso Solidale dipende dai record presenti, non prova ogni stato. Mancano test API upload, sostituzione, download, rimozione e link firmati con account reali; verificare contenuti effettivi e metadati EXIF, limiti anti-abuso, pulizia foto Solidale e orfane. Avatar e foto custodi sono visibili agli iscritti anche se bucket privati; chiarirlo nella privacy e valutare visibilità limitata ai contesti utili.
Correzione i-miei-animali.html: aggiornamento richiede il ritorno di una riga prima di dichiarare successo ed eliminare foto precedente; in caso di zero righe viene segnalato errore e tentata pulizia del nuovo upload. Nessuna modifica ai dati o alle policy. Verifica statica del codice salvato, collaudo browser da eseguire.


## Estensione anti-spam — 5 dicembre
Verificati limiti preesistenti server-side: 30 messaggi/minuto, 10 commenti/minuto, 10 annunci/24h, 5 richieste assistenza/24h. Aggiunti tramite migrazione estensione_limiti_antispam quattro trigger BEFORE INSERT: prenotazioni, segnalazioni profili, segnalazioni Solidale, animali. Limite iniziale prudenziale 20 inserimenti per categoria e account per finestra di 24 ore; calibrabile dopo la beta. Non limita modifiche, accesso in lettura o emergenze tramite altri canali. Nessun acquisto.
12/12 test PASS: per ciascuna categoria 20 operazioni ammesse, 21esima bloccata e reset dopo finestra simulata. Test con tabelle temporanee omonime, funzione reale e claim di un account esistente senza esporre identità; contatori alterati solo nella transazione di prova con rollback. Nessuna modifica persistente ai dati degli utenti. Verifica trigger attivi su tabelle effettive.
SQL versionato in docs/sql/estensione-limiti-antispam.sql. Restano da verificare messaggi di errore nell'interfaccia, rate limit Auth, CAPTCHA, blocco account abusivi, accessi ripetuti in lettura, quote upload e risorse; i limiti non garantiscono da soli assenza di costi o abusi. Changelog pubblico non accessibile in questa sessione; estensione basata sul meccanismo SQL già installato.


## Sospensione operativa account — 5 dicembre
Migrazione sospensione_operativa_account applicata; SQL in docs/sql/sospensione-operativa.sql. Solo fondatore può applicare/revocare sospensioni motivate di utenti non collaboratori; azioni registrate in tabella privata; protezione fondatore e collaboratori, blocco promozione di sospesi. Trigger vietano nuovi messaggi, annunci, commenti, prenotazioni, animali, recensioni e scritture profilo custode; vietano accettazione di nuove custodie se una parte è sospesa; policy restrittive impediscono upload e sostituzione foto nei quattro bucket. Vista custodi_ricerca (security_invoker) esclude sospesi. Lettura, assistenza, segnalazioni e conclusione/rifiuto/annullamento consentiti secondo regole preesistenti; non è un ban Auth, non elimina account o contenuti storici. Il blocco dei messaggi vale anche per custodie in corso: valutare canale alternativo di assistenza e sicurezza dell'animale prima di una sospensione reale.
Pannello amministrazione.html: controlli riservati al fondatore nelle schede profili e segnalazioni; area-personale.html: avviso con collegamento all'assistenza. 11/11 test SQL PASS (diniego utente ordinario, riservatezza stato, protezione fondatore, sospensione, audit, assenza da vista, blocco promozione, stato personale, blocco messaggio, riattivazione, messaggio riabilitato). Prova con claim simulati, account esistenti, tabella temporanea e rollback; nessun account sospeso in modo persistente. L'assenza dalla vista non prova la rimozione di un custode precedentemente visibile; test positivo con profilo custode reale, policy Storage, sessioni browser, ogni trigger, ruoli amministratore/moderatore e avvisi UI ancora necessari. Le funzioni SQL privilegiate espongono solo azioni con controlli fondatore e stato proprio; verificare advisor. Nessun costo sostenuto.


## Annullamento anticipato di prenotazioni confermate — 5 dicembre
Migrazione annullamento_prenotazioni_accettate applicata; SQL versionato in docs/sql/annullamento-prenotazioni-accettate.sql. Entrambe le parti possono annullare una prenotazione accettata prima della data iniziale (Europe/Rome); dal giorno iniziale annullamento diretto bloccato. Richiesta pendente: annullamento solo proprietario, come prima. Cronologia esistente registra autore e stato; trigger di notifica invia all'altra parte il messaggio distinto per autore e periodo. Vincolo sovrapposizioni libera le date annullate. UI le-mie-prenotazioni.html: pulsante, conferma, filtro archivio dopo successo, assistenza dal giorno iniziale. 
10/10 test SQL PASS (estraneo, entrambe le parti, entrambe le notifiche, giorno iniziale, passato, completata, riuso periodo, duplicato). Tabelle temporanee con vincoli copiati, trigger effettivi e notifiche sintetiche nella transazione conclusa con rollback. Nessuna modifica persistente a prenotazioni o notifiche degli utenti. Resta collaudo browser con due account, RLS in sessioni reali, procedura risolutiva assistenza per servizio non svolto e urgenze durante custodia; non è ancora implementata la chiusura amministrativa delle controversie. Regola temporale scelta per prudenza perché prenotazioni a granularità giornaliera, da validare prima del lancio. Nessun costo sostenuto.
