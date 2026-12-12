<?php

require __DIR__.'/../../main.inc.php';

if (empty($user->id) || !empty($user->socid) || !isModEnabled('corebytegestion')) {
	accessforbidden();
}

$langs->load('corebytegestion@corebytegestion');

// Keep permissions aligned with the Dolibarr list and card pages.
$areas = array(
	'productos' => array(
		'module' => 'product', 'title' => 'CorebyteProducts', 'icon' => 'product',
		'read' => array('produit', 'lire'), 'write' => array('produit', 'creer'),
		'list' => '/product/list.php?type=0&mainmenu=products',
		'create' => '/product/card.php?action=create&type=0&mainmenu=products',
	),
	'facturacion' => array(
		'module' => 'invoice', 'title' => 'CorebyteBilling', 'icon' => 'bill',
		'read' => array('facture', 'lire'), 'write' => array('facture', 'creer'),
		'list' => '/compta/facture/list.php?mainmenu=billing',
		'create' => '/compta/facture/card.php?action=create&mainmenu=billing',
		'quick' => array('CorebyteUnpaidInvoices', '/compta/facture/list.php?search_status=1&mainmenu=billing'),
	),
	'usuarios' => array(
		'module' => 'corebytegestion', 'title' => 'CorebyteUsers', 'icon' => 'user',
		'adminOnly' => true,
		'list' => dol_buildpath('/corebytegestion/clientes.php', 1),
		'create' => dol_buildpath('/corebytegestion/clientes.php?modo=crear', 1),
	),
	'clientes' => array(
		'module' => 'societe', 'title' => 'CorebyteCustomers', 'icon' => 'company',
		'read' => array('societe', 'lire'), 'write' => array('societe', 'creer'),
		'list' => '/societe/list.php?type=c&mainmenu=companies',
		'create' => '/societe/card.php?action=create&type=c&mainmenu=companies',
	),
	'pedidos' => array(
		'module' => 'order', 'title' => 'CorebyteOrders', 'icon' => 'order',
		'read' => array('commande', 'lire'), 'write' => array('commande', 'creer'),
		'list' => '/commande/list.php?mainmenu=commercial',
		'create' => '/commande/card.php?action=create&mainmenu=commercial',
		'quick' => array('CorebyteStoreOrders', '/commande/list.php?mainmenu=commercial&search_ref_customer=DEMO-'),
	),
	'incidencias' => array(
		'module' => 'ticket', 'title' => 'CorebyteTickets', 'icon' => 'ticket',
		'read' => array('ticket', 'read'), 'write' => array('ticket', 'write'),
		'list' => '/ticket/list.php?mainmenu=ticket',
		'create' => '/ticket/card.php?action=create&mode=init&mainmenu=ticket',
	),
	'configuracion' => array(
		'module' => 'corebytegestion', 'title' => 'CorebyteSettings', 'icon' => 'setup',
		'adminOnly' => true,
		'list' => dol_buildpath('/corebytegestion/configuracion.php', 1),
		'create' => dol_buildpath('/corebytegestion/configuracion.php', 1),
	),
);
$areasVisibles = array_filter($areas, static function ($area) use ($user) {
	if (!empty($area['adminOnly'])) {
		return !empty($user->admin);
	}
	return isModEnabled($area['module']) && (!empty($user->admin) || $user->hasRight(...$area['read']));
});

if (!$areasVisibles && empty($user->admin)) {
	accessforbidden();
}

$claveArea = GETPOST('area', 'aZ09');
if ($claveArea !== '' && !isset($areasVisibles[$claveArea])) {
	accessforbidden();
}
$area = $areasVisibles[$claveArea] ?? null;
$vista = GETPOST('view', 'aZ09') ?: 'list';
$actionsForArea = static function ($area) use ($user) {
	$acciones = array();
	$acciones['list'] = array($area['title'].'List', $area['list']);
	if (isset($area['create']) && (!empty($user->admin) || $user->hasRight(...$area['write']))) {
		$acciones['create'] = array($area['title'].'Create', $area['create']);
	}
	if (isset($area['quick'])) {
		$acciones['quick'] = $area['quick'];
	}
	return $acciones;
};
$acciones = $area ? $actionsForArea($area) : array();
$filaId = GETPOSTINT('registro');
$vistaFicha = $area && $filaId > 0 && in_array($vista, array('ver', 'editar', 'eliminar'), true);
if ($area && !$vistaFicha && !isset($acciones[$vista])) {
	accessforbidden();
}

$workspaceUrl = dol_buildpath('/corebytegestion/index.php', 1);
$urlInicio = $workspaceUrl.'?mainmenu=corebytegestion';
$urlArea = static function ($key, $accion = 'list') use ($urlInicio) {
	return dol_escape_htmltag($urlInicio.'&area='.$key.'&view='.$accion);
};
$urlEstilosMarco = dol_buildpath('/corebytegestion/css/marco.css', 1);
$logoUrl = dol_buildpath('/corebytegestion/img/bituno-logo.png', 1);
require __DIR__.'/tablas.php';
$consultaInicio = !$area ? dol_substr(trim(GETPOST('q', 'alphanohtml')), 0, 120) : '';
$areasBusqueda = $areasVisibles;
$enlaceAreaBusqueda = $urlArea;
if (!$area && GETPOSTINT('resultados') === 1) {
	header('Cache-Control: no-store');
	header('Content-Type: text/html; charset=UTF-8');
}
$tarjetasInicio = array_diff_key($areasVisibles, array('configuracion' => true));
$tabla = $area && $user->admin ? ($tablas[$claveArea] ?? null) : null;
$vistaTabla = $tabla && in_array($vista, array('list', 'quick'), true);
$accionGuardar = '';
if ($vista === 'editar') {
	$accionGuardar = array(
		'productos' => 'update', 'facturacion' => 'setinvoicedate', 'usuarios' => 'guardar',
		'clientes' => 'update', 'pedidos' => 'setref_client', 'incidencias' => 'update',
	)[$claveArea] ?? '';
} elseif ($claveArea === 'configuracion' && $vista === 'create') {
	$accionGuardar = 'guardar';
}
if ($vistaFicha) {
	if (!$tabla || empty($tabla['ficha'])) {
		accessforbidden();
	}
	$destino = destinoCoreByte($db, $tabla, $filaId, $vista);
	if (!$destino) {
		accessforbidden();
	}
	$acciones[$vista] = array(array('ver' => 'CorebyteView', 'editar' => 'Modify', 'eliminar' => 'Delete')[$vista], $destino);
}
$titulo = $langs->trans('CorebyteManagement');
$trazos = array(
	'home' => 'M3 10.5 12 3l9 7.5V21h-6v-6H9v6H3z',
	'buscar' => 'M16 10a6 6 0 1 1-12 0 6 6 0 0 1 12 0Zm-1.75 4.25L21 21',
	'product' => 'M12 3 21 7.5v9L12 21l-9-4.5v-9zM3 7.5l9 4.5 9-4.5M12 12v9M7.5 5.2l9 4.5',
	'bill' => 'M5 3h10l4 4v14H5zM15 3v5h4M8 12h8m-8 4h6',
	'user' => 'M16 8a4 4 0 1 1-8 0 4 4 0 0 1 8 0ZM4 21v-2a7 7 0 0 1 7-5h2a7 7 0 0 1 7 5v2',
	'company' => 'M3 21h18M6 21V5l8-2v18m0-12h5v12M9 8h2m-2 4h2m-2 4h2m5-3h1m-1 4h1',
	'order' => 'M3 4h2l2.5 11h11l2-7H6m3 12h.01m9 0h.01M8 20a1 1 0 1 0 2 0 1 1 0 0 0-2 0Zm9 0a1 1 0 1 0 2 0 1 1 0 0 0-2 0Z',
	'ticket' => 'M3 6h18v4a2 2 0 0 0 0 4v4H3v-4a2 2 0 0 0 0-4zM14 6v2m0 3v2m0 3v2',
	'setup' => 'M4 6h16M4 12h16M4 18h16M8 4v4m8 2v4m-6 2v4',
	'ver' => 'M2 12s4-6 10-6 10 6 10 6-4 6-10 6S2 12 2 12zM15 12a3 3 0 1 1-6 0 3 3 0 0 1 6 0z',
	'editar' => 'm14 5 5 5M4 20l5-1 11-11a2 2 0 0 0-5-5L4 14z',
	'eliminar' => 'M3 6h18M9 6V3h6v3m4 0-1 15H6L5 6m5 4v7m4-7v7',
	'volver' => 'M3 12l5-5m-5 5 5 5m-5-5h12m-3-7h7a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2h-7',
	'anterior' => 'm15 6-6 6 6 6',
	'siguiente' => 'm9 6 6 6-6 6',
	'primera' => 'm11 6-6 6 6 6m8-12-6 6 6 6',
	'ultima' => 'm5 6 6 6-6 6m8-12 6 6-6 6',
	'vista-tabla' => 'M3 5h18v14H3zM3 10h18M3 15h18M10 10v9',
	'vista-tarjetas' => 'M3 3h7v7H3zM14 3h7v7h-7zM3 14h7v7H3zM14 14h7v7h-7z',
);
$icono = static function ($clave) use ($trazos) {
	return '<svg class="corebyte-icono" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true" focusable="false"><path d="'.$trazos[$clave].'"/></svg>';
};
if (!$area && GETPOSTINT('resultados') === 1) {
	require __DIR__.'/resultados_busqueda.php';
	exit;
}
$conf->dol_hide_leftmenu = 1;
$conf->dol_hide_topmenu = 1;
llxHeader('', $titulo, '', '', 0, 0, array('/corebytegestion/js/espacio-de-trabajo.js'), array('/corebytegestion/css/panel.css'));
?>
	<div class="corebyte-espacio-de-trabajo">
		<aside class="corebyte-barra-lateral">
			<a class="corebyte-marca" href="<?php print dol_escape_htmltag($urlInicio); ?>">
				<img src="<?php print dol_escape_htmltag($logoUrl); ?>" alt="BitUno" width="2172" height="724">
			</a>
			<nav class="corebyte-espacio-de-trabajo-navegacion" aria-label="<?php print $langs->trans('CorebyteAreas'); ?>">
			<a href="<?php print dol_escape_htmltag($urlInicio); ?>" <?php if (!$area) { ?>aria-current="page"<?php } ?>>
				<?php print $icono('home'); ?>
				<?php print $langs->trans('CorebyteHome'); ?>
			</a>
			<?php foreach ($areasVisibles as $key => $entrada) { ?>
				<a href="<?php print $urlArea($key); ?>"
					<?php if ($claveArea === $key) { ?>aria-current="page"<?php } ?>>
					<?php print $icono($entrada['icon']); ?>
					<?php print $langs->trans($entrada['title']); ?>
				</a>
			<?php } ?>
			</nav>
		</aside>
		<div class="corebyte-contenido<?php if (!$area) { ?> corebyte-contenido--inicio<?php } ?>">
			<header class="corebyte-encabezado">
				<div class="corebyte-titulo-vista">
					<?php if ($area) { ?><span class="corebyte-tarjeta-icono"><?php print $icono($area['icon']); ?></span><?php } ?>
					<h1 id="corebyte-espacio-de-trabajo-titulo"><?php print $langs->trans($area['title'] ?? 'CorebyteHome'); ?></h1>
				</div>
				<?php if (!$area) { ?>
					<a class="corebyte-accion corebyte-salir" href="<?php print dol_escape_htmltag(DOL_URL_ROOT.'/index.php'); ?>">
						<?php print $icono('volver'); ?>
						<?php print $langs->trans('CorebyteBackToDolibarr'); ?>
					</a>
				<?php } ?>
			</header>
		<?php if (!$area) { ?>
			<section class="corebyte-inicio" aria-labelledby="corebyte-espacio-de-trabajo-titulo">
				<?php if (!$tarjetasInicio) { ?>
					<p><?php print $langs->trans('CorebyteNoAreas'); ?></p>
				<?php } else { ?>
				<form class="corebyte-buscador-inicio" role="search" method="get" action="<?php print dol_escape_htmltag($workspaceUrl); ?>">
					<input type="hidden" name="mainmenu" value="corebytegestion">
					<?php print $icono('buscar'); ?>
					<input type="search" name="q" maxlength="120" value="<?php print dol_escape_htmltag($consultaInicio); ?>"
						aria-label="<?php print $langs->trans('CorebyteSearchAreas'); ?>"
						placeholder="<?php print $langs->trans('CorebyteSearchAreas'); ?>" aria-controls="corebyte-resultados-inicio">
					<button class="corebyte-accion" type="submit"><?php print $langs->trans('Search'); ?></button>
				</form>
				<div id="corebyte-resultados-inicio" aria-live="polite" data-error="<?php print dol_escape_htmltag($langs->trans('CorebyteSearchIncomplete')); ?>">
					<?php require __DIR__.'/resultados_busqueda.php'; ?>
				</div>
				<?php } ?>
				<div class="corebyte-resumen-inicio"<?php if ($consultaInicio !== '') { ?> hidden<?php } ?>>
				<div class="corebyte-inicio-cuadricula" id="corebyte-tarjetas-inicio">
					<?php foreach ($tarjetasInicio as $key => $entrada) { ?>
						<?php
						$conteo = null;
						if ($user->admin) {
							$definicion = $tablas[$key];
							$resultado = $db->query('SELECT COUNT(*) AS cantidad FROM '.$definicion['origen'].' WHERE '.$definicion['filtro']);
							if ($resultado) {
								$conteo = (int) $db->fetch_object($resultado)->cantidad;
								$db->free($resultado);
							}
						}
						?>
						<a class="corebyte-inicio-tarjeta" href="<?php print $urlArea($key); ?>">
							<span>
								<?php if ($conteo !== null) { ?><strong class="corebyte-conteo"><?php print $conteo; ?></strong><?php } ?>
								<span class="corebyte-nombre-area"><?php print $langs->trans($entrada['title']); ?></span>
							</span>
							<span class="corebyte-tarjeta-icono"><?php print $icono($entrada['icon']); ?></span>
						</a>
					<?php } ?>
				</div>
				<?php if ($user->admin) { ?>
					<div class="corebyte-recientes">
					<?php foreach (array('pedidos' => 'CorebyteLatestOrders', 'incidencias' => 'CorebyteLatestTickets') as $clave => $etiqueta) { ?>
						<?php
						if (!isset($tarjetasInicio[$clave])) {
							continue;
						}
						$definicion = $tablas[$clave];
						$detalle = $clave === 'pedidos' ? 's.nom' : 'r.subject';
						$resultado = $db->query('SELECT r.rowid, r.ref, '.$detalle.' AS detalle FROM '.$definicion['origen'].' WHERE '.$definicion['filtro'].' ORDER BY r.rowid DESC'.$db->plimit(5));
						?>
						<section class="corebyte-panel-reciente">
							<h2><?php print $icono($tarjetasInicio[$clave]['icon']).$langs->trans($etiqueta); ?></h2>
							<?php if (!$resultado) { ?>
								<p><?php print $langs->trans('CorebyteTableFailed'); ?></p>
							<?php } elseif (!$db->num_rows($resultado)) { ?>
								<p><?php print $langs->trans('CorebyteNoRecords'); ?></p>
							<?php } else { ?>
								<ul>
								<?php while ($registro = $db->fetch_object($resultado)) { ?>
									<li><a href="<?php print $urlArea($clave, 'ver').'&amp;registro='.(int) $registro->rowid; ?>">
										<strong><?php print dol_escape_htmltag($registro->ref); ?></strong>
										<span><?php print dol_escape_htmltag($registro->detalle ?? ''); ?></span>
									</a></li>
								<?php } ?>
								</ul>
							<?php } ?>
							<?php if ($resultado) { $db->free($resultado); } ?>
						</section>
					<?php } ?>
					</div>
				<?php } ?>
				</div>
			</section>
		<?php } else { ?>
		<section class="corebyte-espacio-de-trabajo-principal" aria-labelledby="corebyte-espacio-de-trabajo-titulo">
			<nav class="corebyte-gestion-acciones" aria-label="<?php print $langs->trans('CorebyteAreaActions'); ?>">
				<?php foreach ($acciones as $claveAccion => $accion) { ?>
					<a class="corebyte-accion" href="<?php print $urlArea($claveArea, $claveAccion).($vistaFicha && $claveAccion === $vista ? '&amp;registro='.$filaId : ''); ?>"
						<?php if ($vista === $claveAccion) { ?>aria-current="page"<?php } ?>>
						<?php print $langs->trans($accion[0]); ?>
					</a>
				<?php } ?>
			</nav>
			<?php if ($vistaTabla) { ?>
				<?php require __DIR__.'/tabla.php'; ?>
			<?php } else { ?>
			<iframe id="corebyte-espacio-de-trabajo-marco"
				<?php if ($accionGuardar !== '') { ?>data-accion-guardar="<?php print dol_escape_htmltag($accionGuardar); ?>"<?php } ?>
				<?php if ($claveArea === 'productos' && $vista === 'eliminar') { ?>data-confirmacion-producto<?php } ?>
				title="<?php print dol_escape_htmltag($langs->trans($acciones[$vista][0])); ?>"
				src="<?php print dol_escape_htmltag($vistaFicha || !empty($area['adminOnly']) ? $acciones[$vista][1] : DOL_URL_ROOT.$acciones[$vista][1]); ?>"
				data-stylesheet="<?php print dol_escape_htmltag($urlEstilosMarco); ?>">
			</iframe>
			<?php } ?>
		</section>
		<?php } ?>
		</div>
		<?php if ($vistaTabla || $accionGuardar !== '') { ?>
		<dialog class="corebyte-confirmacion" id="corebyte-confirmacion" aria-labelledby="corebyte-confirmacion-titulo" aria-describedby="corebyte-confirmacion-texto">
			<form method="dialog">
				<div class="corebyte-confirmacion-encabezado">
					<span class="corebyte-confirmacion-icono" data-icono="editar"><?php print $icono('editar'); ?></span>
					<span class="corebyte-confirmacion-icono" data-icono="eliminar"><?php print $icono('eliminar'); ?></span>
					<h2 id="corebyte-confirmacion-titulo"></h2>
				</div>
				<p id="corebyte-confirmacion-texto"></p>
				<div class="corebyte-confirmacion-acciones">
					<button class="corebyte-accion" value="cancelar" autofocus><?php print $langs->trans('Cancel'); ?></button>
					<button class="corebyte-accion corebyte-confirmar" value="continuar"
						data-guardar="<?php print dol_escape_htmltag($langs->trans('Save')); ?>"
						data-titulo-guardar="<?php print dol_escape_htmltag($langs->trans('CorebyteSaveChanges')); ?>"
						data-texto-guardar="<?php print dol_escape_htmltag($langs->trans('CorebyteConfirmEdit')); ?>"><?php print $langs->trans('Continue'); ?></button>
				</div>
			</form>
		</dialog>
		<?php } ?>
	</div>
<?php
llxFooter();
$db->close();
