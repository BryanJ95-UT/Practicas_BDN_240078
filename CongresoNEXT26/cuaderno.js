const days=[{id:23,label:'Lunes'},{id:24,label:'Martes'},{id:25,label:'Miércoles'},{id:26,label:'Jueves'},{id:27,label:'Viernes'}];
let selected=23;
const escape=s=>String(s).replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
function render(){
 document.querySelector('#day-tabs').innerHTML=days.map(d=>`<button class="${d.id===selected?'active':''}" aria-pressed="${d.id===selected}" data-day="${d.id}"><strong>${d.id}</strong>${d.label}</button>`).join('');
 const q=document.querySelector('#event-search').value.trim().toLocaleLowerCase('es');
 const list=agenda.filter(e=>e.day===selected&&`${e.title} ${e.speaker}`.toLocaleLowerCase('es').includes(q));
 document.querySelector('#event-status').textContent=`${list.length} actividades`;
 document.querySelector('#event-list').innerHTML=list.length?list.map(e=>`<article class="event"><time>${escape(e.start)}</time><div class="event-content"><header class="event-heading">${e.photos.some(p=>p.kind==='portrait')?`<img class="speaker-photo" src="${escape(e.photos.find(p=>p.kind==='portrait').src)}" alt="${escape(e.speaker)}" loading="lazy">`:''}<div><h3>${escape(e.title)}</h3><div class="speaker">${escape(e.speaker)}</div><p class="event-meta">${escape(e.place)} · ${e.day} de noviembre de 2026</p></div></header><div class="event-idea"><h4>Idea clave</h4><p>${escape(e.idea)}</p></div>${e.photos.some(p=>p.kind==='slide')?`<div class="event-photos">${e.photos.filter(p=>p.kind==='slide').map((p,i)=>`<a href="${escape(p.src)}" target="_blank" rel="noopener" aria-label="Ampliar imagen ${i+1} de ${escape(e.title)}"><img src="${escape(p.src)}" alt="${escape(e.title)} · imagen ${i+1}" loading="lazy" decoding="async"></a>`).join('')}</div>`:''}</div></article>`).join(''):'<div class="event-empty">No hay actividades registradas para esta selección.</div>';
}
document.querySelector('#day-tabs').addEventListener('click',event=>{const b=event.target.closest('[data-day]');if(b){selected=Number(b.dataset.day);render();}});
document.querySelector('#event-search').addEventListener('input',render);
render();
