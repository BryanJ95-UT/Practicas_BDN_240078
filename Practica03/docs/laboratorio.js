const input=document.querySelector('#search');
const rows=[...document.querySelectorAll('[data-search]')];
input.addEventListener('input',()=>{const q=input.value.trim().toLocaleLowerCase('es');let n=0;for(const row of rows){row.hidden=!row.dataset.search.includes(q);if(!row.hidden)n++;}document.querySelector('#search-status').textContent=`${n} ${n===1?'tabla':'tablas'}`;});
