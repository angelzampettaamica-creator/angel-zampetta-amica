(()=>{const box=document.getElementById('installa-app'),button=document.getElementById('installa-pulsante'),istruzioni=document.getElementById('installa-istruzioni'),esito=document.getElementById('installa-esito');
let promptInstall=null;
const standalone=()=>window.matchMedia('(display-mode: standalone)').matches||window.navigator.standalone===true;
function stato(){if(box)box.hidden=standalone();}
stato();window.matchMedia('(display-mode: standalone)').addEventListener?.('change',stato);
if('serviceWorker' in navigator&&window.isSecureContext)navigator.serviceWorker.register('./sw.js',{scope:'./',updateViaCache:'none'}).catch(()=>console.warn('Funzione offline non disponibile.'));
window.addEventListener('beforeinstallprompt',event=>{if(!button||standalone())return;event.preventDefault();promptInstall=event;button.textContent='Installa Angel Zampetta Amica';});
window.addEventListener('appinstalled',()=>{promptInstall=null;if(box)box.hidden=true;});
if(button)button.addEventListener('click',async()=>{if(!promptInstall){if(istruzioni)istruzioni.open=true;return;}const richiesta=promptInstall;promptInstall=null;button.disabled=true;try{await richiesta.prompt();const scelta=await richiesta.userChoice;if(scelta.outcome==='accepted'){if(esito)esito.textContent='Installazione accettata.';}else{if(esito)esito.textContent='Puoi installarla anche dal menu del browser.';if(istruzioni)istruzioni.open=true;}}catch{if(istruzioni)istruzioni.open=true;}finally{button.disabled=false;stato();}});
})();