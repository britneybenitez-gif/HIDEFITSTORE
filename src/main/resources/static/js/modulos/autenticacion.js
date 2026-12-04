export function iniciarAutenticacion() {
 document.querySelectorAll('.password-toggle').forEach(b=>b.addEventListener('click',()=>{const input=b.parentElement.querySelector('input');const visible=input.type==='password';input.type=visible?'text':'password';b.textContent=visible?'Ocultar':'Ver';b.setAttribute('aria-label',visible?'Ocultar contraseña':'Mostrar contraseña');}));
}
