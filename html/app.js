const API = `http://localhost:4567/api/libros`;

// Helpers
const qs = (s) => document.querySelector(s);
const ce = (t) => document.createElement(t);
const toInt = (v) => (v === '' || v === null ? null : parseInt(v, 10));

// Elementos
const tbody = qs('#booksTbody');
const form = qs('#bookForm');
const formTitle = qs('#formTitle');
const searchInput = qs('#searchInput');

const inputs = {
  id: qs('#bookId'),
  titulo: qs('#titulo'),
  autor: qs('#autor'),
  isbn: qs('#isbn'),
  descripcion: qs('#descripcion'),
  anio_publicacion: qs('#anio_publicacion'),
  genero: qs('#genero'),
  copias_disponibles: qs('#copias_disponibles'),
};

async function fetchJSON(url, options = {}) {
  const res = await fetch(url, {
    headers: { 'Content-Type': 'application/json' },
    ...options,
  });
  const text = await res.text();
  try { return JSON.parse(text); } catch { return text; }
}

function renderRow(libro) {
  const tr = ce('tr');
  tr.innerHTML = `
    <td>${libro.id}</td>
    <td>${libro.titulo}</td>
    <td>${libro.autor}</td>
    <td>${libro.isbn}</td>
    <td>${libro.genero ?? ''}</td>
    <td>${libro.copias_disponibles ?? 0}</td>
    <td>
      <button data-action="edit" data-id="${libro.id}">Editar</button>
      <button class="danger" data-action="delete" data-id="${libro.id}">Eliminar</button>
    </td>
  `;
  return tr;
}

async function loadAll() {
  const data = await fetchJSON(API);
  tbody.innerHTML = '';
  (Array.isArray(data) ? data : []).forEach((libro) => tbody.appendChild(renderRow(libro)));
}

async function search() {
  const q = searchInput.value.trim();
  if (!q) return loadAll();
  const data = await fetchJSON(`${API.replace('/api/libros','')}/api/libros/buscar/${encodeURIComponent(q)}`);
  tbody.innerHTML = '';
  (Array.isArray(data) ? data : []).forEach((libro) => tbody.appendChild(renderRow(libro)));
}

function resetForm() {
  form.reset();
  inputs.id.value = '';
  formTitle.textContent = 'Crear libro';
}

function fillForm(libro) {
  inputs.id.value = libro.id;
  inputs.titulo.value = libro.titulo ?? '';
  inputs.autor.value = libro.autor ?? '';
  inputs.isbn.value = libro.isbn ?? '';
  inputs.descripcion.value = libro.descripcion ?? '';
  inputs.anio_publicacion.value = libro.anio_publicacion ?? '';
  inputs.genero.value = libro.genero ?? '';
  inputs.copias_disponibles.value = libro.copias_disponibles ?? 1;
  formTitle.textContent = 'Editar libro';
}

tbody.addEventListener('click', async (e) => {
  const btn = e.target.closest('button');
  if (!btn) return;
  const id = btn.dataset.id;
  const action = btn.dataset.action;

  if (action === 'edit') {
    const libro = await fetchJSON(`${API}/${id}`);
    if (!libro || libro.error) return alert('No se pudo cargar el libro');
    fillForm(libro);
  }

  if (action === 'delete') {
    if (!confirm('¿Eliminar este libro?')) return;
    const res = await fetchJSON(`${API}/${id}`, { method: 'DELETE' });
    if (res && res.message) {
      await loadAll();
      resetForm();
    } else {
      alert(res.error || 'No se pudo eliminar');
    }
  }
});

form.addEventListener('submit', async (e) => {
  e.preventDefault();
  const payload = {
    titulo: inputs.titulo.value.trim(),
    autor: inputs.autor.value.trim(),
    isbn: inputs.isbn.value.trim(),
    descripcion: inputs.descripcion.value.trim() || null,
    anio_publicacion: toInt(inputs.anio_publicacion.value),
    genero: inputs.genero.value.trim() || null,
    copias_disponibles: toInt(inputs.copias_disponibles.value) ?? 0,
  };
  const id = inputs.id.value;
  const method = id ? 'PUT' : 'POST';
  const url = id ? `${API}/${id}` : API;
  const res = await fetchJSON(url, { method, body: JSON.stringify(payload) });
  if (res && !res.error) {
    await loadAll();
    resetForm();
  } else {
    alert((res && res.error) ? res.error : 'Error al guardar');
  }
});

qs('#resetBtn').addEventListener('click', resetForm);
qs('#reloadBtn').addEventListener('click', loadAll);
qs('#searchBtn').addEventListener('click', search);

// Inicializar
loadAll();
