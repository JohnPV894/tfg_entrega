document.addEventListener('DOMContentLoaded', () => {
	const selectorFilas = document.getElementById('corebyte-filas');
	selectorFilas?.addEventListener('change', () => selectorFilas.form.requestSubmit());
	const formato = document.getElementById('corebyte-formato');
	if (formato) {
		const panel = formato.closest('.corebyte-tabla-panel');
		panel.addEventListener('error', evento => {
			if (evento.target.matches('.corebyte-foto-producto img')) evento.target.hidden = true;
		}, true);
		const vistaEstrecha = window.matchMedia('(max-width: 720px)');
		const clavePreferencia = 'corebyte-formato-listados';
		const controlFormato = formato.closest('.corebyte-formato-control');
		const selectorFormato = formato.closest('.corebyte-selector-formato');
		const barraConfiguracion = formato.closest('.corebyte-barra-formato-configuracion');
		try {
			if (localStorage.getItem(clavePreferencia) === 'tarjetas') formato.value = 'tarjetas';
		} catch {
			// La preferencia puede aplicarse durante esta visita aunque no se pueda guardar.
		}
		const aplicarFormato = () => {
			panel.classList.toggle('corebyte-vista-tarjetas', vistaEstrecha.matches || formato.value === 'tarjetas');
			controlFormato.dataset.formato = formato.value;
			selectorFormato.hidden = vistaEstrecha.matches;
			if (barraConfiguracion) barraConfiguracion.hidden = vistaEstrecha.matches;
		};
		formato.addEventListener('change', () => {
			aplicarFormato();
			try {
				localStorage.setItem(clavePreferencia, formato.value);
			} catch {
				// El formato seleccionado sigue activo en el listado.
			}
		});
		vistaEstrecha.addEventListener('change', aplicarFormato);
		aplicarFormato();
	}

	const buscador = document.querySelector('.corebyte-buscador-inicio');
	if (buscador) {
		const campo = buscador.elements.q;
		const resultados = document.getElementById('corebyte-resultados-inicio');
		const resumen = document.querySelector('.corebyte-resumen-inicio');
		let espera;
		let solicitud;
		campo.addEventListener('input', () => {
			clearTimeout(espera);
			solicitud?.abort();
			const consulta = campo.value.trim();
			resumen.hidden = Boolean(consulta);
			resultados.replaceChildren();
			resultados.setAttribute('aria-busy', String(Boolean(consulta)));
			if (!consulta) return;
			const controlador = new AbortController();
			solicitud = controlador;
			espera = setTimeout(async () => {
				const url = new URL(buscador.action);
				url.search = new URLSearchParams({ mainmenu: 'corebytegestion', q: consulta, resultados: '1' });
				try {
					const respuesta = await fetch(url, { signal: controlador.signal });
					if (!respuesta.ok) throw new Error();
					const html = new DOMParser().parseFromString(await respuesta.text(), 'text/html');
					const contenido = html.querySelector('.corebyte-resultados-busqueda');
					if (!contenido) throw new Error();
					if (!controlador.signal.aborted) resultados.replaceChildren(contenido);
				} catch {
					if (!controlador.signal.aborted) resultados.textContent = resultados.dataset.error;
				} finally {
					if (!controlador.signal.aborted) resultados.setAttribute('aria-busy', 'false');
				}
			}, 275);
		});
	}

	const dialogo = document.getElementById('corebyte-confirmacion');
	const botonConfirmar = dialogo?.querySelector('.corebyte-confirmar');
	const textoContinuar = botonConfirmar?.textContent;
	let operacionPendiente;

	function abrirConfirmacion(operacion, titulo, mensaje, foco, ejecutar) {
		operacionPendiente = { foco, ejecutar };
		dialogo.returnValue = '';
		dialogo.dataset.operacion = operacion;
		dialogo.querySelector('h2').textContent = titulo;
		dialogo.querySelector('p').textContent = mensaje;
		botonConfirmar.textContent = operacion === 'editar' ? botonConfirmar.dataset.guardar : textoContinuar;
		dialogo.showModal();
	}

	if (dialogo?.showModal) {
		document.querySelector('.corebyte-espacio-de-trabajo').addEventListener('click', evento => {
			const accion = evento.target.closest('a[data-confirmar]');
			if (!accion || evento.ctrlKey || evento.metaKey || evento.shiftKey || evento.altKey) return;
			evento.preventDefault();
			abrirConfirmacion('eliminar', accion.getAttribute('aria-label'), accion.dataset.confirmar, accion,
				() => window.location.assign(accion.href));
		});
		dialogo.addEventListener('close', () => {
			const pendiente = operacionPendiente;
			operacionPendiente = null;
			if (dialogo.returnValue === 'continuar') pendiente?.ejecutar();
			else pendiente?.foco?.focus();
		});
	}

	const marco = document.getElementById('corebyte-espacio-de-trabajo-marco');
	if (!marco) return;
	const formulariosConfirmados = new WeakSet();
	const accionGuardar = marco.dataset.accionGuardar;

	function confirmarGuardado(evento) {
		const formulario = evento.target;
		const boton = evento.submitter;
		if (formulariosConfirmados.has(formulario) || formulario.method !== 'post' || boton?.name === 'cancel') return;

		const accion = boton?.name === 'accion' ? boton.value : formulario.querySelector('input[type="hidden"][name="action"]')?.value;
		if (accion !== accionGuardar) return;
		evento.preventDefault();
		evento.stopImmediatePropagation();
		abrirConfirmacion('editar', botonConfirmar.dataset.tituloGuardar, botonConfirmar.dataset.textoGuardar,
			boton ?? formulario.ownerDocument.activeElement, () => {
				if (!formulario.isConnected || formulario.ownerDocument !== marco.contentDocument) return;
				formulariosConfirmados.add(formulario);
				try {
					formulario.requestSubmit(boton ?? undefined);
				} finally {
					formulariosConfirmados.delete(formulario);
				}
			});
	}

	function aplicarEstilosDelMarco() {
		const pagina = marco.contentDocument;
		if (!pagina?.head || pagina.getElementById('corebyte-espacio-de-trabajo-estilo')) return;
		const hojaEstilos = pagina.createElement('link');
		hojaEstilos.id = 'corebyte-espacio-de-trabajo-estilo';
		hojaEstilos.rel = 'stylesheet';
		hojaEstilos.href = marco.dataset.stylesheet;
		pagina.head.append(hojaEstilos);
		if (accionGuardar && dialogo?.showModal) pagina.addEventListener('submit', confirmarGuardado, true);
		if (marco.hasAttribute('data-confirmacion-producto') && pagina.URL === marco.src) {
			const confirmacion = pagina.getElementById('action-delete');
			if (confirmacion?.getAttribute('href')?.startsWith('#')) confirmacion.click();
		}
	}

	marco.addEventListener('load', aplicarEstilosDelMarco);
	aplicarEstilosDelMarco();
});
