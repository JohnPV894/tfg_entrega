import { useEffect, useState } from 'react';
import { Link, useLocation } from 'react-router-dom';
import { ChevronRight } from 'lucide-react';
import PreguntasFrecuentes from '../componentes/comunes/PreguntasFrecuentes';

export default function PaginaAyuda() {
  const { hash, key: clave } = useLocation();
  return <ContenidoAyuda key={clave} hash={hash} />;
}

function ContenidoAyuda({ hash }) {
  const [consulta, cambiarConsulta] = useState('');

  useEffect(() => {
    if (!hash) return;
    const cuadro = requestAnimationFrame(() => document.getElementById(hash.slice(1))?.scrollIntoView());
    return () => cancelAnimationFrame(cuadro);
  }, [hash]);

  return <div className="contenedor ayuda-pagina">
    <nav className="ruta" aria-label="Ruta de navegación">
      <Link to="/">Inicio</Link>
      <ChevronRight size={14} aria-hidden="true" />
      <span aria-current="page">Ayuda</span>
    </nav>
    <header className="ayuda-encabezado">
      <h1>Preguntas frecuentes</h1>
      <p>Encuentra respuestas sobre tus pedidos, métodos de pago y cuenta.</p>
    </header>
    <label className="ayuda-busqueda">Buscar en ayuda
      <input type="search" value={consulta} onChange={evento => cambiarConsulta(evento.target.value)}
        placeholder="Por ejemplo, pedido o cuenta" />
    </label>
    <PreguntasFrecuentes consulta={consulta} />
    <Link className="ayuda-contacto boton boton-contorno" to="/contacto">Ver opciones de contacto</Link>
  </div>;
}
