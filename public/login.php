<?php //Member 02: Adithi Arundi
require_once __DIR__.'/../includes/auth.php';
if(current_user()) redirect(role_home(current_role()));
$error='';

if($_SERVER['REQUEST_METHOD']==='POST') {
    csrf_check();
    $email=trim($_POST['email']??''); 
    $password=(string)($_POST['password']??'');
    if(login_user($email,$password)) redirect(role_home(current_role()));
    $error='Invalid credentials or inactive account.';
}
?>

<html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <meta name="theme-color" content="#111621">
        <title>Sign in · AI Freelancing Platform</title>
        <link rel="stylesheet" href="css/style.css">
    </head>
    
    <body>
        <div class="auth-shell">
            <aside class="auth-brand">
                <a class="brand-mark" href="index.php" style="color:white">
                    <span class="brand-symbol">AI</span> AI Freelancing Platform</a>
                    <div>
                        <span class="eyebrow">WELCOME BACK</span>
                        <h1>Your next<br>breakthrough<br>starts here.</h1>
                        <p>Sign in to continue building, collaborating and bringing AI-powered ideas to life.</p>
                    </div>
                    <small>Intelligence in motion.</small>
            </aside>
            <section class="auth-card">
                <h1>Welcome back</h1>
                <p>Sign in to access your role-specific workspace.</p>
                <?php if($error) echo '<div class="error-list">'.h($error).'</div>'; ?>
                <form method="post"><?=csrf_field()?>
                    <label>Email address
                        <input type="email" name="email" autocomplete="username" required>
                    </label>
                    <label>Password
                        <input type="password" name="password" autocomplete="current-password" required>
                    </label>
                    <button type="submit">Sign in&nbsp; ↗</button>
                </form>
                <p>New to the platform? 
                    <a href="register.php">Create an account</a>
                </p>
                <p>
                    <a href="index.php">← Back to home</a>
                </p>
            </section>
        </div>

        <script src="js/script.js" defer></script>
    </body>
</html>
