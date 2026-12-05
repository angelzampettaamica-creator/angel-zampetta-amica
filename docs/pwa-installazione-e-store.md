
# Fase 8 — Installazione PWA e distribuzione futura

**5 dicembre 2026 · Solo ramo di prova.** Nessun deploy, iscrizione agli store o spesa. Funzioni applicative e indirizzo di avvio esistenti conservati.

## Installazione e avvio

| Voce | Implementazione | Verifica |
| --- | --- | --- |
| Identità e icone | Manifest con ID e scope relativi alla radice dell’app, avvio su Area personale, modalità standalone, nome Angel Zampetta Amica, colori ufficiali e icone ufficiali 192/512. Icona Apple esistente da 180 px. | Convalida del manifest e dell’area sicura dell’icona maskable. Un’app già installata su un origin precedente può richiedere reinstallazione al cambio di host previsto in fase 7. |
| Android | Chrome può generare la schermata di avvio da icona, tema e colore di sfondo del manifest. Il pulsante di installazione usa il prompt del browser quando offerto, altrimenti mostra i passaggi manuali. | Installazione su Chrome Android reale, tema, ritaglio, cold start e riapertura dal launcher restano da verificare. |
| iPhone | Safari → Condividi → Aggiungi alla schermata Home → Apri come app web, se mostrato. Quattro PNG ritratti ricavati dall’icona ufficiale e collegati con media query: 750×1334, 1170×2532, 1179×2556 e 1290×2796. | Safari può mostrare la sua schermata di avvio predefinita per formati/orientamenti non coperti o in base alla versione del sistema. Da verificare su dispositivi iOS reali, inclusi un formato non elencato e il comportamento in landscape. |

## Aggiornamenti e offline

- Registrazione del service worker da tutte le schermate applicative in contesto sicuro. Controllo degli aggiornamenti alla registrazione e al ritorno in primo piano o online, con intervallo minimo di 30 minuti per le verifiche esplicite. Un avviso accessibile segnala la versione in attesa. Si attiva quando le vecchie finestre sono chiuse, senza forzare un ricaricamento mentre si compila un modulo.
- Strategia rete prima di tutto per navigazioni. In assenza di collegamento compare la pagina offline con icona ufficiale e azione «Riprova». La cache riguarda solo la pagina offline e l’icona pubblica, con nome separato per scope e versione. Le API, i dati autenticati, la chat, le prenotazioni e le scritture non sono salvati per l’uso offline o accodati. La protezione applicativa del backend rimane separata da questa cache.
- Serve almeno una visita online riuscita per preparare il fallback. Lo spazio locale può essere liberato dal dispositivo. Un errore HTTP applicativo o un rifiuto di accesso non viene mascherato come assenza di rete.

### Evidenza automatica

Superate le prove per Chromium e WebKit: fallback senza connessione da una rotta applicativa, icona offline, ritorno online con «Riprova», avviso e attesa dell’aggiornamento, attivazione alla riapertura, cache limitata alle due risorse pubbliche e isolamento dei cache estranei. Verificati manifest, sette immagini con dimensioni attese e in Chromium controllo DevTools di installabilità e area sicura maskable. Il primo test Playwright WebKit ha restituito un errore interno con l’emulazione offline; la prova ha avuto successo simulando il guasto di trasporto sull’origine locale per WebKit. [Esecuzione GitHub Actions](https://github.com/angelzampettaamica-creator/angel-zampetta-amica/actions/runs/47567934685).

Le prove usano loopback, traffico esterno bloccato e browser automatizzati. Non simulano l’integrazione nativa della schermata Home; restano da provare installazione su HTTPS reale, icona e avvio su telefono, comportamento aggiornamento con più finestre e flussi Auth/Storage in ambiente di prova.

## Distribuzione futura

| Canale | Strada possibile | Condizioni prima di procedere |
| --- | --- | --- |
| PWA dal browser | Android Chrome e iPhone Safari. Prima opzione gratuita, dopo disponibilità di un origin stabile con HTTPS e collaudo di autenticazione. | Prova manuale su dispositivi reali. Nessun account sviluppatore necessario per aggiungerla alla schermata Home. |
| Google Play | Una Trusted Web Activity con Bubblewrap è una candidata. Richiede un origin stabile, prova di relazione via Digital Asset Links, impronta del certificato di firma corretto e pacchetto Android. | Iscrizione Play Console: 25 USD una tantum. Per nuovi account personali interessati dalla regola: almeno 12 tester in test chiuso per 14 giorni consecutivi prima di richiedere accesso alla produzione. Verificare anche privacy/Data safety e cancellazione sia da app sia da risorsa esterna. Non iscritti. |
| App Store | Valutare un’app nativa o ibrida solo dopo la beta e dopo aver definito funzionalità che aggiungano valore alla versione web. | Apple Developer Program: 99 USD/anno, valuta locale ove prevista. La regola 4.2 richiede più di un sito riconfezionato; rivedere privacy, login di prova e cancellazione dell’account dall’app. Accettazione non garantita. Non iscritti. |

Nessuna notifica push nativa, distribuzione di pacchetti o acquisto è incluso nella fase. Valutare iscrizione, firma e invii agli store solo a seguito di una decisione separata e copertura dei costi della fase 6.

### Fonti

- [Apple: aggiungere una web app alla schermata Home](https://support.apple.com/it-it/guide/iphone/iphea86e5236/ios), [immagini di avvio Safari, guida Apple archiviata](https://developer.apple.com/library/archive/documentation/AppleApplications/Reference/SafariWebContent/ConfiguringWebApplications/ConfiguringWebApplications.html).
- [Manifest, splash e icone maskable](https://web.dev/learn/pwa/web-app-manifest), [ciclo di vita dei service worker](https://developer.mozilla.org/en-US/docs/Web/API/Service_Worker_API/Using_Service_Workers).
- [Google Play: iscrizione](https://support.google.com/googleplay/android-developer/answer/6112435/), [requisiti test](https://support.google.com/googleplay/android-developer/answer/14151465), [Trusted Web Activity](https://developer.chrome.com/docs/android/trusted-web-activity/quick-start), [dati e cancellazione](https://support.google.com/googleplay/android-developer/answer/10144311).
- [Apple Developer Program: iscrizione](https://developer.apple.com/help/account/membership/program-enrollment), [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/).
