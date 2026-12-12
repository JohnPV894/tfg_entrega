import { Link } from 'react-router-dom';
import './FranjaDeMarcas.css';

export default function FranjaDeMarcas({ products: productos = [] }) {
  const marcas = [...new Set(productos.map(producto => producto.brand).filter(Boolean))]
    .sort((primera, segunda) => primera.localeCompare(segunda, 'es'));
  if (!marcas.length) return null;

  return <section className="seccion-bloque" aria-labelledby="marcas-catalogo">
    <div className="contenedor">
      <div className="marcas-franja">
        <h2 className="seccion-titulo" id="marcas-catalogo">Marcas del catálogo</h2>
        <div className="marcas-franja__lista">
          {marcas.map(marca => <Link className="marca-indicador" key={marca}
            to={`/catalogo?${new URLSearchParams({ brand: marca })}`}>{marca}</Link>)}
        </div>
      </div>
    </div>
  </section>;
}
