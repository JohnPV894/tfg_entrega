<?php

$prefijo = MAIN_DB_PREFIX;
$entidad = (int) $conf->entity;
$tablas = array(
    'productos' => array(
        'origen' => "{$prefijo}product r", 'filtro' => "r.entity = $entidad AND r.fk_product_type = 0",
        'campos' => 'r.rowid AS id, r.ref, r.label, r.price, r.stock, r.tosell AS estado',
        'buscar' => array('r.ref', 'r.label'), 'buscarAdicional' => array('r.description'), 'buscarCategorias' => true,
        'ficha' => '/product/card.php?id=', 'editar' => 'edit',
        'columnas' => array('ref'=>'Ref', 'label'=>'Label', 'price'=>'CorebytePriceBeforeTax', 'stock'=>'Stock', 'estado'=>'Status'),
        'orden' => 'r.ref ASC, r.rowid ASC',
        'estados' => array('OffSale', 'OnSell'),
    ),
    'facturacion' => array(
        'origen' => "{$prefijo}facture r LEFT JOIN {$prefijo}societe s ON s.rowid = r.fk_soc", 'filtro' => "r.entity = $entidad",
        'campos' => 'r.rowid AS id, r.ref, s.nom AS tercero, r.total_ttc AS total, IF(r.paye = 1, 4, r.fk_statut) AS estado',
        'buscar' => array('r.ref', 's.nom'), 'ficha' => '/compta/facture/card.php?facid=', 'editar' => 'editinvoicedate',
        'columnas' => array('ref'=>'Ref', 'tercero'=>'ThirdParty', 'total'=>'TotalTTC', 'estado'=>'Status'),
        'estados' => array('Draft', 'Validated', 'Closed', 'Canceled', 'Paid'), 'borrador' => true,
        'rapido' => 'r.fk_statut = 1 AND r.paye = 0',
    ),
    'clientes' => array(
        'origen' => "{$prefijo}societe r", 'filtro' => "r.entity = $entidad AND r.client > 0",
        'campos' => 'r.rowid AS id, r.code_client AS ref, r.nom AS tercero, r.email, r.town',
        'buscar' => array('r.code_client', 'r.nom', 'r.email', 'r.town'), 'ficha' => '/societe/card.php?socid=', 'editar' => 'edit',
        'columnas' => array('ref'=>'CustomerCode', 'tercero'=>'ThirdParty', 'email'=>'Email', 'town'=>'Town'),
    ),
    'pedidos' => array(
        'origen' => "{$prefijo}commande r LEFT JOIN {$prefijo}societe s ON s.rowid = r.fk_soc", 'filtro' => "r.entity = $entidad",
        'campos' => 'r.rowid AS id, r.ref, r.ref_client, s.nom AS tercero, r.total_ttc AS total, r.fk_statut AS estado, r.ref_ext',
        'buscar' => array('r.ref', 'r.ref_client', 's.nom'), 'ficha' => '/commande/card.php?id=', 'editar' => 'editref_client',
        'columnas' => array('ref'=>'Ref', 'ref_client'=>'RefCustomerOrder', 'tercero'=>'ThirdParty', 'total'=>'TotalTTC', 'estado'=>'Status'),
        'estados' => array(-1=>'Canceled', 'Draft', 'Validated', 'InProgress', 'Closed'), 'borrador' => true,
        'rapido' => "r.ref_ext LIKE 'corebyte-pedido-%'",
    ),
    'incidencias' => array(
        'origen' => "{$prefijo}ticket r LEFT JOIN {$prefijo}societe s ON s.rowid = r.fk_soc", 'filtro' => "r.entity = $entidad",
        'campos' => 'r.rowid AS id, r.ref, r.subject, s.nom AS tercero, r.fk_statut AS estado, r.track_id',
        'buscar' => array('r.ref', 'r.subject', 's.nom'), 'ficha' => '/ticket/card.php?id=', 'editar' => 'edit',
        'columnas' => array('ref'=>'Ref', 'subject'=>'Subject', 'tercero'=>'ThirdParty', 'estado'=>'Status'),
        'estados' => array('Draft', 'Read', 'Assigned', 'InProgress', 5=>'Waiting', 7=>'OnHold', 8=>'Closed', 9=>'Canceled'),
    ),
    'usuarios' => array(
        'origen' => 'users r', 'filtro' => '1 = 1',
        'campos' => 'r.id, r.name, r.email, r.is_active AS estado, EXISTS (SELECT 1 FROM corebyte_pedidos p WHERE p.usuario_id = r.id) AS tiene_pedidos',
        'buscar' => array('r.name', 'r.email'), 'ficha' => '/custom/corebytegestion/clientes.php?id=',
        'columnas' => array('name'=>'Name', 'email'=>'Email', 'estado'=>'Status'),
        'estados' => array('CorebyteStoreUserSuspended', 'CorebyteStoreUserActive'), 'usuarios' => true,
    ),
    'configuracion' => array('configuracion' => true),
);

function filtroBusquedaCoreByte($db, array $tabla, $consulta, $incluirAdicionales = true)
{
    $filtro = '';
    $campos = array_merge($tabla['buscar'], $incluirAdicionales ? ($tabla['buscarAdicional'] ?? array()) : array());
    foreach (preg_split('/\s+/u', $consulta, -1, PREG_SPLIT_NO_EMPTY) ?: array() as $termino) {
        $patron = "'%".$db->escape($db->escapeforlike($termino))."%'";
        $criterios = array();
        foreach ($campos as $campo) {
            $criterios[] = $campo.' LIKE '.$patron;
        }
        if (!empty($tabla['buscarCategorias'])) {
            $criterios[] = 'EXISTS (SELECT 1 FROM '.MAIN_DB_PREFIX.'categorie_product cp INNER JOIN '
                .MAIN_DB_PREFIX.'categorie c ON c.rowid = cp.fk_categorie WHERE cp.fk_product = r.rowid'
                .' AND c.entity = r.entity AND c.label LIKE '.$patron.')';
        }
        $filtro .= ' AND ('.implode(' OR ', $criterios).')';
    }
    return $filtro;
}

function ordenBusquedaCoreByte($db, array $tabla, $consulta)
{
    $orden = $tabla['orden'] ?? 'id DESC';
    if ($consulta !== '' && !empty($tabla['buscarAdicional'])) {
        return 'CASE WHEN 1=1'.filtroBusquedaCoreByte($db, $tabla, $consulta, false).' THEN 0 ELSE 1 END, '.$orden;
    }
    return $orden;
}

function filtroVisibilidadBusquedaCoreByte($usuario, $seccion)
{
    if ($usuario->admin) {
        return '';
    }
    $idUsuario = (int) $usuario->id;
    if ($seccion === 'incidencias' && getDolGlobalString('TICKET_LIMIT_VIEW_ASSIGNED_ONLY')) {
        return ' AND r.fk_user_assign = '.$idUsuario;
    }
    if (in_array($seccion, array('clientes', 'facturacion', 'pedidos'), true) && !$usuario->hasRight('societe', 'client', 'voir')) {
        $cliente = $seccion === 'clientes' ? 'r.rowid' : 'r.fk_soc';
        return ' AND EXISTS (SELECT 1 FROM '.MAIN_DB_PREFIX.'societe_commerciaux sc WHERE sc.fk_soc = '
            .$cliente.' AND sc.fk_user = '.$idUsuario.')';
    }
    return '';
}

function fotoTarjetaProductoCoreByte($producto, $directorio)
{
    if ($directorio === '') {
        return '';
    }

    $rutas = array(get_exdir(0, 0, 0, 1, $producto, 'product'));
    if (getDolGlobalInt('PRODUCT_USE_OLD_PATH_FOR_PHOTO')) {
        $rutas[] = get_exdir($producto->id, 2, 0, 0, $producto, 'product').$producto->id.'/photos/';
    }
    foreach ($rutas as $ruta) {
        $ruta = rtrim($ruta, '/').'/';
        $fotos = $producto->liste_photos($directorio.'/'.$ruta, 1);
        if ($fotos) {
            $foto = $fotos[0]['photo_vignette'] ?: $fotos[0]['photo'];
            return DOL_URL_ROOT.'/viewimage.php?'.http_build_query(array(
                'modulepart' => 'product', 'entity' => $producto->entity, 'file' => $ruta.$foto,
            ));
        }
    }
    return '';
}

function accionesFilaCoreByte(array $tabla, $fila)
{
    if (!empty($tabla['usuarios'])) {
        return $fila->tiene_pedidos ? array('ver', 'editar') : array('ver', 'editar', 'eliminar');
    }
    if (!empty($tabla['borrador']) && ((int) $fila->estado !== 0 || strpos((string) ($fila->ref_ext ?? ''), 'corebyte-pedido-') === 0)) {
        return array('ver');
    }
    return array('ver', 'editar', 'eliminar');
}

function destinoCoreByte($db, array $tabla, $id, $vista)
{
    $columnaId = !empty($tabla['usuarios']) ? 'r.id' : 'r.rowid';
    $resultado = $db->query('SELECT '.$tabla['campos'].' FROM '.$tabla['origen'].' WHERE '.$tabla['filtro'].' AND '.$columnaId.' = '.(int) $id);
    $fila = $resultado ? $db->fetch_object($resultado) : null;
    if (!$fila || !in_array($vista, accionesFilaCoreByte($tabla, $fila), true)) {
        return null;
    }
    $url = DOL_URL_ROOT.$tabla['ficha'].(int) $id;
    if (!empty($tabla['usuarios'])) {
        return dol_buildpath('/corebytegestion/clientes.php', 1).'?id='.(int) $id.'&modo='.$vista;
    }
    if ($vista === 'ver') {
        return $url;
    }
    if ($vista === 'eliminar' && isset($fila->track_id)) {
        $url .= '&track_id='.rawurlencode($fila->track_id);
    }
    return $url.'&action='.($vista === 'editar' ? $tabla['editar'] : 'delete').'&token='.rawurlencode(newToken());
}
