import { createContext, useCallback, useContext, useEffect, useLayoutEffect, useMemo, useRef, useState } from 'react';
import { solicitarJsonConAutenticacion } from './servicioAutenticacion';
import { consultarProductos } from './servicioProductos';

const claveAlmacenamiento = 'bituno:saved-products';
const claveAnterior = 'corebyte:saved-products';
const ContextoProductosGuardados = createContext(null);
const vacio = { favorites: [], cart: {} };
const idValido = id => typeof id === 'string' && /^[1-9]\d{0,14}$/.test(id);
export const unidadesDisponibles = producto => Math.max(0, Math.floor(Number(producto?.stock) || 0));

function leerGuardados(raw) {
  try {
    const datosRecibidos = JSON.parse(raw);
    if (!datosRecibidos) return vacio;
    return {
      favorites: [...new Set((Array.isArray(datosRecibidos.favorites) ? datosRecibidos.favorites : []).filter(idValido))],
      cart: Object.fromEntries(Object.entries(datosRecibidos.cart ?? {}).filter(
        ([id, cantidad]) => idValido(id) && Number.isSafeInteger(cantidad) && cantidad > 0,
      )),
    };
  } catch {
    return vacio;
  }
}

function leerInvitado() {
  try {
    return leerGuardados(localStorage.getItem(claveAlmacenamiento) ?? localStorage.getItem(claveAnterior));
  } catch {
    return vacio;
  }
}

function encolar(ambito, tarea) {
  const pendiente = ambito.cola.then(tarea);
  ambito.cola = pendiente.catch(() => {});
  return pendiente;
}

export function ProveedorProductosGuardados({ children, onNotice: alMostrarAviso, usuario, alVencerSesion }) {
  const [invitado, actualizarInvitado] = useState(leerInvitado);
  const ultimoInvitado = useRef(invitado);
  const usuarioId = usuario ? String(usuario.id) : '';
  const ambito = useMemo(() => ({ usuarioId, cola: Promise.resolve(), datos: null }), [usuarioId]);
  const activo = useRef(ambito);
  const [cuenta, actualizarCuenta] = useState(null);
  const estadoCuenta = cuenta?.ambito === ambito ? cuenta : null;
  const guardado = usuarioId ? estadoCuenta?.datos ?? vacio : usuario === null ? invitado : vacio;
  const cargandoGuardados = usuario === undefined || Boolean(usuarioId && !estadoCuenta);
  const errorGuardados = estadoCuenta?.error ?? '';

  useLayoutEffect(() => {
    activo.current = ambito;
    return () => { activo.current = null; };
  }, [ambito]);

  useEffect(() => {
    function sincronizar(event) {
      if (event.storageArea !== localStorage || (event.key !== claveAlmacenamiento && event.key !== null)) return;
      ultimoInvitado.current = leerInvitado();
      actualizarInvitado(ultimoInvitado.current);
    }
    window.addEventListener('storage', sincronizar);
    return () => window.removeEventListener('storage', sincronizar);
  }, []);

  const guardarInvitado = useCallback((siguiente) => {
    ultimoInvitado.current = siguiente;
    actualizarInvitado(siguiente);
    try {
      localStorage.setItem(claveAlmacenamiento, JSON.stringify(siguiente));
      localStorage.removeItem(claveAnterior);
    } catch {
      alMostrarAviso('Guardado en esta pestaña', 'El navegador no pudo guardar los cambios para la próxima visita.');
      return false;
    }
    return true;
  }, [alMostrarAviso]);

  const sincronizarGuardados = useCallback((senal) => {
    if (!usuarioId) return Promise.resolve();
    return encolar(ambito, async () => {
      if (activo.current !== ambito || senal?.aborted) return;
      try {
        const visita = ultimoInvitado.current;
        const fusionar = !ambito.datos && (visita.favorites.length || Object.keys(visita.cart).length);
        const datos = fusionar
          ? await solicitarJsonConAutenticacion('productos-guardados', { ...visita, accion: 'fusionar', usuarioId }, senal)
          : await solicitarJsonConAutenticacion(`productos-guardados?usuarioId=${encodeURIComponent(usuarioId)}`, undefined, senal);
        if (activo.current !== ambito || senal?.aborted) return;
        ambito.datos = datos;
        actualizarCuenta({ ambito, datos });
        if (fusionar && ultimoInvitado.current === visita &&
            JSON.stringify(leerInvitado()) === JSON.stringify(visita)) guardarInvitado(vacio);
      } catch (error) {
        if (activo.current !== ambito || senal?.aborted) return;
        if (error.status === 401) {
          alVencerSesion();
        } else if (!ambito.datos) {
          actualizarCuenta({ ambito, error: 'No pudimos cargar el carrito y los favoritos de tu cuenta.' });
        }
      }
    });
  }, [ambito, usuarioId, guardarInvitado, alVencerSesion]);

  useEffect(() => {
    if (!usuarioId) return;
    const controlador = new AbortController();
    const actualizar = () => {
      if (document.visibilityState === 'visible') void sincronizarGuardados(controlador.signal);
    };
    void sincronizarGuardados(controlador.signal);
    const intervalo = window.setInterval(actualizar, 15000);
    window.addEventListener('focus', actualizar);
    document.addEventListener('visibilitychange', actualizar);
    return () => {
      controlador.abort();
      window.clearInterval(intervalo);
      window.removeEventListener('focus', actualizar);
      document.removeEventListener('visibilitychange', actualizar);
    };
  }, [sincronizarGuardados, usuarioId]);

  async function cambiarCuenta(operacion) {
    try {
      return await encolar(ambito, async () => {
        if (activo.current !== ambito) return 'La sesión cambió.';
        if (!ambito.datos) return 'Espera a que se carguen el carrito y los favoritos de tu cuenta.';
        const datos = await solicitarJsonConAutenticacion('productos-guardados', { ...operacion, usuarioId });
        if (activo.current !== ambito) return 'La sesión cambió.';
        ambito.datos = datos;
        actualizarCuenta({ ambito, datos });
        return '';
      });
    } catch (error) {
      if (activo.current === ambito) {
        if (error.status === 401) alVencerSesion();
        else void sincronizarGuardados();
      }
      return error.status >= 400 && error.status < 500 ? error.message : 'No pudimos confirmar el cambio. Revisa tus productos guardados.';
    }
  }

  function avisarError(error) {
    if (activo.current === ambito) alMostrarAviso('Error al guardar', error);
  }

  async function alternarFavorito(producto) {
    const datos = usuarioId ? ambito.datos : ultimoInvitado.current;
    const favoritos = datos?.favorites ?? [];
    const estabaGuardado = favoritos.includes(producto.id);
    const siguiente = estabaGuardado ? favoritos.filter(id => id !== producto.id) : [...favoritos, producto.id];
    if (usuario !== null) {
      const error = usuarioId
        ? await cambiarCuenta({ accion: 'favorito', id: producto.id, guardar: !estabaGuardado })
        : 'Espera a que se compruebe tu sesión.';
      if (error) return avisarError(error);
    } else if (!guardarInvitado({ ...datos, favorites: siguiente })) return;
    alMostrarAviso(estabaGuardado ? 'Quitado de favoritos' : 'Guardado en favoritos', producto.name);
  }

  async function establecerCantidadCarrito(id, cantidad) {
    if (usuarioId) {
      const error = await cambiarCuenta({ accion: 'cantidad', id, cantidad: cantidad,
        anterior: ambito.datos?.cart[id] ?? 0 });
      if (error) avisarError(error);
      return;
    }
    const carrito = { ...ultimoInvitado.current.cart };
    if (cantidad > 0) carrito[id] = cantidad;
    else delete carrito[id];
    return guardarInvitado({ ...ultimoInvitado.current, cart: carrito });
  }

  async function agregarAlCarrito(producto, unidades = 1) {
    if (usuario === undefined) return avisarError('Espera a que se compruebe tu sesión.');
    const datos = usuarioId ? ambito.datos : ultimoInvitado.current;
    const cantidadActual = datos?.cart[producto.id] ?? 0;
    const maximo = unidadesDisponibles(producto);
    if (cantidadActual >= maximo) {
      alMostrarAviso('Stock disponible', maximo ? 'Ya tienes todas las unidades disponibles en el carrito.' : 'Este producto está agotado.');
      return;
    }
    const agregado = Math.min(unidades, maximo - cantidadActual);
    if (usuarioId) {
      const error = await cambiarCuenta({ accion: 'agregar', cart: { [producto.id]: agregado } });
      if (error) return avisarError(error);
    } else if (!await establecerCantidadCarrito(producto.id, cantidadActual + agregado)) return;
    alMostrarAviso('Añadido al carrito', `${agregado} ud. de ${producto.name}`);
  }

  async function agregarConfiguracion(productos) {
    if (usuario === undefined) return 'Espera a que se compruebe tu sesión.';
    if (usuarioId) return cambiarCuenta({ accion: 'agregar', cart: Object.fromEntries(productos.map(p => [p.id, 1])) });
    const carrito = { ...ultimoInvitado.current.cart };
    for (const producto of productos) {
      const cantidad = (carrito[producto.id] ?? 0) + 1;
      if (cantidad > unidadesDisponibles(producto)) return `Revisa el stock de ${producto.name}.`;
      carrito[producto.id] = cantidad;
    }
    guardarInvitado({ ...ultimoInvitado.current, cart: carrito });
    return '';
  }

  async function finalizarCarrito(carritoRevisado) {
    return !await cambiarCuenta({ accion: 'finalizar', cart: carritoRevisado });
  }

  return (
    <ContextoProductosGuardados.Provider value={{
      ...guardado, toggleFavorite: alternarFavorito, addToCart: agregarAlCarrito, setCartQuantity: establecerCantidadCarrito, finalizarCarrito, agregarConfiguracion,
      cargandoGuardados, errorGuardados, sincronizarGuardados,
      cartCount: Object.values(guardado.cart).reduce((total, cantidad) => total + cantidad, 0),
    }}>
      {children}
    </ContextoProductosGuardados.Provider>
  );
}

export function usarProductosGuardados() {
  return useContext(ContextoProductosGuardados);
}

export function usarCatalogoGuardado(needsProducts) {
  const [productos, actualizarProductos] = useState(null);
  const [error, marcarError] = useState('');
  const [intento, cambiarIntento] = useState(0);

  useEffect(() => {
    if (!needsProducts) return;
    const controlador = new AbortController();
    marcarError('');
    consultarProductos(controlador.signal).then(resultado => {
      if (!controlador.signal.aborted) actualizarProductos(new Map(resultado.map(producto => [producto.id, producto])));
    }).catch(error => {
      if (!controlador.signal.aborted) marcarError(error.message);
    });
    return () => controlador.abort();
  }, [needsProducts, intento]);

  return { products: productos, error, retry: () => cambiarIntento(valor => valor + 1) };
}
