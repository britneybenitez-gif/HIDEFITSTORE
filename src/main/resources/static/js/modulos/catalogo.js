export function iniciarCatalogo() {
 const grid=document.querySelector('#product-grid');
 if(grid){
  const cards=Array.from(grid.querySelectorAll('.product'));
  const search=document.querySelector('#catalog-search'),price=document.querySelector('#filter-price'),sort=document.querySelector('#sort-products');
  const filters=[['category','filter-category'],['size','filter-size'],['color','filter-color']].map(([key,id])=>[key,document.getElementById(id)]);
  filters.forEach(([key,el])=>{[...new Set(cards.map(c=>c.dataset[key]).filter(Boolean))].sort((a,b)=>a.localeCompare(b,'es')).forEach(v=>el.add(new Option(v,v)));});
  const norm=s=>String(s||'').normalize('NFD').replace(/[\u0300-\u036f]/g,'').toLowerCase();
  const update=()=>{let count=0;const q=norm(search.value);cards.forEach(c=>{const show=norm(c.dataset.search+' '+c.dataset.category).includes(q)&&filters.every(([key,el])=>!el.value||c.dataset[key]===el.value)&&(!price.value||Number(c.dataset.price)<=Number(price.value));c.hidden=!show;if(show)count++;});const ordered=[...cards];if(sort.value!=='default')ordered.sort((a,b)=>(Number(a.dataset.price)-Number(b.dataset.price))*(sort.value==='asc'?1:-1));ordered.forEach(c=>grid.append(c));document.getElementById('result-count').textContent=count+' variantes encontradas';document.getElementById('empty-filter').hidden=count!==0;};
  [search,price,sort,...filters.map(x=>x[1])].forEach(el=>el.addEventListener('input',update));document.getElementById('clear-filters').addEventListener('click',()=>{search.value='';price.value='';sort.value='default';filters.forEach(([,el])=>el.value='');update();});update();
 }
}
