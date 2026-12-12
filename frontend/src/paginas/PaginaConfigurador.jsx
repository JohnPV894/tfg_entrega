import { useMemo, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { ArrowDown, ArrowRight, Check, ChevronRight, CircuitBoard, Cpu, HardDrive, Info, MemoryStick, PcCase, Plus, ShoppingCart, Trash2, Zap } from 'lucide-react';
import { EstadoError, EstadoCargando } from '../componentes/comunes/EstadosDeCarga';
import { unidadesDisponibles, usarCatalogoGuardado, usarProductosGuardados } from '../servicios/ProductosGuardados';
import { agruparPiezas, conflictoPC, datosPendientesPC, detalleComponente, piezasPC, piezasPropias } from '../utilidades/configuradorPC';
import { formatearPrecio } from '../utilidades/formatos';
import './PaginaConfigurador.css';

const iconos = {
  procesador: Cpu, placa: CircuitBoard, memoria: MemoryStick, grafica: CircuitBoard,
  disco: HardDrive, fuente: Zap, caja: PcCase,
};

function precioOferta(producto) {
  return producto.oldPrice > producto.price ? 'configuracion-precio--oferta' : undefined;
}

function Miniatura({ producto }) {
  return <img className="configuracion-miniatura" src={producto.image} alt="" loading="lazy"
    onError={event => {
      const imagen = event.currentTarget;
      if (!imagen.src.endsWith('/images/products/unavailable.svg')) imagen.src = '/images/products/unavailable.svg';
    }} />;
}

export default function PaginaConfigurador() {
  const { products: productos, error, retry } = usarCatalogoGuardado(true);
  const grupos = useMemo(() => agruparPiezas(productos?.values() ?? []), [productos]);
  const { cart: carrito, agregarConfiguracion } = usarProductosGuardados();
  const [indice, cambiarPaso] = useState(0);
  const [seleccion, actualizarSeleccion] = useState({});
  const [estado, actualizarEstado] = useState(null);
  const encabezado = useRef(null);

  const paso = piezasPC[indice];
  const elegida = seleccion[paso.clave];
  const seleccionadas = Object.values(seleccion).filter(Boolean);
  const comprables = seleccionadas.map(pieza => pieza.producto).filter(Boolean);
  const total = comprables.reduce((suma, p) => suma + Math.round(p.price * 100), 0) / 100;
  const sinStock = comprables.find(p => (carrito[p.id] ?? 0) >= unidadesDisponibles(p));
  const conflicto = conflictoPC(seleccion);
  const pendientes = datosPendientesPC(seleccion);
  const socket = seleccion.procesador?.datos.socket;
  const sinPlacaCompatible = socket && !grupos.placa.some(pieza =>
    pieza.datos.socket === socket && unidadesDisponibles(pieza.producto) > 0);
  const Icono = iconos[paso.clave];
  const opciones = grupos[paso.clave].map(pieza => {
    const conflicto = conflictoPC({ ...seleccion, [paso.clave]: pieza });
    const existencias = unidadesDisponibles(pieza.producto);
    const motivo = conflicto || (!existencias ? 'Agotado' :
      (carrito[pieza.producto.id] ?? 0) >= existencias ? 'Todas las unidades disponibles están en tu carrito' : '');
    return { pieza, motivo };
  });

  function elegir(clave, pieza) {
    actualizarSeleccion(actual => ({ ...actual, [clave]: pieza }));
    actualizarEstado(null);
  }

  function editarPaso(nuevoIndice) {
    cambiarPaso(nuevoIndice);
    encabezado.current?.focus();
  }

  async function enviarAlCarrito() {
    if (conflicto || estado?.enviando) return;
    actualizarEstado({ enviando: true });
    const error = await agregarConfiguracion(comprables);
    actualizarEstado(actual => actual?.enviando
      ? error ? { error } : { cantidad: comprables.length }
      : actual);
  }

  return (
    <div className="configuracion-pc contenedor">
      <nav className="ruta" aria-label="Ruta de navegación">
        <Link to="/">Inicio</Link>
        <ChevronRight size={14} aria-hidden="true" />
        <span aria-current="page">Configurador de PC</span>
      </nav>

      <header className="configuracion-introduccion">
        <div>
          <h1>Configura tu PC</h1>
          <p>Elige tus componentes, revisa la compatibilidad básica y agrega las piezas que necesitas al carrito.</p>
        </div>
        <a href="#configuracion-resumen" className="configuracion-ver-resumen">Ver resumen <ArrowDown size={16} aria-hidden="true" /></a>
      </header>

      {error ? <EstadoError message={error} onRetry={retry} /> : !productos ? <EstadoCargando /> : (
        <div className="configuracion-distribucion">
          <div className="configuracion-editor">
            <nav className="configuracion-pasos" aria-label="Componentes del PC">
              <ol>
                {piezasPC.map(({ clave, nombre }, i) => {
                  const IconoPaso = seleccion[clave] ? Check : iconos[clave];
                  return (
                    <li key={clave}>
                      <button type="button" aria-current={i === indice ? 'step' : undefined} onClick={() => cambiarPaso(i)}>
                        <IconoPaso size={18} aria-hidden="true" />
                        {nombre}
                        {seleccion[clave] && <span className="lector-solo">, seleccionado</span>}
                      </button>
                    </li>
                  );
                })}
              </ol>
            </nav>

            <section className="configuracion-panel" aria-labelledby="config-pieza-titulo">
              <div className="configuracion-panel__titulo">
                <span className="configuracion-panel__icono"><Icono size={22} aria-hidden="true" /></span>
                <div>
                  <h2 id="config-pieza-titulo" ref={encabezado} tabIndex={-1}>{paso.nombre}</h2>
                  <p>{opciones.length} {opciones.length === 1 ? 'opción en el catálogo' : 'opciones en el catálogo'}</p>
                </div>
              </div>

              {!opciones.some(({ motivo }) => !motivo) && (
                <p className="configuracion-aviso">
                  {opciones.length ? 'No puedes agregar estas opciones con la selección actual.' : 'Todavía no hay opciones en el catálogo para esta pieza.'}
                  {paso.propia && ' Si ya tienes esta pieza, puedes indicarlo abajo.'}
                </p>
              )}

              {!!opciones.length && (
                <ul className="configuracion-opciones">
                  {opciones.map(({ pieza, motivo }) => {
                    const { producto, nombre } = pieza;
                    const marcada = elegida?.producto?.id === producto.id;
                    return (
                      <li key={producto.id}>
                        <button type="button" className="configuracion-opcion" aria-pressed={marcada} disabled={Boolean(motivo)}
                          onClick={() => elegir(paso.clave, marcada ? undefined : pieza)}>
                          <Miniatura producto={producto} />
                          <span className="configuracion-opcion__nombre">
                            <strong>{nombre}</strong>
                            <small>{motivo || detalleComponente(pieza) || producto.brand}</small>
                          </span>
                          <strong className={precioOferta(producto)}>{formatearPrecio(producto.price)}</strong>
                          <span className="configuracion-opcion__accion" aria-hidden="true">{marcada ? <Check size={17} /> : <Plus size={17} />}</span>
                        </button>
                      </li>
                    );
                  })}
                </ul>
              )}

              {paso.propia && (
                <div className="configuracion-propia">
                  <label htmlFor="config-pieza-propia">Ya tengo {paso.clave === 'placa' ? 'esta pieza' : 'este componente'}</label>
                  <select id="config-pieza-propia" value={elegida?.propia ?? ''}
                    onChange={event => {
                      const valor = event.target.value;
                      const pieza = piezasPropias[paso.clave][valor];
                      if (pieza) elegir(paso.clave, { ...pieza, propia: valor });
                      else if (elegida?.propia !== undefined) elegir(paso.clave, undefined);
                    }}>
                    <option value="">Elegir características</option>
                    {piezasPropias[paso.clave].map((pieza, i) => {
                      const motivo = conflictoPC({ ...seleccion, [paso.clave]: pieza });
                      return <option key={pieza.nombre} value={i} disabled={Boolean(motivo)}>
                        {pieza.nombre}{motivo ? ' (incompatible)' : ''}
                      </option>;
                    })}
                  </select>
                </div>
              )}

              <div className="configuracion-panel__pie">
                <span aria-live="polite">{elegida ? 'Pieza seleccionada' : 'Puedes continuar sin elegir esta pieza.'}</span>
                {indice < piezasPC.length - 1
                  ? <button type="button" className="boton boton-contorno" onClick={() => editarPaso(indice + 1)}>
                    Siguiente pieza <ArrowRight size={16} aria-hidden="true" />
                  </button>
                  : <a className="boton boton-contorno" href="#configuracion-resumen">Revisar resumen <ArrowDown size={16} aria-hidden="true" /></a>}
              </div>
            </section>
          </div>

          <aside className="configuracion-resumen" id="configuracion-resumen" aria-labelledby="config-resumen-titulo">
            <div className="configuracion-resumen__encabezado">
              <h2 id="config-resumen-titulo">Tu configuración</h2>
              <p>{seleccionadas.length} de {piezasPC.length} tipos de componentes seleccionados</p>
              <progress max={piezasPC.length} value={seleccionadas.length} aria-label="Componentes seleccionados" />
            </div>

            <ul className="configuracion-seleccion">
              {piezasPC.map(({ clave, nombre }, i) => {
                const pieza = seleccion[clave];
                return (
                  <li key={clave}>
                    <button className="configuracion-seleccion__editar" type="button" onClick={() => editarPaso(i)}>
                      <span>{nombre}</span>
                      <small>{pieza?.nombre ?? 'Elegir componente'}</small>
                    </button>
                    {pieza && <button className="configuracion-seleccion__quitar" type="button" aria-label={`Quitar ${nombre.toLowerCase()}`}
                      onClick={() => elegir(clave, undefined)}><Trash2 size={16} /></button>}
                  </li>
                );
              })}
            </ul>

            <div className="configuracion-total">
              <span>Total de las piezas de la tienda</span>
              <strong>{formatearPrecio(total)}</strong>
            </div>
            {sinStock && !estado?.cantidad && <p className="configuracion-error" role="status">No quedan unidades adicionales de {sinStock.name}.</p>}
            {conflicto && <p className="configuracion-error" role="alert">{conflicto}</p>}
            {sinPlacaCompatible && <p className="configuracion-aviso" role="status">
              No hay placas {socket} en stock. En el paso «Placa base» puedes indicar una propia.
            </p>}
            {!!pendientes.length && <p className="configuracion-aviso" role="status">
              Datos pendientes de verificar: {pendientes.join('; ')}.
            </p>}
            {estado?.error && <p className="configuracion-error" role="alert">{estado.error}</p>}
            {estado?.cantidad ? (
              <>
                <p className="configuracion-confirmacion" role="status"><Check size={17} /> Selección agregada al carrito</p>
                <Link to="/carrito" className="boton boton-principal configuracion-carrito">Ver carrito <ArrowRight size={17} aria-hidden="true" /></Link>
              </>
            ) : (
              <button type="button" className="boton boton-principal configuracion-carrito"
                disabled={!comprables.length || Boolean(sinStock || conflicto || estado?.enviando)}
                onClick={enviarAlCarrito}>
                <ShoppingCart size={18} aria-hidden="true" /> Añadir selección al carrito
              </button>
            )}
            <p className="configuracion-compatibilidad">
              <Info size={17} aria-hidden="true" />
              <span>Comprobamos socket, tipo de RAM, formato y potencia cuando hay datos. Antes de montar, revisa refrigeración, BIOS, conectores y espacio con las fichas del fabricante.</span>
            </p>
          </aside>
        </div>
      )}
    </div>
  );
}
