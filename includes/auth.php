<?php //Member 01: Teesha Udari
require_once __DIR__.'/functions.php';
require_once __DIR__.'/../config/database.php';

function login_user(string $email, string $password): bool {
    $u = one('SELECT UserID, Fname, Lname,Email,Role,password_hash, Account_Status FROM [USER] WHERE Email =?', [$email]);
    if(!$u || $u['Account_Status'] !== 'Active') return false;
    $hash= (string)$u ['password_hash'];
    $ok = password_verify($password, $hash);
    if(!$ok && preg_match('/^[A-Fa-f0-9]{64}$/', $hash) && hash_equals(strtoupper($hash), strtoupper(hash('sha256', $password)))) {
        $ok = true; run('UPDATE [USER] SET password_hash =? WHERE UserID = ?', [password_hash($password, PASSWORD_DEFAULT), $u['UserID']]);
    }
    if(!$ok) return false;
    session_regenerate_id(true);
    $_SESSION['user'] = ['id' => (int)$u['UserID'], 'name' => $u['Fname'].' '.$u['Lname'], 'role' => $u['Role'], 'email' => $u['Email']];
    return true;
}
