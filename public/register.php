<?php
require_once __DIR__ . '/../includes/auth.php';
require_once __DIR__ . '/../config/database.php';

if (current_user()) { redirect(ROLE_HOME[current_user()['role']]); }
$errors = [];
$f = ['fname' => '', 'lname' => '', 'email' => '', 'country' => '', 'role' => 'Client', 'rate' => ''];

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();
    foreach ($f as $k => $_) { $f[$k] = trim($_POST[$k] ?? ''); }
    $pass = (string)($_POST['password'] ?? '');

    if ($f['fname'] === '' || $f['lname'] === '' || $f['country'] === '') $errors[] = 'Please fill in all fields.';
    if (!filter_var($f['email'], FILTER_VALIDATE_EMAIL)) $errors[] = 'Enter a valid email address.';
    if (strlen($pass) < 8) $errors[] = 'Password must be at least 8 characters.';
    if (!in_array($f['role'], ['Client', 'Freelancer'], true)) $errors[] = 'Choose Client or Freelancer.';
    if ($f['role'] === 'Freelancer' && (!is_numeric($f['rate']) || (float)$f['rate'] <= 0)) $errors[] = 'Enter your hourly rate.';

    if (!$errors) {
        $st = $pdo->prepare('SELECT 1 FROM [USER] WHERE Email = ?');
        $st->execute([$f['email']]);
        if ($st->fetchColumn()) $errors[] = 'That email is already registered.';
    }

    if (!$errors) {
        try {
            $pdo->beginTransaction();
            $pdo->prepare('INSERT INTO [USER] (Fname, Lname, Email, country, password_hash, Role) VALUES (?,?,?,?,?,?)') -> execute
                  ([$f['fname'], $f['lname'], $f['email'], $f['country'], password_hash($pass, PASSWORD_DEFAULT), $f['role']]);
            $id = (int)$pdo->lastInsertId();

            if ($f['role'] === 'Client') {
                $pdo->prepare("INSERT INTO CLIENT (UserID, organization_name, client_type) VALUES (?, NULL, 'Individual')") -> execute([$id]);
            } else {
                $pdo-> prepare('INSERT INTO FREELANCER (UserID, Bio, hourly_rate, experience_years) VALUES (?, NULL, ?, 0)') -> execute
                       ([$id, (float)$f['rate']]);
            }
            $pdo->commit();
            flash('Account created! Please sign in.');
            redirect('/public/login.php');
        } catch (PDOException $e) {
            if ($pdo->inTransaction()) $pdo->rollBack();
            $errors[] = 'Could not create the account. Please try again.';
        }
    }
}

$pageTitle = 'Create Account'; $bare = true;
require __DIR__ . '/../includes/header.php';
?>

<div class = "auth">
    <form method = "post" class = "glass tilt rise">
        <?= csrf_field() ?>
        <small>JOIN THE PLATFORM</small><h1>Create your account</h1>
        <?php foreach ($errors as $e): ?> <div class = "alert error"> <?= h($e) ?></div> <?php endforeach; ?>
        <label>First name</label><input name = "fname" required value = "<?= h($f['fname']) ?>">
        <label>Last name</label><input name = "lname" required value = "<?= h($f['lname']) ?>">
        <label>Email</label><input type = "email" name = "email" required value = "<?= h($f['email']) ?>">
        <label>Country</label><input name = "country" required value = "<?= h($f['country']) ?>">
        <label>Password (Min 8)</label><input type = "password" name = "password" required>
        <label>I am a</label>
        <select name = "role" id = "role">
            <option <?= $f['role'] === 'Client' ? 'selected' : '' ?>>Client</option>
            <option <?= $f['role'] === 'Freelancer' ? 'selected' : '' ?>>Freelancer</option>
        </select>
        <div id = "rate" style = "display:none">
            <label>Hourly rate (LKR)</label><input type = "number" step = "0.01" min = "1" name = "rate" value = "<?= h($f['rate']) ?>">
        </div>
        <button type = "submit" style = "width:100%">SIGN UP -> </button>
        <p style = "text-align:center">Already registeres? <a href = "/public/login.php"><b>Sign in</b></a></p>
    </form>
    <div class = "bubble rise" style = "--d:.3s"></div>
</div>

<script> var r = document.getElementById('role'), b = document.getElementById('rate'); function t() {b.style.display = r.value === 'Freelancer' ? 'block' : 'none'}r.onchange=t; t();</script>
<?php require __DIR__ . '/../includes/footer.php'; ?>