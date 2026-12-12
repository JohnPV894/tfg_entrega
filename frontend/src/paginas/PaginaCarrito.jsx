import { useState } from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowLeft,
  ChevronRight,
  CreditCard,
  Info,
  Minus,
  Plus,
  ShoppingBag,
  Trash2,
} from 'lucide-react';
import { formatearPrecio, resumirPrecios } from '../utilidades/formatos';
import { EstadoError, EstadoCargando } from '../componentes/comunes/EstadosDeCarga';
import { unidadesDisponibles, usarCatalogoGuardado, usarProductosGuardados } from '../servicios/ProductosGuardados';
import RegistroPedido, { PasosCompra } from './RegistroPedido';
import './PaginaCarrito.css';

export default function PaginaCarrito({ usuario, alVencerSesion }) {
  const [procesandoCompra, iniciarCompra] = useState(false);
  const [avisoCompra, mostrarAvisoCompra] = useState('');
  const { cart: carrito, cartCount, setCartQuantity: establecerCantidadCarrito, cargandoGuardados, errorGuardados, sincronizarGuardados } = usarProductosGuardados();
  const { products: productos, error, retry } = usarCatalogoGuardado(cartCount > 0);
  const articulos = Object.entries(carrito).map(([id, cantidad]) => {
    const producto = productos?.get(id);
    const existencias = unidadesDisponibles(producto);
    return { id, quantity: cantidad, product: producto, stock: existencias, availableQuantity: Math.min(cantidad, existencias) };
  });
  const { base, subtotal, ahorro } = resumirPrecios(articulos);
  const cambiaronExistencias = articulos.some(articulo => articulo.quantity > articulo.stock);

  return (
    <div className="carrito-pagina">
      <div className="contenedor">
        <nav className="ruta" aria-label="Ruta de navegación">
          <Link to="/">Inicio</Link>
          <ChevronRight size={14} aria-hidden="true" />
          <span aria-current="page">Carrito de compra</span>
        </nav>

        {procesandoCompra ? (
          <RegistroPedido usuario={usuario} articulos={articulos} alVencerSesion={alVencerSesion}
            volver={() => iniciarCompra(false)} actualizarCatalogo={() => {
              mostrarAvisoCompra('Cambiaron los precios o las existencias. Revisa el carrito antes de continuar.');
              retry();
            }} />
        ) : cargandoGuardados ? (
          <EstadoCargando message="Cargando tu carrito…" />
        ) : errorGuardados ? (
          <EstadoError message={errorGuardados} onRetry={() => sincronizarGuardados()} />
        ) : !articulos.length ? (
          <div className="estado-tarjeta carrito-vacio">
            <ShoppingBag size={32} aria-hidden="true" />
            <div>
              <h1>Tu carrito está vacío</h1>
              <Link to="/catalogo" className="boton boton-principal">Explorar catálogo</Link>
            </div>
          </div>
        ) : error ? (
          <EstadoError message={error} onRetry={retry} />
        ) : !productos ? (
          <EstadoCargando message="Consultando precios y existencias del carrito…" />
        ) : (
        <>
        <PasosCompra paso={0} />
        {avisoCompra && <p className="carrito-visual-anuncio" role="status">{avisoCompra}</p>}
        <div className="carrito-distribucion">
          <div className="carrito-articulos-panel">
            <div className="carrito-articulos-panel__encabezado">
              <h1>Tu carrito ({cartCount} {cartCount === 1 ? 'unidad' : 'unidades'})</h1>
              <Link to="/catalogo" className="seccion-enlace">
                <ArrowLeft size={16} />
                <span>Seguir viendo catálogo</span>
              </Link>
            </div>

            <div className="cart-items-list">
              {articulos.map(({ id, product: producto, quantity: cantidad, stock: existencias, availableQuantity }) => (
                <article key={id} className="carrito-articulo-fila">
                  <div className="carrito-articulo-fila__imagen">
                    <img src={producto?.image ?? '/images/products/unavailable.svg'} alt="" loading="lazy" />
                  </div>

                  <div className="carrito-articulo-fila__informacion">
                    {producto && <span className="carrito-articulo-fila__marca">{producto.brand} · {producto.sku}</span>}
                    <h3>{producto ? <Link to={`/producto/${id}`}>{producto.name}</Link> : 'Producto retirado del catálogo'}</h3>
                    <span className={`carrito-articulo-fila__existencias${cantidad > existencias ? ' carrito-articulo-fila__existencias--aviso' : ''}`}>
                      {!existencias ? 'No disponible' : cantidad > existencias ? `Solo quedan ${existencias} ud.` : 'En stock'}
                    </span>
                  </div>

                  <div className="carrito-articulo-fila__cantidad">
                    <button
                      type="button"
                      aria-label={`Reducir cantidad de ${producto?.name ?? 'producto retirado'}`}
                      disabled={cantidad <= 1}
                      onClick={() => establecerCantidadCarrito(id, cantidad - 1)}
                    >
                      <Minus size={14} />
                    </button>
                    <span>{cantidad}</span>
                    <button
                      type="button"
                      aria-label={`Aumentar cantidad de ${producto?.name ?? 'producto retirado'}`}
                      disabled={cantidad >= existencias}
                      onClick={() => establecerCantidadCarrito(id, cantidad + 1)}
                    >
                      <Plus size={14} />
                    </button>
                  </div>

                  <div className="carrito-articulo-fila__precio">
                    <strong>{availableQuantity ? formatearPrecio(Math.round(producto.price * 100) * availableQuantity / 100) : '—'}</strong>
                    {availableQuantity > 0 && producto.oldPrice && (
                      <span>{formatearPrecio(Math.round(producto.oldPrice * 100) * availableQuantity / 100)}</span>
                    )}
                  </div>

                  <button
                    type="button"
                    className="carrito-articulo-fila__quitar"
                    aria-label={`Quitar del carrito: ${producto?.name ?? 'producto retirado'}`}
                    onClick={() => establecerCantidadCarrito(id, 0)}
                  >
                    <Trash2 size={17} />
                  </button>
                </article>
              ))}
            </div>
          </div>

          <aside className="carrito-resumen-tarjeta">
            <h2>Resumen del carrito</h2>

            <div className="resumen-lineas">
              <div className="resumen-linea">
                <span>Subtotal productos</span>
                <span>{formatearPrecio(base / 100)}</span>
              </div>
              {ahorro > 0 && <div className="resumen-linea resumen-linea--descuento">
                <span>Descuentos aplicados</span>
                <span>-{formatearPrecio(ahorro / 100)}</span>
              </div>}
              <div className="resumen-linea">
                <span>Envío</span>
                <span>Por elegir</span>
              </div>
            </div>

            {cambiaronExistencias && <p className="carrito-visual-anuncio"><Info size={17} />Ajusta o quita los productos sin existencias suficientes para continuar.</p>}

            <div className="resumen-total-fila">
              <div>
                <strong>Total de productos</strong>
                <span>IVA incluido</span>
              </div>
              <strong className="resumen-total-importe">{formatearPrecio(subtotal / 100)}</strong>
            </div>

            {usuario === null && !cambiaronExistencias ? (
              <Link className="boton boton-principal resumen-finalizar-boton" to="/acceso" state={{ volverAlCarrito: true }}>
                Iniciar sesión para continuar
              </Link>
            ) : <button
              type="button"
              className="boton boton-principal resumen-finalizar-boton"
              disabled={cambiaronExistencias || usuario === undefined}
              onClick={() => { mostrarAvisoCompra(''); iniciarCompra(true); }}
            >
              Continuar con el pedido
            </button>}


            <div className="resumen-pago-indicadores">
              <span>
                <CreditCard size={14} /> Tarjeta
              </span>

            </div>
          </aside>
        </div>
        </>
        )}
      </div>
    </div>
  );
}

