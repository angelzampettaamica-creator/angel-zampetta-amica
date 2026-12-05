/* Ridimensionamento locale: nessun servizio esterno, nessun invio dell'originale. */
async function preparaFotoAngel(file, avatar=false) {
  const tipi=['image/jpeg','image/png','image/webp'];
  if(!file || !tipi.includes(file.type) || file.size>5*1024*1024 || !file.size)
    throw new Error('Scegli una foto JPG, PNG o WebP fino a 5 MB.');
  const url=URL.createObjectURL(file);
  let canvas;
  try {
    const img=new Image();
    await new Promise((resolve,reject)=>{img.onload=resolve;img.onerror=()=>reject(new Error('Foto non leggibile.'));img.src=url;});
    if(!img.naturalWidth||!img.naturalHeight||img.naturalWidth*img.naturalHeight>40000000)
      throw new Error('Foto troppo grande da elaborare. Riducila e riprova.');
    const lato=avatar?640:1600, limite=avatar?150*1024:450*1024;
    let scala=Math.min(1,lato/Math.max(img.naturalWidth,img.naturalHeight));
    canvas=document.createElement('canvas');
    const ctx=canvas.getContext('2d',{alpha:false});
    if(!ctx)throw new Error('Elaborazione foto non disponibile.');
    for(let i=0;i<5;i++){
      canvas.width=Math.max(1,Math.round(img.naturalWidth*scala));
      canvas.height=Math.max(1,Math.round(img.naturalHeight*scala));
      ctx.fillStyle='#fff';ctx.fillRect(0,0,canvas.width,canvas.height);
      ctx.drawImage(img,0,0,canvas.width,canvas.height);
      for(const qualita of [0.85,0.72,0.60]){
        const blob=await new Promise(resolve=>canvas.toBlob(resolve,'image/jpeg',qualita));
        if(blob?.type==='image/jpeg'&&blob.size>0&&blob.size<=limite)return blob;
      }
      scala*=0.75;
    }
    throw new Error('Non è stato possibile ottimizzare la foto. Prova con un’altra immagine.');
  } finally {URL.revokeObjectURL(url);if(canvas){canvas.width=1;canvas.height=1;}}
}
