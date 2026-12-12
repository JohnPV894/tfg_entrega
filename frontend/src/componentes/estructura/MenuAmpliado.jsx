import { urlCategoria } from '../../utilidades/catalogo';
import { useState } from 'react';
import { Link } from 'react-router-dom';
import {
  ChevronRight,
  Cpu,
  HardDrive,
  Keyboard,
  Laptop,
  Monitor,
  Network,
  Wrench,
} from 'lucide-react';
import './MenuAmpliado.css';

const CATEGORIAS_MENU = [
  {
    id: 'ordenadores',
    name: 'Ordenadores y Portátiles',
    icon: Laptop,
    subcategories: [
      'Portátiles Gaming',
      'Ultrabooks y Trabajo',
      'PC Sobremesa Workstation',
      'Torres Gaming',
      'Mini PCs Compactos',
      'Estaciones All-in-One',
      'Servidores Torre',
    ],
    featuredPromo: 'Hasta -15% en portátiles Intel Core y RTX Series',
  },
  {
    id: 'componentes',
    name: 'Componentes para PC',
    icon: Cpu,
    subcategories: [
      'Tarjetas Gráficas RTX / Radeon',
      'Procesadores AMD Ryzen e Intel Core',
      'Placas Base ATX y Micro-ATX',
      'Memorias RAM DDR5 / DDR4',
      'Fuentes de Alimentación 80+ Gold',
      'Cajas ATX y Refrigeración Líquida',
    ],
    featuredPromo: 'Componentes certificados con 3 años de garantía oficial',
  },
  {
    id: 'almacenamiento',
    name: 'Almacenamiento SSD y HDD',
    icon: HardDrive,
    subcategories: [
      'SSD M.2 NVMe PCIe 4.0 / 5.0',
      'SSD SATA 2.5"',
      'Discos Duros NAS Enterprise',
      'Unidades Externas USB-C',
    ],
    featuredPromo: 'Unidades NVMe hasta 7.450 MB/s en entrega inmediata',
  },
  {
    id: 'monitores',
    name: 'Monitores y Pantallas',
    icon: Monitor,
    subcategories: [
      'Monitores Gaming 165Hz / 240Hz',
      'Monitores 4K Diseño y Edición',
      'Monitores Ultrawide 34"',
      'Brazos Articulados y Soportes VESA',
    ],
    featuredPromo: 'Paneles Nano IPS y OLED calibrados de fábrica',
  },
  {
    id: 'perifericos',
    name: 'Periféricos y Oficina',
    icon: Keyboard,
    subcategories: [
      'Teclados Mecánicos TKL e Inalámbricos',
      'Ratones Esports Ultraligeros',
      'Auriculares y Micrófonos Studio',
      'Webcams 4K y Capturadoras',
      'Impresoras Láser y Multifunción',
    ],
    featuredPromo: 'Packs periféricos inalámbricos para setup pro',
  },
  {
    id: 'redes',
    name: 'Redes y Conectividad',
    icon: Network,
    subcategories: [
      'Routers Wi-Fi 6E y Wi-Fi 7',
      'Switches Gestionables Gigabit / 2.5G',
      'Sistemas Mesh para Oficina',
      'Servidores NAS Synology / QNAP',
    ],
    featuredPromo: 'Equipamiento de red para hogar avanzado y pymes',
  },
];

export default function MenuAmpliado({ onClose: alCerrar }) {
  const [idActivo, cambiarIdActivo] = useState(CATEGORIAS_MENU[0].id);
  const actual =
    CATEGORIAS_MENU.find((cat) => cat.id === idActivo) || CATEGORIAS_MENU[0];

  return (
    <div className="menu-ampliado-fondo" onClick={alCerrar}>
      <div
        className="contenedor menu-ampliado-panel"
        onClick={(e) => e.stopPropagation()}
        role="region"
        aria-label="Menú de categorías"
      >
        <div className="menu-ampliado-barra-lateral">
          {CATEGORIAS_MENU.map((categoria) => {
            const Icono = categoria.icon;
            const estaSeleccionado = categoria.id === actual.id;
            return (
              <button
                key={categoria.id}
                type="button"
                className={`menu-ampliado-categoria-boton ${estaSeleccionado ? 'esta-seleccionado' : ''}`}
                onMouseEnter={() => cambiarIdActivo(categoria.id)}
                onClick={() => cambiarIdActivo(categoria.id)}
              >
                <span className="menu-ampliado-categoria-boton__izquierda">
                  <Icono size={18} />
                  <span>{categoria.name}</span>
                </span>
                <ChevronRight size={16} />
              </button>
            );
          })}

          <Link to="/configurador" className="menu-ampliado-configurador-boton" onClick={alCerrar}>
            <Wrench size={17} aria-hidden="true" />
            <span>Configurador de PC a medida</span>
          </Link>
        </div>

        <div className="menu-ampliado-contenido">
          <div className="menu-ampliado-contenido__encabezado">
            <div>
              <span className="menu-ampliado-contenido__antetitulo">Categoría del catálogo</span>
              <h3>{actual.name}</h3>
            </div>
            <Link to={urlCategoria(actual.name)} className="boton boton-principal" onClick={alCerrar}>
              Ver catálogo completo
            </Link>
          </div>

          <div className="menu-ampliado-subcuadricula">
            {actual.subcategories.map((sub) => (
              <Link
                key={sub}
                to={urlCategoria(actual.name, sub)}
                className="menu-ampliado-subenlace"
                onClick={alCerrar}
              >
                <span>{sub}</span>
                <ChevronRight size={15} />
              </Link>
            ))}
          </div>


        </div>
      </div>
    </div>
  );
}

