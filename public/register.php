<?php //Member 03: Mewni Kulathunga
require_once __DIR__.'/../includes/auth.php';
if(current_user()) redirect(role_home(current_role()));
$errors=[]; $old=[];
if($_SERVER['REQUEST_METHOD']==='POST') {
    csrf_check();
    foreach(['fname','lname','email','country','role','phone','bio','hourly_rate','experience_years','organization_name','client_type'] as $k) $old[$k]=trim($_POST[$k]??'');
    $password=(string)($_POST['password']??'');
    if($old['fname']===''||$old['lname']===''||$old['country']==='') $errors[]='First name, last name and country are required.';
    if(!filter_var($old['email'],FILTER_VALIDATE_EMAIL)) $errors[]='Enter a valid email address.';
    if(strlen($password)<8) $errors[]='Password must contain at least 8 characters.';
    if(!in_array($old['role'],['Client','Freelancer'],true)) $errors[]='Public registration is available for Clients and Freelancers only.';
    if($old['phone']!=='' && !preg_match('/^[0-9+]{9,13}$/',$old['phone'])) $errors[]='Phone number must contain 9–13 digits or +.';
    if($old['role']==='Freelancer' && (!is_numeric($old['hourly_rate']) || (float)$old['hourly_rate']<=0)) $errors[]='A positive hourly rate is required.';
    if($old['role']==='Client' && !in_array($old['client_type'],['Individual','Organization'],true)) $errors[]='Choose a valid client type.';
    if($old['role']==='Client' && $old['client_type']==='Organization' && $old['organization_name']==='') $errors[]='Organization name is required.';
    if(!$errors && one('SELECT UserID FROM [USER] WHERE Email=?',[$old['email']])) $errors[]='This email is already registered.';
    if(!$errors) {
        try {
            db()->beginTransaction();
            run('INSERT INTO [USER](Fname,Lname,Email,country,password_hash,Role,Account_Status) VALUES(?,?,?,?,?,?,?)',[$old['fname'],$old['lname'],$old['email'],$old['country'],password_hash($password,PASSWORD_DEFAULT),$old['role'],'Active']);
            $id=(int)db()->query('SELECT CAST(SCOPE_IDENTITY() AS INT)')->fetchColumn();
            if($old['role']==='Freelancer') run('INSERT INTO FREELANCER(UserID,Bio,hourly_rate,experience_years) VALUES(?,?,?,?)',[$id,$old['bio']?:null,(float)$old['hourly_rate'],max(0,min(50,(int)$old['experience_years']))]);
            else run('INSERT INTO CLIENT(UserID,organization_name,client_type) VALUES(?,?,?)',[$id,$old['client_type']==='Organization'?$old['organization_name']:null,$old['client_type']]);
            if($old['phone']!=='') run('INSERT INTO USER_PHONE(UserID,phone) VALUES(?,?)',[$id,$old['phone']]);
            db()->commit(); flash('Account created. Sign in to continue.'); redirect('login.php');
        } catch(Throwable $e) { if(db()->inTransaction()) db()->rollBack(); $errors[]='Registration failed: '.$e->getMessage(); }
    }
}
?><!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#111621"><title>Create account · AI Freelancing Platform</title><link rel="stylesheet" href="css/style.css"></head><body>
<div class="auth-shell"><aside class="auth-brand"><a class="brand-mark" href="index.php" style="color:white"><span class="brand-symbol">AI</span> AI Freelancing Platform</a><div><span class="eyebrow">JOIN THE NETWORK</span><h1>Make your<br>next move<br>intelligent.</h1><p>Build your profile, discover meaningful collaborations and turn AI expertise into real-world impact.</p></div><small>One platform. Many possibilities.</small></aside>
<section class="auth-card"><h1>Create your account</h1><p>Choose how you want to participate in the platform.</p>
<?php if($errors): ?><div class="error-list"><?php foreach($errors as $e) echo '<p>'.h($e).'</p>'; ?></div><?php endif; ?>
<form method="post"><?=csrf_field()?><div class="form-grid">
<?php foreach(['fname'=>'First name','lname'=>'Last name','email'=>'Email address','country'=>'Country','phone'=>'Phone (optional)'] as $n=>$l): ?><label><?=h($l)?><input name="<?=h($n)?>" value="<?=h($old[$n]??'')?>" <?= $n==='email'?'type="email" autocomplete="email"':'' ?> <?=in_array($n,['fname','lname','email','country'],true)?'required':''?>></label><?php endforeach; ?>
<label>Password<input type="password" name="password" required minlength="8" autocomplete="new-password"></label>
<label>Your role<select name="role" id="registerRole"><option value="Client" <?=($old['role']??'Client')==='Client'?'selected':''?>>Client / Organization</option><option value="Freelancer" <?=($old['role']??'')==='Freelancer'?'selected':''?>>Freelancer</option></select></label>
</div>
<div class="role-fields" data-role-fields="Client"><h3>Client profile</h3><label>Client type<select name="client_type" id="clientType"><option value="Individual">Individual</option><option value="Organization">Organization</option></select></label><label>Organization name<input name="organization_name" value="<?=h($old['organization_name']??'')?>"></label></div>
<div class="role-fields" data-role-fields="Freelancer"><h3>Freelancer profile</h3><label>Professional bio<textarea name="bio"><?=h($old['bio']??'')?></textarea></label><div class="form-grid"><label>Hourly rate (LKR)<input type="number" min="1" step=".01" name="hourly_rate" value="<?=h($old['hourly_rate']??'')?>"></label><label>Experience years<input type="number" min="0" max="50" name="experience_years" value="<?=h($old['experience_years']??'0')?>"></label></div></div>
<button type="submit">Create account&nbsp; ↗</button></form><p>Already registered? <a href="login.php">Sign in</a></p><p><a href="index.php">← Back to home</a></p></section></div>
<script src="js/script.js" defer></script></body></html>
