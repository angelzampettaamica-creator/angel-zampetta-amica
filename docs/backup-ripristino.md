# Piano di backup e ripristino — Angel Zampetta Amica

Stato 5 dicembre 2026: procedura predisposta, primo backup reale e ripristino di prova ancora da effettuare. Nessuna copia di dati personali nel repository pubblico.

## Frequenza e conservazione proposte
- Durante sviluppo: prima di ogni modifica importante e almeno settimanalmente.
- Durante beta/lancio: copia giornaliera; obiettivo perdita massima 24 ore, da validare mediante prova. Conservare 7 copie giornaliere e 4 settimanali in archivi cifrati privati, con una seconda copia separata. Rivedere conservazione e cancellazioni nella fase privacy.
- Controllare ogni giorno consumi ufficiali e segnalazioni; soglia preventiva 70%, urgente 90%. Dashboard fondatore: misure indicative, non traffico mensile, non backup automatici, non notifiche automatiche.

## Prima copia sul computer del fondatore
1. Preparare cartella privata cifrata fuori da GitHub e dalle cartelle pubbliche; conservare credenziali nel gestore password. Non inviarle via chat, non inserirle nei file del progetto.
2. Installare Supabase CLI e Docker secondo documentazione ufficiale; usare il collegamento al progetto dal Dashboard (Connect, session pooler o direct connection secondo rete). Verificare supabase db dump --help. Usare la stringa di connessione solo localmente, evitando cronologia shell e log.
3. In una cartella di backup privata eseguire le esportazioni documentate (CONNECTION_STRING è un segnaposto, non una credenziale):
   supabase db dump --db-url "[CONNECTION_STRING]" -f roles.sql --role-only
   supabase db dump --db-url "[CONNECTION_STRING]" -f schema.sql
   supabase db dump --db-url "[CONNECTION_STRING]" -f data.sql --use-copy --data-only
   Seguire la guida ufficiale anche per modifiche personalizzate agli schemi auth/storage e verifica dei dati presenti. Verificare che siano inclusi gli schemi privati, i ruoli, le policy, gli account e i dati. I tre dump non costituiscono necessariamente una fotografia atomica: eseguirli durante finestra senza scritture.
4. Copiare separatamente tutti gli oggetti dei bucket Storage dal Dashboard, mantenendo nome bucket e percorso, oppure utilizzare CLI/S3 secondo documentazione. Non basta il metadato SQL. Verificare conteggi, byte, integrità e file apribili.
5. Registrare configurazioni Auth (redirect, provider, SMTP, limiti), estensioni, configurazione bucket, versione codice GitHub, hosting, dominio e DNS in un archivio privato; gestire i segreti separatamente e non pubblicarli.
6. Verificare esito dei comandi e dimensioni; calcolare SHA-256 per ciascun file (Get-FileHash su PowerShell o sha256sum), registrare data, conteggi e versione; cifrare e duplicare la copia. Non chiamare riuscito un backup incompleto.

## Prova di recupero obbligatoria
- Non ripristinare mai sulla produzione per fare prove.
- Preparare istanza Supabase locale o progetto separato dopo verifica dei costi, con versione PostgreSQL/estensioni compatibili, notifiche e integrazioni esterne disattivate. Seguire la guida ufficiale per ripristino di ruoli, schema e dati, e copia dei file tramite API Storage.
- Controllare conteggi utenti, prenotazioni, messaggi, annunci, fotografie; RLS, accesso fondatore, ricerca, prenotazioni e notifiche. Non condividere dati personali ripristinati; cancellare in sicurezza l'istanza di prova alla fine.
- Annotare tempo effettivo e anomalie. In incidente reale: sospendere scritture, salvare stato residuo, valutare perdita di dati, ripristinare prima in ambiente separato, validare e pianificare riattivazione; nessuna sovrascrittura senza autorizzazione.

## Documentazione
https://supabase.com/docs/guides/platform/backups
https://supabase.com/docs/guides/platform/migrating-within-supabase/backup-restore
https://supabase.com/docs/guides/storage/management/download-objects

## Criterio di chiusura step 1
Monitoraggio tecnico funzionante + prima copia completa privata verificata + ripristino di prova riuscito. Al momento manca il primo backup completo e la prova: il connettore non offre esportazione completa database e file né accesso CLI autenticato. Nessun costo attivato.