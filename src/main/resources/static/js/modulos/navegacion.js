export function iniciarNavegacion() {
 const path=location.pathname;
 document.querySelectorAll('.links a').forEach(a=>{if(new URL(a.href).pathname===path){a.classList.add('active');a.setAttribute('aria-current','page');}});
}
