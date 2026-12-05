<?php
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../config/database.php';

if (current_user()) {redirect(ROLE_HOME[current_user()['role']]); }
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($_SESSION['fails'] ?? 0) >= 5 && time() < ($_SESSION['lock'] ?? 0)) {
    $error = 'Too many attempts. Wait a minute and try again!';
} elseif ($_SERVER['REQUEST_METHOD'] === 'POST'){
    csrf_check();
    $email = trim($_POST['email'] ?? '');
    $pass = (string)($_POST['password'] ?? '');

    $st = $pdo->prepare('SELECT UserID, Fname, Role, password_hash, Account_Status FROM [USER] WHERE Email = ?');
    $st->execute([$email]);
    $u = $st->fetch(PDO::FETCH_ASSOC);

    $ok = false;
    if ($u) {
        if (password_verify($pass, $u['password_hash'])) {
            $ok = true;
        } elseif (hash_equals(strtoupper($u['password_hash']), strtoupper(hash('sha256', $pass)))){
            $ok = true;
            $up = $pdo->prepare('UPDATE [USER] SET password_hash = ? WHERE UserID = ?');
            $up->execute([password_hash($pass, PASSWORD_DEFAULT), $u['UserID']]);
        }
    }
    if($ok && $u['Account_Status'] === 'Active') {
        session_regenerate_id(true);
        $_SESSION['user'] = ['id' => (int)$u['UserID'], 'name' => $u['Fname'], 'role' => $u['Role']];
        redirect(ROLE_HOME[$u['Role']]);
    }
    $error = $ok ? 'This account is inactive.' : 'Invalid email or password.';
    $_SESSION['fails'] = ($_SESSION['fails'] ?? 0) + 1;
    if ($_SESSION['fails'] >= 5) { $_SESSION['lock'] = time() + 60; $_SESSION['fails'] = 5; }
}

$pageTitle = 'Sign In'; $bare = true;
require __DIR__ . '/../includes/header.php';
?>

<div class = "auth">
    <div class = "bubble rise"></div>
    <form method = "post" class = "glass tilt rise" style = "--d:.2s">
        <?= csrf_field() ?>
        <small>WELCOME BACK!</small><h1>Sign in to your orbit</h1>
        <?php if ($error): ?><div class="alert error"><?=h($error) ?></div><?php endif; ?>
        <label>Email</label><input type = "email" name = "email" required value = "<?= h($_POST['email'] ?? '') ?>">
        <label>Password</label><input type = "password" name = "password" required>
        <button type = "submit" style = "width: 100%">LOGIN -> </button>
        <p style = "text-align:center">No account? <a href = "/public/register.php"><b>Create one!</b></a></p>
    </form>
</div>
<?php require __DIR__ . '/../includes/footer.php'; ?>
