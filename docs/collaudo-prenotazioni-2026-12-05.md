# Collaudo prenotazioni — 5 dicembre 2026

## Fase 1: verifica statica (eseguita)
Repository: main. Database: progetto Angel Zampetta Amica.
File letti: cerca-custodi.html, richiedi-prenotazione.html, le-mie-prenotazioni.html.
- Ricerca: RPC geografica e link alla richiesta per custode.
- Richiesta: inserimento in stato in_attesa; controllo accesso, animale, date e auto-prenotazione.
- Database: RLS attiva per prenotazioni, recensioni, eventi; policy di inserimento richiede animale del proprietario, custode ricercabile, data non passata.
- Vincoli: date coerenti, proprietario diverso da custode, esclusione delle sovrapposizioni di prenotazioni accettate.
- Trigger di indisponibilità; transizioni limitate: custode accetta/rifiuta, proprietario annulla mentre in attesa; dati della prenotazione immutabili.
- Trigger per notifiche e cronologia presenti; funzionamento dinamico ancora da verificare.
- Recensioni: una per prenotazione accettata con data finale trascorsa, voto 1–5, commento max 1000 caratteri; inserimento limitato al proprietario.
- Il frontend chiede conferma del servizio effettivamente svolto, ma non esiste stato completata; il DB verifica solo accettazione e data trascorsa. Da definire conferma di conclusione, annullamento dopo accettazione e gestione servizio non svolto.
- Conteggi restituiti da due letture del database non concordanti; non utilizzarli come prova di collaudo.

## Fase 2: prove funzionali da eseguire con account e dati di test isolati
1. Ricerca e selezione custode, richiesta valida, animale proprio.
2. Rifiuto date errate/passate, animale altrui, auto-prenotazione, custode indisponibile.
3. Notifica al custode, accettazione e rifiuto, annullamento da proprietario.
4. Blocco accettazione sovrapposta e transizione non autorizzata; visibilità esclusiva delle parti.
5. Cronologia e notifiche coerenti; controllo dati immutabili.
6. Verifica conclusione del servizio e recensione, blocco anticipata/duplicata/di terzi.
7. Test interfaccia mobile con due sessioni distinte.

Nessun dato utente modificato o eliminato in questa fase. Nessuna modifica applicativa o schema. Esito: verifica statica parziale positiva, collaudo end-to-end non ancora eseguito. Prossimo intervento: prove isolate e definizione del flusso di conclusione; aggiornare questo registro con esiti verificabili.


## Fase 2A — test SQL isolati (eseguiti)
12/12 PASS. Tabelle temporanee create con LIKE INCLUDING DEFAULTS INCLUDING CONSTRAINTS INCLUDING INDEXES, trigger reale public.gestisci_stato_prenotazione, UUID sintetici e claim JWT simulati. Transazione conclusa con ROLLBACK.
- Proprietario non può accettare: PASS
- Proprietario annulla richiesta: PASS
- Estraneo non cambia stato: PASS
- Dati immutabili: PASS
- Custode accetta: PASS
- Blocco sovrapposizione: PASS
- Blocco cambio dopo accettazione: PASS
- Custode rifiuta: PASS
- Date invertite bloccate: PASS
- Auto-prenotazione bloccata: PASS
- Voto fuori intervallo bloccato: PASS
- Recensione duplicata bloccata: PASS

Limiti: le tabelle temporanee non ereditano policy RLS, FK o trigger di notifiche/cronologia; non sono state simulate sessioni browser reali. I PASS verificano i vincoli copiati e la funzione di transizione, non l'intero flusso.

## Fase 2B — conclusione e notifiche (da implementare)
Verifica funzione notifica_risposta_prenotazione: genera notifiche per accettazione e rifiuto, non per annullamento della richiesta. Da aggiungere notifica al custode.
Proposta conservativa: dopo la data di fine, il proprietario conferma il servizio effettivamente svolto tramite un'azione esplicita, registrata dal server. Conservare prenotazioni e recensioni storiche. Consentire la recensione dopo conferma; distinguere periodo terminato da custodia conclusa. Prevedere gestione del servizio non svolto e annullamento dopo accettazione con regole esplicite. Verificare tutte le dipendenze prima di cambiare schema e interfaccia.
Nessuna modifica allo schema o al codice applicativo in questa fase.


## Fase 2B — implementazione completata
Migrazione versionata in docs/sql/conclusione-prenotazioni.sql e applicata in Supabase con esito positivo. Nuovo stato completata, confermabile solo dal proprietario dopo il giorno finale (Europe/Rome); dati immutabili, cronologia tramite trigger esistente, vincolo sovrapposizioni mantenuto. Recensione inseribile solo per custodia completata; recensioni preesistenti conservate. Notifiche annullamento richiesta e completamento inviate al custode tramite trigger. Aggiornate le-mie-prenotazioni.html e notifiche.html; filtro storico e archivio raggiungibili dai link delle notifiche. Nessuna modifica alle righe storiche. 
Test SQL isolati: 7/7 PASS (conferma proprietario; blocco custode, terzo, conferma anticipata, doppia conferma, richiesta pendente, sovrapposizione con custodia completata). Transazione con rollback. Resta verifica dinamica delle policy, consegna notifiche e browser a due account. Non è stato introdotto annullamento dopo accettazione: servizio non svolto indirizzato all'assistenza, da definire flusso dedicato.
