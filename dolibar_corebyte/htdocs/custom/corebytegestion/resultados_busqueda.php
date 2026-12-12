<?php

if ($consultaInicio === '') {
	return;
}

$hayCoincidencias = false;
$huboError = false;
$limiteBusqueda = 5;
$escaparBusqueda = static function ($valor) { return dol_escape_htmltag((string) $valor); };
$normalizarBusqueda = static function ($valor) { return dol_strtolower(dol_string_unaccent($valor)); };

?>
<div class="corebyte-resultados-busqueda">
<?php foreach ($areasBusqueda as $seccion => $entradaBusqueda) {
	$definicion = $tablas[$seccion] ?? null;
	if (!$definicion) {
		continue;
	}
	$coincidencias = array();
	$total = 0;
	$urlSeccion = $enlaceAreaBusqueda($seccion);
	if ($seccion === 'configuracion') {
		require_once __DIR__.'/lib/datos_publicos.lib.php';
		$valores = leerDatosPublicosCorebyte();
		$terminos = preg_split('/\s+/u', $normalizarBusqueda($consultaInicio), -1, PREG_SPLIT_NO_EMPTY);
		foreach (camposDatosPublicosCorebyte() as $campos) {
			foreach ($campos as $campo => list($etiqueta)) {
				$tituloCampo = $langs->trans($etiqueta);
				$texto = $normalizarBusqueda($tituloCampo.' '.$valores[$campo]);
				foreach ($terminos as $termino) {
					if (strpos($texto, $termino) === false) {
						continue 2;
					}
				}
				$coincidencias[] = array($tituloCampo, $valores[$campo], $urlSeccion);
			}
		}
		$total = count($coincidencias);
	} else {
		$filtro = $definicion['filtro'].filtroBusquedaCoreByte($db, $definicion, $consultaInicio);
		$filtro .= filtroVisibilidadBusquedaCoreByte($user, $seccion);
		$resultadoBusqueda = $db->query('SELECT '.$definicion['campos'].', COUNT(*) OVER () AS total_busqueda FROM '
			.$definicion['origen'].' WHERE '.$filtro.' ORDER BY '.ordenBusquedaCoreByte($db, $definicion, $consultaInicio).$db->plimit($limiteBusqueda));
		if (!$resultadoBusqueda) {
			$huboError = true;
			continue;
		}
		while ($registroBusqueda = $db->fetch_object($resultadoBusqueda)) {
			$total = (int) $registroBusqueda->total_busqueda;
			$claves = array_keys($definicion['columnas']);
			$principal = (string) ($registroBusqueda->{$claves[0]} ?? '');
			$detalle = (string) ($registroBusqueda->{$claves[1]} ?? '');
			if ($seccion === 'productos' || $seccion === 'clientes' || $seccion === 'incidencias') {
				list($principal, $detalle) = array($detalle, $principal);
			}
			$urlRegistro = $user->admin
				? $enlaceAreaBusqueda($seccion, 'ver').'&amp;registro='.(int) $registroBusqueda->id
				: $escaparBusqueda(DOL_URL_ROOT.$definicion['ficha'].(int) $registroBusqueda->id);
			$coincidencias[] = array($principal ?: $detalle, $principal ? $detalle : '', $urlRegistro);
		}
		$db->free($resultadoBusqueda);
		if ($user->admin) {
			$urlSeccion .= '&amp;q='.rawurlencode($consultaInicio);
		}
	}
	if (!$coincidencias) {
		continue;
	}
	$hayCoincidencias = true;
	?>
	<section class="corebyte-panel-reciente">
		<h2><?php print $icono($entradaBusqueda['icon']).$langs->trans($entradaBusqueda['title']); ?>
			<span class="corebyte-total-busqueda"><?php print $total; ?></span>
		</h2>
		<ul>
			<?php foreach ($coincidencias as list($principal, $detalle, $urlRegistro)) { ?>
				<li><a href="<?php print $urlRegistro; ?>">
					<strong><?php print $escaparBusqueda($principal); ?></strong>
					<?php if ($detalle !== '') { ?><span><?php print $escaparBusqueda($detalle); ?></span><?php } ?>
				</a></li>
			<?php } ?>
		</ul>
		<?php if ($total > count($coincidencias)) { ?>
			<a href="<?php print $urlSeccion; ?>"><?php print $langs->trans($user->admin ? 'CorebyteViewAllMatches' : $entradaBusqueda['title'].'List'); ?></a>
		<?php } ?>
	</section>
<?php } ?>
<?php if ($huboError) { ?>
	<p><?php print $langs->trans('CorebyteSearchIncomplete'); ?></p>
<?php } elseif (!$hayCoincidencias) { ?>
	<p><?php print $langs->trans('CorebyteNoMatchingAreas'); ?></p>
<?php } ?>
</div>
