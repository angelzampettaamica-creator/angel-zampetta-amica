
# Fase 6 — Piano economico di Angel Zampetta Amica

**5 dicembre 2026 · Simulazione, nessun servizio attivato.** Obiettivo: beta gratuita, nessun esborso netto a carico del fondatore e Solidale sempre gratuito. I numeri sono ipotesi da validare con dati effettivi. I surplus sono risultati operativi prima delle imposte sul reddito e delle spese di avvio non preventivate.

## 1. Modello in tre passaggi

| Passaggio | Offerta | Condizione per procedere |
| --- | --- | --- |
| Collaudo e beta invitata | Pet sitting gratuito per entrambe le parti come uso della piattaforma. Nessuna commissione, abbonamento, pubblicità o pagamento in app. Solidale gratuito. Partire con un gruppo contenuto e budget monetario incrementale €0. | Hosting, email e supporto compatibili e senza incremento di spesa; completati i collaudi e le verifiche di fase 5. Se manca un prerequisito, mantenere il collaudo con account fittizi o rinviare la beta. |
| Crescita finanziata | Mantenere ricerca, profilo base, prenotazioni e Solidale accessibili. Misurare disponibilità a pagare per strumenti aggiuntivi o per pagamenti protetti. Valutare uno sponsor locale come copertura ponte, senza profilazione. | Prima di un costo fisso, disponibilità di cassa reale o copertura già incassata da terzi. Budget sostenibile nello scenario prudente; nessun impegno da finanziare con ricavi futuri ipotetici. |
| Monetizzazione facoltativa | Commissione trasparente sulle sole custodie a pagamento intermediate; piano facoltativo per strumenti del custode; eventuale pubblicità contestuale sul Pet sitting. | Verifiche legali e fiscali, contratto con il fornitore dei pagamenti, prove di rimborsi e riconciliazione, margine unitario positivo e anticipo del fondatore pari a zero. |

**Solidale resta gratuito** per pubblicazione, ricerca, commenti e segnalazioni, senza priorità a pagamento, commissioni sulle adozioni o annunci pubblicitari nel piano base. Eventuali sponsor non ottengono dati degli iscritti, vantaggi nella moderazione o condizionamento della visibilità. Manteniamo distinti i costi della community e i ricavi del Pet sitting.

## 2. Infrastruttura gratuita e primi colli di bottiglia

| Componente | Dato verificato o ipotesi | Decisione economica |
| --- | --- | --- |
| Supabase Free | 500 MB database per progetto, 1 GB file, 5 GB di egress e 5 GB cached con quote distinte, 50.000 MAU; al massimo 2 progetti attivi Free e sospensione dopo una settimana di inattività. Le quote di traffico si misurano per organizzazione. | Il tetto teorico MAU non è la capienza utile. Fattori più vicini: download foto, egress API, dimensione del DB e inattività. Quotare insieme uso di produzione e prova. Niente upgrade automatico. |
| Supabase Pro, riferimento | Da 25 USD/mese, primo progetto incluso; ulteriori da 10 USD/mese. 8 GB disco per progetto, 100 GB file, 250 GB egress e 250 GB cached con tariffe distinte oltre soglia, secondo configurazione. | Simulato un solo progetto attivo sul piano a pagamento. Se resta un secondo progetto a pagamento, aggiungerlo al preventivo. Imposte, cambio, compute e condizioni vanno verificati. Il cap non equivale a blocco di ogni possibile addebito. |
| Frontend | GitHub Pages ha restrizioni per attività commerciali e sconsiglia transazioni sensibili. Cloudflare Pages è una candidata per il frontend statico, con richieste statiche gratuite e 500 build mensili Free. Pages Functions hanno limiti distinti. | GitHub resta strumento di sviluppo e collaudo; verifica di idoneità prima di accessi reali. Confrontare la migrazione in fase 7. Le pagine statiche non includono il traffico Supabase né il backend dei pagamenti. |
| Email account | SMTP integrato Supabase: indirizzi autorizzati del team e limite attuale 2 messaggi/ora. Resend transazionale Free indica 3.000/mese e 100/giorno, con verifica del dominio per uso su destinatari esterni. | Non considerare il recupero password pubblico a costo zero senza verificare dominio mittente già disponibile e verificabile, DNS, configurazione SMTP e limiti. Un sottodominio web gratuito non implica un dominio email verificabile. Se manca un mittente idoneo a costo incrementale zero o una copertura esterna, non aprire le iscrizioni pubbliche. |
| Dominio, backup e gestione | Il dominio personalizzato può avere rinnovi; copie, restore, moderazione, assistenza, privacy, consulenza e verifiche hanno costi monetari o di tempo. Backup giornalieri del piano Pro con ritenzione documentata da Supabase. | Nessun nuovo dominio nella beta a €0. Usare il piano di backup protetto già collaudato, con tempo e capacità contabilizzati. Prima di aprire al pubblico preventivare costi di avvio, esercizio, contratto e rinnovi. |

Punto di partenza storico registrato il 5 dicembre: circa 15,6 MB di database, 7,17 MB di file da metadati, 3 file e 4 account. Non è una lettura aggiornata di fatturazione né permette di stimare il traffico a partire da quattro account.

### Capacità di riferimento, non previsione

Ipotesi esplicite: 8 MB di egress non in cache per utente attivo al mese; 0,04 MB di crescita DB per utente attivo al mese; nuovi utenti pari al 30% degli attivi, con 0,60 MB di upload per nuovo utente. Per database e file si sommano sei mesi a regime al punto di partenza storico, senza cancellazioni nel modello. I tempi effettivi di conservazione dipendono dalla fase 5. MB e GB decimali. L'egress cached va misurato a parte e non compensa lo sforamento della quota non in cache.

| Utenti attivi/mese | Egress non in cache/mese | Database dopo 6 mesi | File dopo 6 mesi | Lettura operativa |
| ---: | ---: | ---: | ---: | --- |
| 100 | 0,8 GB | 40 MB | 115 MB | Ordine di grandezza di una beta invitata, se email, privacy e assistenza sono pronte. |
| 500 | 4 GB | 136 MB | 547 MB | 80% del traffico Free ipotizzato. Non ampliare automaticamente. |
| 2.000 | 16 GB | 496 MB | 2,17 GB | Egress e file oltre Free, database quasi al limite. |
| 10.000 | 80 GB | 2,42 GB | 10,81 GB | Richiede capacità finanziata, misura della concorrenza e capacità di assistenza. |
| 50.000 | 400 GB | 12,02 GB | 54,01 GB | Oltre egress e disco inclusi del riferimento Pro. Anche supporto e posta possono dominare la spesa. |

A 8 MB per attivo, il 70% dei 5 GB non in cache si raggiunge intorno a 438 utenti attivi, il 90% intorno a 563. A 3 o 20 MB, il 70% si sposta rispettivamente a circa 1.167 o 175 attivi. A 50.000 attivi il modello stima 150 GB egress non in cache e circa 4 GB disco oltre le inclusioni Pro: ai listini indicati, circa 14 USD/mese di eccedenze ipotetiche in aggiunta alla base, solo dove fatturabili. Non comprende ulteriori progetti, CPU, email, imposte e operatività, e non raccomanda di disattivare il cap.

**Soglie di beta:** allerta interna al 70% di una quota rilevante o se il trend indica che sarà superata entro 30 giorni. Al 90% sospendere nuovi inviti o nuovi upload non essenziali, salvaguardando custodie aperte, assistenza e accesso a Solidale, quindi rivalutare capacità e finanziamento. Controllare anche il limite giornaliero email. Metriche settimanali: DB, egress distinto, file, posta, errori, tempo di supporto, custodie concluse e domanda locale. Evitare cancellazioni di dati o sospensioni indiscriminate per rientrare nelle quote.

## 3. Commissioni, abbonamento e pubblicità

### Commissione di servizio

Prova economica: il custode riceve 40 € lordi per la custodia, il proprietario pagherebbe una commissione Angel del 5–12% esposta prima della conferma. Con l’8%, l’addebito complessivo sarebbe 43,20 €. È una proposta da testare, non un prezzo deciso. Le condizioni devono spiegare a chi spetta ogni importo, lo stato che fa maturare il ricavo e come funzionano annullamenti e rimborsi. Nella beta si possono rilevare intenzioni di acquisto senza addebiti.

Per evitare di contare come ricavo il transato del custode, il margine considera solo la commissione Angel. Assunzioni di calcolo: divisione per 1,22 come ipotesi prudenziale di imposta inclusa sulla commissione da confermare; carta SEE standard 1,5% + 0,25 € sull’addebito totale; profilo Connect in cui la piattaforma gestisce le tariffe, 2 € per custode pagato al mese, più 0,25% del bonifico e 0,10 € per bonifico; un bonifico mensile per custode; riserva variabile illustrativa di 0,20 € per prenotazione. Commissioni, imposte, rimborsi, riserve e responsabilità di saldo devono essere verificati col prestatore. I costi originali possono restare a carico anche in caso di rimborso.

**Formula:** con valore della custodia P, aliquota della commissione t e n custodie per custode pagato ogni mese, margine = P×t/1,22 − [1,5%×P×(1+t)+0,25] − 0,25%×P − 2,10/n − 0,20.

| Commissione su 40 € | 1 custodia per custode/mese | 2 | 4 | 8 |
| ---: | ---: | ---: | ---: | ---: |
| 5% | −1,64 € | −0,59 € | −0,07 € | 0,20 € |
| 8% | −0,68 € | 0,37 € | 0,90 € | 1,16 € |
| 10% | −0,03 € | 1,02 € | 1,54 € | 1,81 € |
| 12% | 0,61 € | 1,66 € | 2,19 € | 2,45 € |

La densità per custode è decisiva. L’8% con una sola custodia mensile perde denaro prima dei costi fissi. Confrontare anche il modello in cui il prestatore definisce le tariffe per i custodi: cambiano chi sostiene i costi, possibilità di commissione, rimborsi ed esperienza utente. Verificare che non si generino costi bancari o responsabilità di saldo a carico del fondatore senza riserva. Nessuna custodia di fondi per proprio conto nel modello proposto.

### Piano facoltativo per custodi

Ipotesi 4,99 €/mese per funzioni aggiuntive, per esempio esportazione calendario, promemoria configurabili e riepiloghi attività. Profilo base, visibilità ordinaria, ricerca, richieste e messaggistica restano nel piano gratuito. Nessuna priorità a pagamento nel progetto Solidale. Margine illustrativo: 4,99/1,22 − (1,5%×4,99+0,25) − 0,7%×4,99 per Billing = **3,73 €/mese** prima di supporto aggiuntivo e imposte sul reddito. Misurare adozione, disdette, utilità e cannibalizzazione con un sondaggio volontario prima di attivare qualsiasi piano.

### Entrate pubblicitarie e sponsorship

Base di piano **0 €**. Solo per sensibilità, 8 impression per utente attivo, 50% di riempimento e CPM netto ipotetico di 1,50 € producono 0,006 € per utente attivo/mese. A 2.000 attivi sarebbero 12 €; a 10.000, 60 €. Sono ipotesi, non quotazioni né ricavi garantiti. Preferire, se da valutare, sponsorship contestuale e riconoscibile nelle aree Pet sitting, senza cessione di dati e fuori da login, chat, annunci e procedure di assistenza. Eventuale tracciamento pubblicitario va valutato secondo la fase 5 e non è incluso nel modello base. La copertura di cassa con sponsor va contata soltanto una volta incassata e al netto dei relativi costi/obblighi.

## 4. Simulazioni mensili e pareggio

Valori arrotondati alla fine, usando margini non arrotondati. Ipotesi a regime: margine prenotazione 0,89995 € (8%, media 4 per custode), 3,73038 € per abbonato e pubblicità zero. Le prenotazioni in tabella sono quelle concluse e monetizzate, non tutte le richieste. Abbonamenti e volume sono ipotesi di adozione indipendenti dai MAU, non previsioni. Si assume che i 2.000 attivi possano generare 120 prenotazioni monetizzate e 15 abbonamenti. Non è ancora dimostrato.

| Utenti attivi/mese | Prenotazioni monetizzate | Abbonati | Budget monetario mensile | Contributo dopo costi variabili | Saldo di cassa operativo |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 100 | 0 | 0 | 0 € | 0 € | 0 € |
| 500 | 0 | 0 | 0 € | 0 € | 0 € |
| 2.000 | 120 | 15 | 55 € | 163,95 € | 108,95 € |
| 10.000 | 700 | 80 | 125 € | 928,40 € | 803,40 € |
| 50.000 | 4.000 | 400 | 350 € | 5.091,96 € | 4.741,96 € |

I 55/125/350 € sono stanziamenti ipotetici, non preventivi: rispettivamente 40/65/125 € di infrastruttura e 15/60/225 € di presidio monetario e riserva fissa. Da sostituire con offerte effettive e aggiungere costi una tantum, eventuali assicurazioni, gestione fiscale, conformità e contenzioso. Le ore del fondatore non sono uscite di cassa, ma pesano sulla sostenibilità: con 5/12/35 ore a 15 €/ora, i saldi dei tre scenari paganti diventano **33,95 € / 623,40 € / 4.216,96 €**. Anche la beta a €0 richiede tempo, da rilevare senza confonderlo con assenza di spese.

| Costo da coprire/mese | Solo prenotazioni all’8% | Solo abbonati a 4,99 € | Solo pubblicità ipotetica |
| ---: | ---: | ---: | ---: |
| 55 € | 62 | 15 | 9.167 utenti attivi |
| 125 € | 139 | 34 | 20.834 utenti attivi |
| 350 € | 389 | 94 | 58.334 utenti attivi |

Formula per una combinazione: prenotazioni necessarie = arrotondamento per eccesso di max(0, costo − abbonati×3,73038 − ricavo pubblicitario netto effettivo) / 0,89995. A 55 € con 10 abbonati e nessuna pubblicità servono 20 prenotazioni; includendo 5 ore di lavoro da 15 €, il costo sale a 130 €, pari a 145 prenotazioni oppure 35 abbonati se usati separatamente.

**Stress a 2.000 attivi.** Con metà delle prenotazioni e 7 abbonati, una media di 2 custodie per custode pagato porta il saldo a −6,39 €/mese; se la media scende a 1, il saldo diventa −69,39 €. In una fase senza incassi il deficit sarebbe almeno 55 €/mese. A 10.000 attivi, metà dei volumi e 2 custodie per custode darebbero +155,45 €, mentre a 1 custodia per custode darebbero −212,05 €. Non assumere che la crescita assorba automaticamente perdite unitarie.

## 5. Regola finanziaria e criteri per il via libera

- **Nessun anticipo del fondatore.** Impegnare soltanto somme già coperte da cassa del progetto o da terzi. Per la fase a costo, proporre liquidità minima equivalente a tre mesi di costi fissi, più avvio una tantum, imposte stimate, rimborsi e contestazioni. A 55 €/mese il minimo di riserva fissa è 165 €, prima delle altre voci. Non usare importi dovuti ai custodi come cassa disponibile.
- **Fase a pagamento solo dopo autorizzazione.** Prima del passaggio, confermare costi e fatture, regime fiscale e IVA, soggetto che incassa, gestione custodi privati/professionisti, adempimenti eventualmente applicabili, condizioni, flussi di verifica del prestatore di pagamento, tempi di accredito e responsabilità per rimborsi/chargeback. Separare raccolta interesse da acquisto. Tenere un prospetto di cassa oltre al conto economico.
- **Controlli del pilot.** Per quattro settimane rilevare MAU e costi unitari di traffico, mail e supporto, tasso richieste → custodie completate, ripetizione per custode, cancellazioni e disponibilità a pagare. Aggiornare le ipotesi prima di estendere gli inviti. Se il caso prudente è in perdita e non c’è copertura già incassata, restare alla capacità gratuita e rinviare l’espansione.
- **Dati mancanti.** Dashboard consumi reale, capacità locale di domanda e offerta, margini dopo rimborsi, disponibilità di dominio/mittente senza incremento di spesa, preventivi di tutela legale e assicurativa, opzioni e oneri fiscali. Nessun acquisto, abbonamento o incasso avviato con questo piano.

## Fonti e riferimenti

Listini consultati il 5 dicembre 2026. Ricontrollare prima di qualsiasi adesione.

- [Supabase: piani e quote](https://supabase.com/pricing), [egress](https://supabase.com/docs/guides/platform/manage-your-usage/egress), [SMTP](https://supabase.com/docs/guides/auth/auth-smtp).
- [GitHub Pages: limiti d’uso](https://docs.github.com/en/pages/getting-started-with-github-pages/github-pages-limits), [Cloudflare Pages: pricing](https://developers.cloudflare.com/pages/functions/pricing/), [limiti](https://developers.cloudflare.com/pages/platform/limits/).
- [Resend: pricing transazionale](https://resend.com/pricing?product=transactional), [verifica dei domini](https://resend.com/docs/dashboard/domains/introduction).
- [Stripe Italia: pagamenti](https://stripe.com/it/pricing), [Connect](https://stripe.com/it/connect/pricing), [Billing](https://stripe.com/it/billing/pricing), [commissioni sui rimborsi](https://support.stripe.com/questions/understanding-fees-for-refunded-payments?locale=it-IT).
- [Garante: cookie e strumenti di tracciamento](https://www.garanteprivacy.it/home/docweb/-/docweb-display/docweb/9677876), [dossier legale del progetto](revisione-legale-fase-5.md).
