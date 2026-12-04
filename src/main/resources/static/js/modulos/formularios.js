// Confirmaciones de acciones destructivas, sin JavaScript incrustado en HTML.
export function iniciarFormularios() {
 document.querySelectorAll('form[data-confirm]').forEach(form => {
  form.addEventListener('submit', event => {
   if (!window.confirm(form.dataset.confirm)) event.preventDefault();
  });
 });
}
