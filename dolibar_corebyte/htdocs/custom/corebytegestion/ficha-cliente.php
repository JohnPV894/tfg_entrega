<?php

$escaparFicha = static function ($valor) {
    return dol_escape_htmltag((string) $valor);
};
$idCliente = (int) $cuenta->id;
$entidad = (int) $conf->entity;
$prefijo = MAIN_DB_PREFIX;
$secciones = array(
    'perfil' => 'Perfil',
    'direcciones' => 'Direcciones',
    'pedidos' => 'Pedidos',
    'facturas' => 'Facturas',
    'resenas' => 'Reseñas',
    'guardados' => 'Productos guardados',
);
$seccion = GETPOST('seccion', 'aZ09');
if (!isset($secciones[$seccion])) {
    $seccion = 'perfil';
}
$paginaFicha = max(0, min(100000, GETPOSTINT('paginaFicha')));
$filasPorPagina = 20;
$urlSeccion = static function ($destino, $pagina = 0) use ($urlCuenta, $escaparFicha) {
    return $escaparFicha($urlCuenta.'&'.http_build_query(array('seccion' => $destino, 'paginaFicha' => $pagina)));
};

$consultaFicha = '';
$columnas = array();
$enlaceRegistro = '';
switch ($seccion) {
    case 'direcciones':
        $camposDireccion = 'id, recipient, phone, address_line1, address_line2, postal_code, city, region, country, predeterminada';
        $consultaFicha = "SELECT 'Envío' AS tipo, $camposDireccion, NULL AS datos_fiscales
            FROM customer_shipping WHERE user_id = $idCliente
            UNION ALL
            SELECT 'Facturación' AS tipo, $camposDireccion, datos_fiscales
            FROM corebyte_direcciones_facturacion WHERE user_id = $idCliente
            ORDER BY tipo, predeterminada DESC, id";
        $columnas = array('tipo' => 'Tipo', 'recipient' => 'Destinatario', 'phone' => 'Teléfono', 'direccion' => 'Dirección', 'principal' => 'Principal', 'fiscal' => 'Datos fiscales');
        break;
    case 'pedidos':
        $consultaFicha = "SELECT CONCAT('DEMO-', p.id) AS referencia, p.creado_en AS fecha, p.total_centavos / 100 AS total,
            p.entrega, p.pago, p.articulos, p.devolucion_solicitada_en AS devolucion, c.rowid AS enlace_id
            FROM corebyte_pedidos p
            LEFT JOIN {$prefijo}commande c ON c.ref_ext = CONCAT('corebyte-pedido-', p.id) AND c.entity = $entidad
            WHERE p.usuario_id = $idCliente ORDER BY p.id DESC, c.rowid DESC";
        $columnas = array('referencia' => 'Pedido', 'fecha' => 'Fecha', 'productos' => 'Productos', 'total' => 'Total', 'entrega' => 'Entrega', 'pago' => 'Método de pago', 'devolucion' => 'Devolución solicitada');
        $enlaceRegistro = '/commande/card.php?id=';
        break;
    case 'facturas':
        $consultaFicha = "SELECT f.ref AS referencia, f.datef AS fecha, f.total_ttc AS total,
            f.fk_statut AS estado, f.paye AS pagada, f.rowid AS enlace_id
            FROM {$prefijo}facture f WHERE f.entity = $entidad AND EXISTS (
                SELECT 1 FROM corebyte_pedidos p
                JOIN {$prefijo}commande c ON c.ref_ext = CONCAT('corebyte-pedido-', p.id) AND c.entity = $entidad
                JOIN {$prefijo}element_element e ON e.fk_source = c.rowid AND e.sourcetype = 'commande'
                    AND e.targettype = 'facture' AND e.fk_target = f.rowid
                WHERE p.usuario_id = $idCliente
            ) ORDER BY f.datef DESC, f.rowid DESC";
        $columnas = array('referencia' => 'Factura', 'fecha' => 'Fecha', 'total' => 'Total', 'estadoTexto' => 'Estado');
        $enlaceRegistro = '/compta/facture/card.php?facid=';
        break;
    case 'resenas':
        $consultaFicha = "SELECT r.product_id, p.label AS producto, r.rating, r.title, r.comment, r.updated_at AS fecha
            FROM corebyte_product_reviews r LEFT JOIN {$prefijo}product p ON p.rowid = r.product_id AND p.entity = $entidad
            WHERE r.user_id = $idCliente ORDER BY r.updated_at DESC, r.product_id DESC";
        $columnas = array('producto' => 'Producto', 'rating' => 'Calificación', 'title' => 'Título', 'comment' => 'Comentario', 'fecha' => 'Fecha');
        break;
    case 'guardados':
        $consultaFicha = "SELECT contenido FROM corebyte_productos_guardados WHERE usuario_id = $idCliente";
        break;
}

$registros = array();
$consultaCorrecta = true;
if ($consultaFicha !== '') {
    $resultadoFicha = $db->query($consultaFicha.$db->plimit($filasPorPagina + 1, $paginaFicha * $filasPorPagina));
    $consultaCorrecta = (bool) $resultadoFicha;
    if ($resultadoFicha) {
        while ($registroFicha = $db->fetch_object($resultadoFicha)) {
            $registros[] = $registroFicha;
        }
        $db->free($resultadoFicha);
    }
}
$haySiguiente = count($registros) > $filasPorPagina;
if ($haySiguiente) {
    array_pop($registros);
}
$gruposGuardados = array();
$nombresGuardados = array();
if ($seccion === 'guardados' && $registros) {
    $contenido = json_decode($registros[0]->contenido, true);
    $gruposGuardados = array(
        'Favoritos' => array_fill_keys($contenido['favorites'] ?? array(), null),
        'Carrito' => $contenido['cart'] ?? array(),
    );
    $idsGuardados = array_unique(array_map('intval', array_merge(array_keys($gruposGuardados['Favoritos']), array_keys($gruposGuardados['Carrito']))));
    if ($idsGuardados) {
        $resultadoProductos = $db->query("SELECT rowid, label FROM {$prefijo}product WHERE entity = $entidad AND rowid IN (".implode(',', $idsGuardados).')');
        if ($resultadoProductos) {
            while ($producto = $db->fetch_object($resultadoProductos)) {
                $nombresGuardados[(int) $producto->rowid] = $producto->label;
            }
            $db->free($resultadoProductos);
        }
    }
}
$estadoCuenta = $langs->trans($cuenta->is_active ? 'CorebyteStoreUserActive' : 'CorebyteStoreUserSuspended');
$datosPerfil = array(
    'Nombre' => $cuenta->name,
    'Correo electrónico' => $cuenta->email,
    'Alias' => $cuenta->nick,
    'Fecha de nacimiento' => $cuenta->fecha_nacimiento ? dol_print_date($db->jdate($cuenta->fecha_nacimiento), 'day') : '',
);
$urlVolver = dol_buildpath('/corebytegestion/index.php?mainmenu=corebytegestion&area=usuarios&view=list', 1);
$urlEditar = dol_buildpath('/corebytegestion/index.php?mainmenu=corebytegestion&area=usuarios&view=editar&registro='.$idCliente, 1);
llxHeader('', 'Ficha del cliente', '', '', 0, 0, array(), array('/corebytegestion/css/identidad.css', '/corebytegestion/css/ficha-cliente.css'));
?>
<div class="corebyte-ficha-cliente">
    <a class="corebyte-ficha-volver" href="<?php print $escaparFicha($urlVolver); ?>" target="_top">← Volver a usuarios</a>
    <header class="corebyte-ficha-resumen">
        <div>
            <h1><?php print $escaparFicha($cuenta->name); ?></h1>
            <p><?php print $escaparFicha($cuenta->email); ?></p>
        </div>
        <dl>
            <div><dt>ID de usuario</dt><dd>#<?php print $idCliente; ?></dd></div>
            <div><dt>Fecha de registro</dt><dd><?php print $escaparFicha(dol_print_date($db->jdate($cuenta->created_at), 'day')); ?></dd></div>
            <div><dt>Estado</dt><dd><span class="corebyte-ficha-estado <?php print $cuenta->is_active ? 'activa' : 'suspendida'; ?>"><?php print $escaparFicha($estadoCuenta); ?></span></dd></div>
        </dl>
    </header>
    <nav class="corebyte-ficha-secciones" aria-label="Información del cliente">
        <?php foreach ($secciones as $claveSeccion => $tituloSeccion) { ?>
            <a href="<?php print $urlSeccion($claveSeccion); ?>"<?php if ($claveSeccion === $seccion) { ?> aria-current="page"<?php } ?>><?php print $escaparFicha($tituloSeccion); ?></a>
        <?php } ?>
    </nav>
    <section class="corebyte-ficha-panel" aria-labelledby="corebyte-ficha-titulo">
        <div class="corebyte-ficha-panel-cabecera">
            <h2 id="corebyte-ficha-titulo"><?php print $escaparFicha($seccion === 'perfil' ? 'Datos del cliente' : $secciones[$seccion]); ?></h2>
            <?php if ($seccion === 'perfil') { ?><a href="<?php print $escaparFicha($urlEditar); ?>" target="_top">Editar cuenta</a><?php } ?>
        </div>
        <?php if ($seccion === 'perfil') { ?>
            <dl class="corebyte-ficha-datos">
                <?php foreach ($datosPerfil as $etiqueta => $valor) { ?>
                    <div><dt><?php print $escaparFicha($etiqueta); ?></dt><dd><?php print $escaparFicha($valor ?: '—'); ?></dd></div>
                <?php } ?>
            </dl>
        <?php } elseif (!$consultaCorrecta) { ?>
            <p role="alert">No se pudo cargar esta sección.</p>
        <?php } elseif (!$registros) { ?>
            <p>No hay registros en esta sección.</p>
        <?php } elseif ($seccion === 'guardados') { ?>
            <?php foreach ($gruposGuardados as $grupo => $productos) { ?>
                <h3><?php print $escaparFicha($grupo); ?></h3>
                <?php if (!$productos) { ?><p>Sin productos.</p><?php } else { ?>
                    <ul>
                    <?php foreach ($productos as $productoId => $cantidad) { ?>
                        <li><?php print $escaparFicha($nombresGuardados[$productoId] ?? 'Producto #'.(int) $productoId); ?><?php if ($cantidad !== null) { ?> · <?php print (int) $cantidad; ?> unidades<?php } ?></li>
                    <?php } ?>
                    </ul>
                <?php } ?>
            <?php } ?>
        <?php } else { ?>
            <div class="corebyte-ficha-tabla" tabindex="0" role="region" aria-labelledby="corebyte-ficha-titulo">
                <table>
                    <thead><tr><?php foreach ($columnas as $etiqueta) { ?><th scope="col"><?php print $escaparFicha($etiqueta); ?></th><?php } ?></tr></thead>
                    <tbody>
                    <?php foreach ($registros as $fila) {
                        if ($seccion === 'direcciones') {
                            $fila->direccion = implode(', ', array_filter(array($fila->address_line1, $fila->address_line2, trim($fila->postal_code.' '.$fila->city), $fila->region, $fila->country)));
                            $fila->principal = $fila->predeterminada ? 'Sí' : 'No';
                            $fiscales = json_decode($fila->datos_fiscales ?? '', true);
                            $fila->fiscal = implode(' · ', array_filter(array(
                                $fiscales['nombreEmpresa'] ?? trim(($fiscales['nombre'] ?? '').' '.($fiscales['apellidos'] ?? '')),
                                $fiscales['cifNif'] ?? $fiscales['dniNie'] ?? '',
                            )));
                        } elseif ($seccion === 'pedidos') {
                            $articulos = json_decode($fila->articulos, true) ?? array();
                            $fila->productos = implode(' · ', array_map(static function ($articulo) {
                                return ($articulo['nombre'] ?? 'Producto').' × '.(int) ($articulo['cantidad'] ?? 0);
                            }, $articulos));
                            $fila->entrega = ucfirst($fila->entrega === 'estandar' ? 'estándar' : $fila->entrega);
                            $fila->pago = array('visa' => 'Visa', 'mastercard' => 'Mastercard', 'transferencia' => 'Transferencia')[$fila->pago] ?? $fila->pago;
                        } elseif ($seccion === 'facturas') {
                            $fila->estadoTexto = $fila->pagada ? 'Pagada' : (array('Borrador', 'Validada', 'Cerrada', 'Cancelada')[$fila->estado] ?? '—');
                        } else {
                            $fila->producto = $fila->producto ?: '#'.$fila->product_id;
                            $fila->rating .= '/5';
                        }
                        ?>
                        <tr>
                            <?php foreach ($columnas as $campo => $etiqueta) {
                                $valor = $fila->$campo ?? '';
                                if ($valor !== '' && in_array($campo, array('fecha', 'devolucion'), true)) {
                                    $valor = dol_print_date($db->jdate($valor), 'day');
                                } elseif ($campo === 'total') {
                                    $valor = price($valor).' €';
                                }
                                ?>
                                <td><?php if ($campo === 'referencia' && !empty($fila->enlace_id)) { ?>
                                    <a href="<?php print $escaparFicha(DOL_URL_ROOT.$enlaceRegistro.(int) $fila->enlace_id); ?>"><?php print $escaparFicha($valor); ?></a>
                                <?php } else { print $escaparFicha($valor === '' ? '—' : $valor); } ?></td>
                            <?php } ?>
                        </tr>
                    <?php } ?>
                    </tbody>
                </table>
            </div>
        <?php } ?>
        <?php if ($consultaCorrecta && ($paginaFicha > 0 || $haySiguiente)) { ?>
            <nav class="corebyte-ficha-paginacion" aria-label="Páginas de resultados">
                <?php if ($paginaFicha > 0) { ?><a href="<?php print $urlSeccion($seccion, $paginaFicha - 1); ?>">Anterior</a><?php } ?>
                <?php if ($haySiguiente) { ?><a href="<?php print $urlSeccion($seccion, $paginaFicha + 1); ?>">Siguiente</a><?php } ?>
            </nav>
        <?php } ?>
    </section>
</div>
<?php llxFooter(); $db->close(); ?>
