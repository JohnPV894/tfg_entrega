<?php

$langs->loadLangs(array('products', 'orders', 'bills', 'companies', 'tickets'));
$escapar = static function ($valor) { return dol_escape_htmltag((string) $valor); };
$consulta = trim(GETPOST('q', 'alphanohtml'));
$pagina = max(0, GETPOSTINT('pagina'));
$opcionesFilas = array(10, 25, 50, 100);
$filasSolicitadas = GETPOSTINT('filas');
$limite = in_array($filasSolicitadas, $opcionesFilas, true) ? $filasSolicitadas : 25;
$urlTabla = $urlInicio.'&area='.$claveArea.'&view='.$vista;
$selectorFormato = static function () use ($langs, $icono) {
    ?>
    <div class="corebyte-selector-formato" hidden>
        <label for="corebyte-formato"><?php print $langs->trans('CorebyteListFormat'); ?></label>
        <div class="corebyte-formato-control" data-formato="tabla">
            <span class="corebyte-formato-icono" data-icono-formato="tabla" aria-hidden="true"><?php print $icono('vista-tabla'); ?></span>
            <span class="corebyte-formato-icono" data-icono-formato="tarjetas" aria-hidden="true"><?php print $icono('vista-tarjetas'); ?></span>
            <select id="corebyte-formato">
                <option value="tabla"><?php print $langs->trans('CorebyteTableFormat'); ?></option>
                <option value="tarjetas"><?php print $langs->trans('CorebyteCardsFormat'); ?></option>
            </select>
        </div>
    </div>
    <?php
};
?>
<div class="corebyte-tabla-panel">
<?php if (!empty($tabla['configuracion'])) { ?>
    <?php
    require_once __DIR__.'/lib/datos_publicos.lib.php';
    $valores = leerDatosPublicosCorebyte();
    ?>
    <div class="corebyte-tabla-barra-herramientas corebyte-barra-formato-configuracion" hidden><?php $selectorFormato(); ?></div>
    <table class="corebyte-tabla corebyte-tabla-datos-publicos" role="table"><thead><tr><th scope="col"><?php print $langs->trans('CorebyteField'); ?></th><th scope="col"><?php print $langs->trans('Value'); ?></th></tr></thead><tbody>
    <?php foreach (camposDatosPublicosCorebyte() as $campos) { ?>
        <?php foreach ($campos as $campo => list($etiqueta)) { ?>
            <tr><th scope="row"><?php print $langs->trans($etiqueta); ?></th><td><?php print $escapar($valores[$campo] ?: '—'); ?></td></tr>
        <?php } ?>
    <?php } ?>
    </tbody></table>
<?php } else { ?>
    <form class="corebyte-tabla-barra-herramientas" method="get" action="<?php print $escapar($workspaceUrl); ?>">
        <input type="hidden" name="mainmenu" value="corebytegestion">
        <input type="hidden" name="area" value="<?php print $escapar($claveArea); ?>">
        <input type="hidden" name="view" value="<?php print $escapar($vista); ?>">
        <label for="corebyte-buscar"><?php print $langs->trans('Search'); ?></label>
        <input id="corebyte-buscar" type="search" name="q" maxlength="120" value="<?php print $escapar($consulta); ?>">
        <button class="corebyte-accion" type="submit"><?php print $langs->trans('Search'); ?></button>
        <?php if ($consulta !== '') { ?><a class="corebyte-accion" href="<?php print $escapar($urlTabla.'&filas='.$limite); ?>"><?php print $langs->trans('CorebyteClearSearch'); ?></a><?php } ?>
        <div class="corebyte-selector-filas">
            <label for="corebyte-filas"><?php print $langs->trans('CorebyteRowsPerPage'); ?></label>
            <select id="corebyte-filas" name="filas">
                <?php foreach ($opcionesFilas as $cantidadFilas) { ?>
                    <option value="<?php print $cantidadFilas; ?>"<?php if ($cantidadFilas === $limite) { ?> selected<?php } ?>><?php print $cantidadFilas; ?></option>
                <?php } ?>
            </select>
        </div>
        <?php $selectorFormato(); ?>
    </form>
    <?php
    $filtro = $tabla['filtro'];
    if ($vista === 'quick') {
        $filtro .= ' AND '.$tabla['rapido'];
    }
    $filtro .= filtroBusquedaCoreByte($db, $tabla, $consulta);
    $origenFiltrado = ' FROM '.$tabla['origen'].' WHERE '.$filtro;
    $conteo = $db->query('SELECT COUNT(*) AS cantidad'.$origenFiltrado);
    $totalPaginas = 0;
    $resultado = false;
    if ($conteo) {
        $totalPaginas = (int) ceil((int) $db->fetch_object($conteo)->cantidad / $limite);
        $db->free($conteo);
        $pagina = min($pagina, max(0, $totalPaginas - 1));
        $resultado = $db->query('SELECT '.$tabla['campos'].$origenFiltrado.' ORDER BY '
            .ordenBusquedaCoreByte($db, $tabla, $consulta).$db->plimit($limite, $pagina * $limite));
    }
    $filas = array();
    if ($resultado) {
        while ($fila = $db->fetch_object($resultado)) {
            $filas[] = $fila;
        }
        $db->free($resultado);
    }
    ?>
    <?php if (!$resultado) { ?>
        <p class="corebyte-tabla-vacio" role="alert"><?php print $langs->trans('CorebyteTableFailed'); ?></p>
    <?php } elseif (!$filas) { ?>
        <p class="corebyte-tabla-vacio"><?php print $langs->trans('CorebyteNoRecords'); ?></p>
    <?php } else { ?>
        <?php
        $mostrarFotos = $claveArea === 'productos' && $user->hasRight('produit', 'lire');
        if ($mostrarFotos) {
            require_once DOL_DOCUMENT_ROOT.'/product/class/product.class.php';
            $productoFoto = new Product($db);
            $productoFoto->entity = $conf->entity;
        }
        ?>
        <div class="corebyte-tabla-desplazamiento" tabindex="0" role="region" aria-labelledby="corebyte-espacio-de-trabajo-titulo">
        <table class="corebyte-tabla" role="table">
            <thead><tr>
                <?php foreach ($tabla['columnas'] as $tituloColumna) { ?><th scope="col"><?php print $langs->trans($tituloColumna); ?></th><?php } ?>
                <th scope="col"><?php print $langs->trans('Actions'); ?></th>
            </tr></thead>
            <tbody><?php foreach ($filas as $fila) { ?>
                <tr<?php if ($claveArea === 'productos') { ?> class="corebyte-tarjeta-producto"<?php } ?>>
                <?php foreach ($tabla['columnas'] as $clave => $tituloColumna) { ?>
                    <?php $valor = $fila->$clave ?? ''; ?>
                    <td data-campo="<?php print $escapar($clave); ?>" data-etiqueta="<?php print dol_escape_htmltag($langs->trans($tituloColumna)); ?>">
                    <?php if ($claveArea === 'productos' && $clave === 'label') {
                        $urlFoto = '';
                        if ($mostrarFotos) {
                            $productoFoto->id = (int) $fila->id;
                            $productoFoto->ref = $fila->ref;
                            $urlFoto = fotoTarjetaProductoCoreByte($productoFoto, $conf->product->multidir_output[$conf->entity] ?? '');
                        }
                        ?>
                        <div class="corebyte-foto-producto" aria-hidden="true">
                            <?php print $icono('product'); ?>
                            <?php if ($urlFoto !== '') { ?>
                                <img src="<?php print $escapar($urlFoto); ?>" loading="lazy" decoding="async" alt="">
                            <?php } ?>
                        </div>
                        <strong class="corebyte-nombre-producto"><?php print $escapar($valor); ?></strong>
                    <?php } elseif ($clave === 'estado') { ?>
                        <span class="corebyte-estado"><?php print $escapar(isset($tabla['estados'][$valor]) ? $langs->trans($tabla['estados'][$valor]) : $valor); ?></span>
                    <?php } else { print $escapar(in_array($clave, array('price', 'total'), true) ? price($valor, 0, $langs, 1, -1, -1, $conf->currency) : ($valor === '' ? '—' : $valor)); } ?></td>
                <?php } ?>
                <td data-etiqueta="<?php print dol_escape_htmltag($langs->trans('Actions')); ?>"><div class="corebyte-fila-acciones">
                    <?php foreach (accionesFilaCoreByte($tabla, $fila) as $accion) { ?>
                        <?php $etiqueta = $langs->trans(array('ver'=>'CorebyteView', 'editar'=>'Modify', 'eliminar'=>'Delete')[$accion]).' '.(($fila->ref ?? '') ?: ($fila->name ?? $fila->tercero ?? $fila->id)); ?>
                        <a class="corebyte-accion corebyte-fila-<?php print $accion; ?>" href="<?php print $urlArea($claveArea, $accion).'&amp;registro='.(int) $fila->id; ?>"
                            title="<?php print $escapar($etiqueta); ?>" aria-label="<?php print $escapar($etiqueta); ?>"
                            <?php if ($accion === 'eliminar') { ?>data-confirmar="<?php print $escapar($langs->trans('CorebyteConfirmDelete')); ?>"<?php } ?>><?php print $icono($accion); ?></a>
                    <?php } ?>
                </div></td>
                </tr>
            <?php } ?></tbody>
        </table>
        </div>
    <?php } ?>
    <?php if ($resultado && $totalPaginas > 1) {
        $ultimaPagina = $totalPaginas - 1;
        $inicioVentana = max(0, min($pagina - 1, $ultimaPagina - 2));
        $paginasVisibles = array_unique(array_merge(array(0), range($inicioVentana, $inicioVentana + 2), array($ultimaPagina)));
        if ($totalPaginas <= 5) {
            $paginasVisibles = range(0, $ultimaPagina);
        }
        $urlPagina = static function ($numero) use ($urlTabla, $consulta, $limite, $escapar) {
            return $escapar($urlTabla.'&'.http_build_query(array('q' => $consulta, 'filas' => $limite, 'pagina' => $numero)));
        };
        ?>
        <nav class="corebyte-tabla-barra-herramientas corebyte-paginacion" aria-label="<?php print $escapar($langs->trans('CorebytePagination')); ?>">
            <?php if ($pagina > 0) { ?>
                <a class="corebyte-accion" rel="first" href="<?php print $urlPagina(0); ?>" aria-label="<?php print $escapar($langs->trans('CorebyteFirstPage')); ?>" title="<?php print $escapar($langs->trans('CorebyteFirstPage')); ?>"><?php print $icono('primera'); ?></a>
                <a class="corebyte-accion" rel="prev" href="<?php print $urlPagina($pagina - 1); ?>" aria-label="<?php print $escapar($langs->trans('CorebytePreviousPage')); ?>"><?php print $icono('anterior'); ?></a>
            <?php } else { ?>
                <span class="corebyte-accion" aria-hidden="true"><?php print $icono('primera'); ?></span>
                <span class="corebyte-accion" aria-hidden="true"><?php print $icono('anterior'); ?></span>
            <?php } ?>
            <?php $anterior = 0; ?>
            <?php foreach ($paginasVisibles as $numero) { ?>
                <?php if ($numero > $anterior + 1) { ?><span aria-hidden="true">…</span><?php } ?>
                <?php $etiquetaPagina = $escapar($langs->trans('CorebytePage', $numero + 1)); ?>
                <?php if ($numero === $pagina) { ?>
                    <span class="corebyte-accion" aria-current="page" aria-label="<?php print $etiquetaPagina; ?>"><?php print $numero + 1; ?></span>
                <?php } else { ?>
                    <a class="corebyte-accion" href="<?php print $urlPagina($numero); ?>" aria-label="<?php print $etiquetaPagina; ?>"><?php print $numero + 1; ?></a>
                <?php } ?>
                <?php $anterior = $numero; ?>
            <?php } ?>
            <?php if ($pagina < $ultimaPagina) { ?>
                <a class="corebyte-accion" rel="next" href="<?php print $urlPagina($pagina + 1); ?>" aria-label="<?php print $escapar($langs->trans('CorebyteNextPage')); ?>"><?php print $icono('siguiente'); ?></a>
                <a class="corebyte-accion" rel="last" href="<?php print $urlPagina($ultimaPagina); ?>" aria-label="<?php print $escapar($langs->trans('CorebyteLastPage')); ?>" title="<?php print $escapar($langs->trans('CorebyteLastPage')); ?>"><?php print $icono('ultima'); ?></a>
            <?php } else { ?>
                <span class="corebyte-accion" aria-hidden="true"><?php print $icono('siguiente'); ?></span>
                <span class="corebyte-accion" aria-hidden="true"><?php print $icono('ultima'); ?></span>
            <?php } ?>
        </nav>
    <?php } ?>
<?php } ?>
</div>
