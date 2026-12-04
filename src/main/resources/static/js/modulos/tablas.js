export function iniciarTablas() {
 document.querySelectorAll('[data-table-search]').forEach(input=>input.addEventListener('input',()=>{const table=document.getElementById(input.dataset.tableSearch);if(!table)return;table.querySelectorAll('tbody tr').forEach(row=>row.hidden=!row.textContent.toLowerCase().includes(input.value.toLowerCase()));}));
}
