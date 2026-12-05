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
