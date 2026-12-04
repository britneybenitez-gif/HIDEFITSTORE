export function iniciarProductos() {
 document.querySelectorAll('.edit-product').forEach(button=>button.addEventListener('click',()=>{const form=document.getElementById('formActualizarProducto');if(!form)return;const d=button.dataset;for(const [name,key] of Object.entries({id:'id',nombre:'name',categoria:'category',marca:'brand',precio:'price',descripcion:'description'})){form.elements.namedItem(name).value=d[key]||'';}form.scrollIntoView({block:'center'});form.elements.namedItem('nombre').focus();}));
}
