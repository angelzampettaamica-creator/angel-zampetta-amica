/* Comune italiano: suggerimenti e verifica condivisi con il motore geografico. */
const comuneItaliano=(()=>{
  function collega(db, campo, info){
    const lista=document.createElement('datalist');
    lista.id=campo.id+'-archivio-nazionale';
    campo.setAttribute('list',lista.id);
    campo.setAttribute('autocomplete','off');
    campo.maxLength=100;
    campo.insertAdjacentElement('afterend',lista);
    let seq=0,timer;
    campo.addEventListener('input',()=>{
      const v=++seq;clearTimeout(timer);lista.replaceChildren();campo.setCustomValidity('');
      const q=campo.value.trim();
      if(info)info.textContent='Scegli il comune con la sigla della provincia.';
      if(q.length<2||q.includes('('))return;
      timer=setTimeout(async()=>{
        try{
          const {data,error}=await db.rpc('suggerisci_comuni_italiani',{p_testo:q});
          if(v!==seq)return;
          if(error)throw error;
          for(const c of data||[]){const o=document.createElement('option');o.value=c.nome+' ('+c.provincia+')';lista.append(o);}
        }catch{if(v===seq&&info)info.textContent='Suggerimenti non disponibili. La verifica avverrà al salvataggio.';}
      },250);
    });
    async function verifica(){
      const valore=campo.value.trim();
      campo.setCustomValidity('');
      if(!valore){campo.setCustomValidity('Indica il comune.');campo.reportValidity();return null;}
      try{
        const {data,error}=await db.rpc('verifica_comune_italiano',{p_testo:valore});
        if(error)throw error;
        if(campo.value.trim()!==valore){if(info)info.textContent='Comune modificato: riprova il salvataggio.';return null;}
        if(!data){campo.setCustomValidity('Comune non riconosciuto o ambiguo. Seleziona nome e provincia.');campo.reportValidity();return null;}
        campo.value=data;if(info)info.textContent='Comune verificato: '+data;return data;
      }catch{if(info)info.textContent='Verifica del comune non disponibile. Riprova.';else alert('Verifica del comune non disponibile. Riprova.');return null;}
    }
    return {verifica};
  }
  return {collega};
})();