<?php

define('CSRFCHECK_WITH_TOKEN', 1);
require __DIR__.'/../../main.inc.php';

if (empty($user->id) || empty($user->admin) || !empty($user->socid) || !isModEnabled('corebytegestion')) {
	accessforbidden();
}

$langs->load('corebytegestion@corebytegestion');
$urlPagina = dol_buildpath('/corebytegestion/clientes.php', 1);
if (in_array(GETPOST('modo', 'aZ09'), array('crear', 'ver', 'editar', 'eliminar'), true)) {
	require __DIR__.'/cuenta.php';
	return;
}
$consulta = dol_substr(trim(GETPOST('q', 'alphanohtml')), 0, 120);
$pagina = max(0, min(100000, GETPOSTINT('page')));
$tamanoPagina = 25;
$accion = GETPOST('action', 'aZ09', 2);

if ($_SERVER['REQUEST_METHOD'] === 'POST' && in_array($accion, array('rename', 'suspend', 'reactivate'), true)) {
	$id = GETPOSTINT('id', 2);
	$nombre = trim(GETPOST('name', 'alphanohtml', 2));
	if ($id <= 0 || ($accion === 'rename' && (dol_strlen($nombre) < 2 || dol_strlen($nombre) > 120))) {
		setEventMessages($langs->trans('CorebyteStoreUserInvalid'), null, 'errors');
	} else {
		$db->begin();
		$selected = $db->query('SELECT id FROM users WHERE id = '.((int) $id).' FOR UPDATE');
		$guardado = false;
		if ($selected && $db->num_rows($selected) === 1) {
			$condition = ' WHERE id = '.((int) $id);
			if ($accion === 'rename') {
				$guardado = $db->query("UPDATE users SET name = '".$db->escape($nombre)."'".$condition);
			} else {
				$guardado = $db->query('UPDATE users SET is_active = '.($accion === 'reactivate' ? 1 : 0).$condition);
				if ($guardado && $accion === 'suspend') {
					$guardado = $db->query('DELETE FROM sessions WHERE user_id = '.((int) $id))
						&& $db->query('DELETE FROM password_resets WHERE user_id = '.((int) $id));
				}
			}
		}
		if ($guardado) {
			$db->commit();
			setEventMessages($langs->trans('CorebyteStoreUserSaved'), null, 'mesgs');
		} else {
			$db->rollback();
			setEventMessages($langs->trans('CorebyteStoreUsersUnavailable'), null, 'errors');
		}
	}
	header('Location: '.$urlPagina.'?'.http_build_query(array('q' => $consulta, 'page' => $pagina)), true, 303);
	exit;
}

$sql = 'SELECT id, name, email, created_at, is_active FROM users';
if ($consulta !== '') {
	$like = $db->escape($db->escapeforlike($consulta));
	$sql .= " WHERE name LIKE '%".$like."%' OR email LIKE '%".$like."%'";
}
$sql .= ' ORDER BY id DESC'.$db->plimit($tamanoPagina + 1, $pagina * $tamanoPagina);
$resultado = $db->query($sql);
$cuentas = array();
if ($resultado) {
	while ($cuenta = $db->fetch_object($resultado)) {
		$cuentas[] = $cuenta;
	}
}
$hasNext = count($cuentas) > $tamanoPagina;
if ($hasNext) {
	array_pop($cuentas);
}
$formUrl = dol_escape_htmltag($urlPagina.'?'.http_build_query(array('q' => $consulta, 'page' => $pagina)));
$token = newToken();
$titulo = $langs->trans('CorebyteUsers');
$conf->dol_hide_leftmenu = 1;
llxHeader('', $titulo);
print load_fiche_titre($titulo, '', 'user');
?>
<form action="<?php print dol_escape_htmltag($urlPagina); ?>" method="get" class="marginbottomonly">
	<label for="corebyte-user-busqueda"><?php print $langs->trans('CorebyteStoreUserSearch'); ?></label>
	<input id="corebyte-user-busqueda" name="q" maxlength="120" type="search" value="<?php print dol_escape_htmltag($consulta); ?>">
	<button type="submit" class="button"><?php print $langs->trans('Search'); ?></button>
</form>
<?php if (!$resultado) { ?>
	<p class="error" role="alert"><?php print $langs->trans('CorebyteStoreUsersUnavailable'); ?></p>
<?php } elseif (!$cuentas) { ?>
	<p><?php print $langs->trans('CorebyteStoreUsersEmpty'); ?></p>
<?php } ?>
<?php foreach ($cuentas as $cuenta) { ?>
	<section class="border centpercent padding marginbottomonly">
		<h2><?php print dol_escape_htmltag($cuenta->name); ?></h2>
		<p><a href="<?php print dol_escape_htmltag($urlPagina.'?modo=ver&id='.(int) $cuenta->id); ?>"><?php print $langs->trans('CorebyteView'); ?></a></p>
		<p>
			<?php print dol_escape_htmltag($cuenta->email); ?> ·
			<?php print $langs->trans($cuenta->is_active ? 'CorebyteStoreUserActive' : 'CorebyteStoreUserSuspended'); ?> ·
			<?php print $langs->trans('DateCreation'); ?>: <?php print dol_print_date($db->jdate($cuenta->created_at), 'day'); ?>
		</p>
		<form action="<?php print $formUrl; ?>" method="post">
			<input type="hidden" name="token" value="<?php print dol_escape_htmltag($token); ?>">
			<input type="hidden" name="id" value="<?php print (int) $cuenta->id; ?>">
			<label for="corebyte-user-name-<?php print (int) $cuenta->id; ?>"><?php print $langs->trans('CorebyteStoreUserName'); ?></label>
			<input id="corebyte-user-name-<?php print (int) $cuenta->id; ?>" name="name" minlength="2" maxlength="120"
				value="<?php print dol_escape_htmltag($cuenta->name); ?>" required>
			<button class="button" type="submit" name="action" value="rename"><?php print $langs->trans('Save'); ?></button>
			<button class="button" type="submit" formnovalidate name="action" value="<?php print $cuenta->is_active ? 'suspend' : 'reactivate'; ?>">
				<?php print $langs->trans($cuenta->is_active ? 'CorebyteStoreUserSuspend' : 'CorebyteStoreUserReactivate'); ?>
			</button>
		</form>
	</section>
<?php } ?>
<?php if ($pagina > 0) { ?>
	<a class="button" href="<?php print dol_escape_htmltag($urlPagina.'?'.http_build_query(array('q' => $consulta, 'page' => $pagina - 1))); ?>"><?php print $langs->trans('Previous'); ?></a>
<?php } ?>
<?php if ($hasNext) { ?>
	<a class="button" href="<?php print dol_escape_htmltag($urlPagina.'?'.http_build_query(array('q' => $consulta, 'page' => $pagina + 1))); ?>"><?php print $langs->trans('Next'); ?></a>
<?php } ?>
<?php
llxFooter();
$db->close();
