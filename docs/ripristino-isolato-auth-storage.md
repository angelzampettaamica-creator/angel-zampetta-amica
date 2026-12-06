# Ripristino isolato di Auth e Storage

## Preparazione

- Sorgente esclusiva: istanza Supabase effimera con schema Angel e soli account, sessioni e fotografie fittizi. Destinazione: seconda istanza effimera su porte distinte, vincolata al loopback. Verificare che due origini locali diverse siano attive prima di qualunque import. Netlify e i progetti Supabase ospitati restano fuori da questa prova.
- Creare un account da cancellare e un account di controllo. Per ciascuno, predisporre una sessione e una foto distinta in bucket privato. Verificare la visibilità dello storico per una controparte autorizzata.
- Chiudere le scritture sulla sorgente per ottenere copie coerenti. Esportare dump PostgreSQL con dati Auth e applicativi. Esportare separatamente i file via API Storage, con manifesto per bucket, percorso, proprietario, accesso e SHA-256. Conservare il registro delle cancellazioni separatamente dal dump, con permessi limitati. Usare credenziali effimere e copie temporanee; evitare log di token, hash delle password, URL firmati o chiavi.
- Inventariare ruoli, estensioni, policy e configurazione Auth richiesti per la destinazione. Verificare la compatibilità delle versioni. La configurazione e gli eventuali segreti del fornitore seguono il provisioning della destinazione; nessuna credenziale reale viene copiata.

## Ripristino

1. Avviare la destinazione senza traffico utenti e con posta intercettata localmente. Ripristinare schema e dati applicativi e Auth, tenendo separato il trattamento dei metadati Storage. Evitare righe Storage orfane o duplicate: ricreare gli oggetti tramite API e verificare la proprietà applicativa e le policy, non solo il percorso.
2. Caricare il registro delle cancellazioni più recente, bloccare gli account interessati e riapplicare le cancellazioni prima della riapertura. Importare solo i file ammissibili. Se servono sessioni nuove, invalidare quelle ripristinate e verificare il diniego con credenziali emesse prima del restore.
3. Verificare account e sessioni residue, SHA-256 dei file, accessi di proprietario e estraneo, assenza di oggetti e riferimenti dell’account cancellato e visibilità dello storico minimo. Un errore mantiene l’istanza isolata. Terminare entrambe le istanze ed eliminare le copie temporanee sintetiche dopo il collaudo.

## Stato

Già verificata la riapplicazione su una tabella PostgreSQL fittizia e l’eliminazione di una foto via API separatamente. La sequenza sopra prepara la prova completa. Non risulta ancora un’esecuzione con ripristino coordinato di schema Angel, Auth e file in una seconda istanza.
