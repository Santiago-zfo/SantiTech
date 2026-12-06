import { useEffect, useState } from 'react';
import { catalogo } from './catalogo';

const API = import.meta.env.VITE_API_URL || '';
const moneda = new Intl.NumberFormat('es-CO', {
  style: 'currency', currency: 'COP', maximumFractionDigits: 0
});

async function solicitar(ruta, opciones) {
  const respuesta = await fetch(API + '/api/' + ruta, opciones);
  const datos = await respuesta.json();
  if (!respuesta.ok) throw new Error(datos.error || 'La API no respondió correctamente.');
  return datos;
}

export default function App() {
  const [productos, setProductos] = useState([]);
  const [salud, setSalud] = useState(null);
  const [error, setError] = useState('');
  const [aviso, setAviso] = useState('');
  const [nombre, setNombre] = useState('');
  const [precio, setPrecio] = useState('');
  const [guardando, setGuardando] = useState(false);

  useEffect(() => {
    Promise.all([solicitar('health'), solicitar('productos')])
      .then(([estado, lista]) => { setSalud(estado); setProductos(lista); })
      .catch(() => setError('No se pudo cargar el catálogo. Comprueba que la API esté disponible.'));
  }, []);

  async function agregar(evento) {
    evento.preventDefault();
    setGuardando(true);
    setError('');
    setAviso('');
    try {
      const nuevo = await solicitar('productos', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ nombre, precio: Number(precio) })
      });
      setProductos(lista => [...lista, nuevo]);
      setAviso(nuevo.nombre + ' guardado.');
      setNombre('');
      setPrecio('');
    } catch (fallo) {
      setError(fallo.message);
    } finally {
      setGuardando(false);
    }
  }

  return (
    <main className="contenedor">
      <header>
        <h1>{salud?.tienda || 'SantiTech'}</h1>
        <p className="sub">Tecnología y accesorios para tu espacio de trabajo.</p>
      </header>
      {error && <p className="error" role="alert">{error}</p>}
      {salud && <p className="estado">Almacenamiento <code>{salud.almacenamiento}</code> · API {salud.version}</p>}
      <section>
        <h2>Catálogo</h2>
        {salud && productos.length === 0 && <p>Agrega el primer producto desde el formulario.</p>}
        <ul className="lista">
          {productos.map(p => <li key={p.id}><span>{p.nombre}</span><strong>{moneda.format(p.precio)}</strong></li>)}
        </ul>
      </section>
      <section>
        <h2>Agregar producto</h2>
        <label htmlFor="sugerencia">Usar un producto sugerido</label>
        <select id="sugerencia" value="" disabled={guardando} onChange={evento => {
          const elegido = catalogo.find(p => p.nombre === evento.target.value);
          if (elegido) { setNombre(elegido.nombre); setPrecio(String(elegido.precio)); }
        }}>
          <option value="">Elige un producto</option>
          {catalogo.filter(p => !productos.some(guardado => guardado.nombre === p.nombre))
            .map(p => <option key={p.nombre}>{p.nombre}</option>)}
        </select>
        <form onSubmit={agregar}>
          <label>Nombre<input required maxLength={120} value={nombre} onChange={evento => setNombre(evento.target.value)} /></label>
          <label>Precio en COP<input required min="1" max="2147483647" step="1" type="number" value={precio} onChange={evento => setPrecio(evento.target.value)} /></label>
          <button type="submit" disabled={guardando || !salud || !nombre.trim()}>{guardando ? 'Guardando…' : 'Agregar'}</button>
        </form>
        <p role="status">{aviso}</p>
      </section>
    </main>
  );
}
