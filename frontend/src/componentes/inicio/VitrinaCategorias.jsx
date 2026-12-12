import { Link } from 'react-router-dom';
import { ArrowRight } from 'lucide-react';
import './VitrinaCategorias.css';

const categorias = [
  ['Laptops para gaming', 'laptop-pro.jpg', 'portátil gaming'],
  ['Tarjetas gráficas', 'gpu-rtx4070.jpg', 'tarjeta gráfica'],
  ['Procesadores', 'category-processor.jpg', 'procesador'],
  ['Computadoras de escritorio', 'pc-workstation.jpg', 'workstation'],
  ['Tarjetas madre', 'mobo-z790.jpg', 'placa base'],
  ['Memoria RAM', 'ram-ddr5.jpg', 'memoria RAM'],
  ['SSD NVMe', 'category-ssd.png', 'SSD NVMe'],
  ['Monitores', 'monitor-27.jpg', 'monitor'],
];

export default function VitrinaCategorias() {
  return (
    <section className="seccion-bloque categoria-vitrina" aria-labelledby="categorias-inicio">
      <div className="contenedor">
        <div className="seccion-encabezado">
          <h2 className="seccion-titulo" id="categorias-inicio">Compra por categoría</h2>
          <Link to="/catalogo" className="seccion-enlace">Ver todo <ArrowRight size={15} aria-hidden="true" /></Link>
        </div>
        <div className="categoria-vitrina-cuadricula">
          {categorias.map(([nombre, imagen, consulta]) => (
            <Link key={nombre} to={'/catalogo?' + new URLSearchParams({ q: consulta })} className="categoria-mosaico">
              <img src={`/images/products/${imagen}`} alt="" width="72" height="72" loading="lazy" />
              <strong>{nombre}</strong>
              <ArrowRight className="categoria-mosaico__flecha" size={17} aria-hidden="true" />
            </Link>
          ))}
        </div>
      </div>
    </section>
  );
}
