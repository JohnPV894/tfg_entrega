<?php

require_once DOL_DOCUMENT_ROOT.'/product/stock/class/mouvementstock.class.php';

class ExistenciasInsuficientes extends RuntimeException {}

function descontarExistenciasPedido($db, $user, int $pedidoId, array $lineas): void
{
	// Todos los pedidos toman los bloqueos en el mismo orden hasta confirmar la transacción.
	$cantidades = [];
	foreach ($lineas as $linea) {
		$id = (int) $linea['id'];
		if ($id <= 0 || !is_int($linea['cantidad']) || $linea['cantidad'] <= 0) {
			throw new RuntimeException('Producto o cantidad inválida.');
		}
		$cantidades[$id] = ($cantidades[$id] ?? 0) + $linea['cantidad'];
	}
	ksort($cantidades, SORT_NUMERIC);
	$salidas = [];
	foreach ($cantidades as $id => $cantidad) {
		$consulta = $db->query('SELECT s.fk_entrepot, s.reel FROM '.MAIN_DB_PREFIX.'product_stock s
			INNER JOIN '.MAIN_DB_PREFIX.'entrepot e ON e.rowid = s.fk_entrepot
			WHERE s.fk_product = '.$id.' AND e.statut = 1 AND e.entity IN ('.getEntity('stock').')
			ORDER BY s.fk_entrepot FOR UPDATE');
		if (!$consulta) {
			throw new RuntimeException('No se pudieron consultar las existencias.');
		}
		$total = 0;
		$pendiente = $cantidad;
		while ($fila = $db->fetch_object($consulta)) {
			$total += (float) $fila->reel;
			$unidades = min($pendiente, (int) $fila->reel);
			if ($unidades > 0) {
				$salidas[] = [$id, (int) $fila->fk_entrepot, $unidades];
				$pendiente -= $unidades;
			}
		}
		if ($pendiente > 0 || $total < $cantidad) {
			throw new ExistenciasInsuficientes('Stock insuficiente.');
		}
	}
	foreach ($salidas as [$id, $almacen, $unidades]) {
		$movimiento = new MouvementStock($db);
		if ($movimiento->livraison($user, $id, $almacen, $unidades, 0, 'Venta BitUno #'.$pedidoId) <= 0) {
			throw new RuntimeException('No se pudo descontar el stock del pedido.');
		}
	}
}
