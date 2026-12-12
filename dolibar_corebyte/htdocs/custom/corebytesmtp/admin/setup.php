<?php

define('CSRFCHECK_WITH_TOKEN', 1);
require __DIR__.'/../../../main.inc.php';
require_once DOL_DOCUMENT_ROOT.'/core/lib/admin.lib.php';

if (empty($user->admin) || !isModEnabled('corebytesmtp')) {
	accessforbidden();
}

$langs->loadLangs(array('admin', 'corebytesmtp@corebytesmtp'));

$urlPagina = dol_buildpath('/corebytesmtp/admin/setup.php', 1);
$servidor = getDolGlobalString('MAIN_MAIL_SMTP_SERVER');
$puerto = getDolGlobalInt('MAIN_MAIL_SMTP_PORT', 587);
$nombreUsuario = getDolGlobalString('MAIN_MAIL_SMTPS_ID');
$remitente = getDolGlobalString('MAIN_MAIL_EMAIL_FROM');
$seguridad = 'starttls';
if ($servidor !== '') {
	$seguridad = getDolGlobalInt('MAIN_MAIL_EMAIL_TLS') ? 'tls' : (getDolGlobalInt('MAIN_MAIL_EMAIL_STARTTLS') ? 'starttls' : 'none');
}
$hasPassword = getDolGlobalString('MAIN_MAIL_SMTPS_PW') !== '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && GETPOST('action', 'aZ09') === 'save') {
	$previousRelay = array($servidor, $puerto, $seguridad, $nombreUsuario);
	$servidor = trim(GETPOST('server', 'alphanohtml'));
	$puerto = filter_var(GETPOST('port', 'nohtml'), FILTER_VALIDATE_INT, array('options' => array('min_range' => 1, 'max_range' => 65535)));
	$seguridad = GETPOST('security', 'aZ09');
	$nombreUsuario = trim(GETPOST('username', 'alphanohtml'));
	$contrasena = GETPOST('smtp_password', 'password');
	$remitente = trim(GETPOST('sender', 'alphanohtml'));
	$errores = array();

	if (strcasecmp($servidor, 'smtp.gmail.com') === 0) {
		if (preg_match('/@gmial\.com$/iD', $nombreUsuario) || preg_match('/@gmial\.com$/iD', $remitente)) {
			$errores[] = $langs->trans('CorebyteSmtpGmailDomain');
		}
		if ($contrasena !== '') {
			$contrasena = preg_replace('/\s+/u', '', $contrasena);
			if (!is_string($contrasena) || !preg_match('/^[a-zA-Z0-9]{16}$/D', $contrasena)) {
				$errores[] = $langs->trans('CorebyteSmtpGmailPassword');
			}
		}
	}

	if (!filter_var($servidor, FILTER_VALIDATE_IP, FILTER_FLAG_IPV4) &&
		($servidor === '' || !filter_var($servidor, FILTER_VALIDATE_DOMAIN, FILTER_FLAG_HOSTNAME))) {
		$errores[] = $langs->trans('CorebyteSmtpInvalidHost');
	}
	if ($puerto === false) {
		$errores[] = $langs->trans('CorebyteSmtpInvalidPort');
	}
	if (!in_array($seguridad, array('starttls', 'tls', 'none'), true)) {
		$errores[] = $langs->trans('CorebyteSmtpInvalidSecurity');
	} elseif ($seguridad === 'none' && $nombreUsuario !== '') {
		$errores[] = $langs->trans('CorebyteSmtpRequireEncryption');
	}
	if (!isValidEmail($remitente)) {
		$errores[] = $langs->trans('ErrorBadEMail', $remitente);
	}
	if ($nombreUsuario !== '' && $contrasena === '' &&
		(!$hasPassword || $previousRelay !== array($servidor, $puerto, $seguridad, $nombreUsuario))) {
		$errores[] = $langs->trans('CorebyteSmtpRequirePassword');
	}
	if ($nombreUsuario === '' && $contrasena !== '') {
		$errores[] = $langs->trans('CorebyteSmtpRequireUsername');
	}

	if (!$errores) {
		$settings = array(
			'MAIN_MAIL_SENDMODE' => 'smtps',
			'MAIN_MAIL_SMTP_SERVER' => $servidor,
			'MAIN_MAIL_SMTP_PORT' => $puerto,
			'MAIN_MAIL_EMAIL_TLS' => $seguridad === 'tls' ? 1 : 0,
			'MAIN_MAIL_EMAIL_STARTTLS' => $seguridad === 'starttls' ? 1 : 0,
			'MAIN_MAIL_EMAIL_SMTP_ALLOW_SELF_SIGNED' => 0,
			'MAIN_MAIL_EMAIL_FROM' => $remitente,
			'MAIN_MAIL_SMTPS_ID' => $nombreUsuario,
			'MAIN_MAIL_SMTPS_AUTH_TYPE' => $nombreUsuario === '' ? '' : 'LOGIN',
		);
		if ($nombreUsuario === '' || $contrasena !== '') {
			$settings['MAIN_MAIL_SMTPS_PW'] = $nombreUsuario === '' ? '' : $contrasena;
		}

		$db->begin();
		foreach ($settings as $clave => $valor) {
			if (dolibarr_set_const($db, $clave, $valor, 'chaine', 0, '', $conf->entity) <= 0) {
				$errores[] = $langs->trans('CorebyteSmtpSaveFailed');
				break;
			}
		}
		if (!$errores) {
			$db->commit();
			setEventMessages($langs->trans('SetupSaved'), null, 'mesgs');
			header('Location: '.$urlPagina);
			exit;
		}
		$db->rollback();
	}

	setEventMessages(null, $errores, 'errors');
}

$titulo = $langs->trans('CorebyteSmtpTitle');
llxHeader('', $titulo);
$linkBack = '<a href="'.DOL_URL_ROOT.'/admin/modules.php?restore_lastsearch_values=1">'.$langs->trans('BackToModuleList').'</a>';
print load_fiche_titre($titulo, $linkBack, 'email');
print '<p>'.$langs->trans('CorebyteSmtpDescription').'</p>';
if (getDolGlobalInt('MAIN_DISABLE_ALL_MAILS')) {
	print '<div class="warning">'.$langs->trans('CorebyteSmtpDisabledNotice').'</div>';
}
?>
<form method="post" action="<?php echo dol_escape_htmltag($urlPagina); ?>">
	<input type="hidden" name="token" value="<?php echo dol_escape_htmltag(newToken()); ?>">
	<input type="hidden" name="action" value="save">
	<table class="noborder centpercent">
		<tr class="liste_titre">
			<th><?php echo $langs->trans('Parameter'); ?></th>
			<th><?php echo $langs->trans('Value'); ?></th>
		</tr>
		<tr class="oddeven">
			<td><label for="server"><?php echo $langs->trans('CorebyteSmtpHost'); ?></label></td>
			<td><input class="minwidth250" name="server" id="server" maxlength="253" placeholder="smtp.example.com" required value="<?php echo dol_escape_htmltag($servidor); ?>"></td>
		</tr>
		<tr class="oddeven">
			<td><label for="port"><?php echo $langs->trans('CorebyteSmtpPort'); ?></label></td>
			<td><input type="number" name="port" id="port" min="1" max="65535" required value="<?php echo $puerto === false ? '' : (int) $puerto; ?>"></td>
		</tr>
		<tr class="oddeven">
			<td><label for="security"><?php echo $langs->trans('CorebyteSmtpSecurity'); ?></label></td>
			<td>
				<select name="security" id="security">
					<?php foreach (array('starttls' => 'CorebyteSmtpStarttls', 'tls' => 'CorebyteSmtpTls', 'none' => 'CorebyteSmtpNone') as $valor => $label) { ?>
						<option value="<?php echo $valor; ?>"<?php echo $valor === $seguridad ? ' selected' : ''; ?>><?php echo $langs->trans($label); ?></option>
					<?php } ?>
				</select>
			</td>
		</tr>
		<tr class="oddeven">
			<td><label for="username"><?php echo $langs->trans('CorebyteSmtpUsername'); ?></label></td>
			<td><input class="minwidth250" name="username" id="username" autocomplete="off" value="<?php echo dol_escape_htmltag($nombreUsuario); ?>"></td>
		</tr>
		<tr class="oddeven">
			<td><label for="smtp_password"><?php echo $langs->trans('Password'); ?></label></td>
			<td>
				<input class="minwidth250" type="password" name="smtp_password" id="smtp_password" autocomplete="new-password">
				<?php if ($hasPassword) { ?>
					<span class="opacitymedium"><?php echo $langs->trans('CorebyteSmtpKeepPassword'); ?></span>
				<?php } ?>
			</td>
		</tr>
		<tr class="oddeven">
			<td><label for="sender"><?php echo $langs->trans('CorebyteSmtpSender'); ?></label></td>
			<td><input class="minwidth250" type="email" name="sender" id="sender" required value="<?php echo dol_escape_htmltag($remitente); ?>"></td>
		</tr>
	</table>
	<div class="center">
		<button type="submit" class="button button-save"><?php echo $langs->trans('Save'); ?></button>
		<a class="butAction" href="<?php echo DOL_URL_ROOT; ?>/admin/mails.php"><?php echo $langs->trans('CorebyteSmtpTestPage'); ?></a>
	</div>
</form>
<?php
llxFooter();
$db->close();
