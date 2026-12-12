<?php

if (PHP_SAPI !== 'cli') exit(1);
require getenv('DOLIBARR_ROOT').'/master.inc.php';
require_once DOL_DOCUMENT_ROOT.'/product/class/product.class.php';
require_once __DIR__.'/../scripts/existencias-pedido.php';

$user = new User($db);
if ($user->fetch(0, getenv('DOLIBARR_ORDER_USER')) <= 0) exit(1);
$user->getrights();
if (!$db->query('SET TRANSACTION ISOLATION LEVEL READ COMMITTED') || !$db->begin()) exit(1);
try {
	$tabla = MAIN_DB_PREFIX.'product_stock';
	$consulta = $db->query("SELECT s.fk_product FROM $tabla s JOIN ".MAIN_DB_PREFIX."entrepot e
		ON e.rowid=s.fk_entrepot WHERE e.statut=1 AND s.reel>=1 LIMIT 1 FOR UPDATE");
	$id = (int) ($db->fetch_object($consulta)->fk_product ?? 0);
	if (!$id) throw new RuntimeException('Falta un producto con existencias.');
	$saldo = static function () use ($db, $tabla, $id) {
		return (int) $db->fetch_object($db->query("SELECT SUM(reel) AS total FROM $tabla WHERE fk_product=$id"))->total;
	};
	$antes = $saldo();
	$unidad = ['id' => $id, 'cantidad' => 1];
	descontarExistenciasPedido($db, $user, 0, [$unidad]);
	if ($saldo() !== $antes - 1) throw new RuntimeException('Descuento incorrecto.');
	try {
		descontarExistenciasPedido($db, $user, 0, [['id' => $id, 'cantidad' => $antes]]);
		throw new RuntimeException('Se permitió una sobreventa.');
	} catch (ExistenciasInsuficientes $error) {
		if ($saldo() !== $antes - 1) throw new RuntimeException('Cambió el saldo al rechazar la compra.');
	}
} finally {
	while ($db->transaction_opened > 0) $db->rollback();
}
if ($saldo() !== $antes) throw new RuntimeException('No se restauró el saldo.');
echo "Descuento, rechazo de sobreventa y reversión correctos.\n";
