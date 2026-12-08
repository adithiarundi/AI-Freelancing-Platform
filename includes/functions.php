<?php //Member 02: Adithi Arundi
declare(strict_types=1);
if (session_status() !== PHP_SESSION_ACTIVE) { session_start(); }


function h($v): string { return htmlspecialchars((string)$v, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8'); }
function redirect(string $url): never { header('Location: '.$url); exit; }
function flash(string $message, string $type='success'): void { $_SESSION['flash']=['message'=>$message,'type'=>$type]; }
function get_flash(): ?array { $v=$_SESSION['flash']??null; unset($_SESSION['flash']); return $v; }
function csrf_token(): string { if(empty($_SESSION['csrf'])) $_SESSION['csrf']=bin2hex(random_bytes(32)); return $_SESSION['csrf']; }
function csrf_field(): string { return '<input type="hidden" name="csrf" value="'.h(csrf_token()).'">'; }
function csrf_check(): void {
    if (!isset($_POST['csrf'],$_SESSION['csrf']) || !hash_equals($_SESSION['csrf'],(string)$_POST['csrf'])) {
        http_response_code(403); exit('Invalid or expired form token. Refresh and try again.');
    }
}
function current_user(): ?array { return isset($_SESSION['user']) && is_array($_SESSION['user']) ? $_SESSION['user'] : null; }
function current_role(): string { return (string)(current_user()['role']??''); }
function user_id(): int { return (int)(current_user()['id']??0); }
function require_login(): void { if(!current_user()) redirect('../public/login.php'); }
function require_roles(array $roles): void {
    require_login();
    if(!in_array(current_role(),$roles,true)) { http_response_code(403); exit('403 Forbidden: your role is not permitted to perform this action.'); }
}
function db(): PDO { global $pdo; if(!$pdo instanceof PDO) throw new RuntimeException('Database connection is unavailable.'); return $pdo; }
function one(string $sql,array $params=[]): ?array { $s=db()->prepare($sql); $s->execute($params); $r=$s->fetch(PDO::FETCH_ASSOC); return $r?:null; }
function all(string $sql,array $params=[]): array { $s=db()->prepare($sql); $s->execute($params); return $s->fetchAll(PDO::FETCH_ASSOC); }
function run(string $sql,array $params=[]): int { $s=db()->prepare($sql); $s->execute($params); return $s->rowCount(); }
function client_owns_project(int $projectId): bool {
    if(current_role()==='Admin') return true;
    return (bool)one('SELECT projectID FROM PROJECT WHERE projectID=? AND clientID=?',[$projectId,user_id()]);
}
function freelancer_owns_assignment(int $assignmentId): bool {
    return (bool)one('SELECT a.assignmentID FROM ASSIGNMENT a JOIN PROPOSAL p ON p.proposalID=a.proposalID WHERE a.assignmentID=? AND p.UserID=?',[$assignmentId,user_id()]);
}
function project_visible_sql(): array {
    return match(current_role()) {
        'Client'=>['p.clientID=?',[user_id()]],
        'Freelancer'=>["(p.status='Open' OR EXISTS (SELECT 1 FROM PROPOSAL pr WHERE pr.projectID=p.projectID AND pr.UserID=?))",[user_id()]],
        default=>['1=1',[]]
    };
}
function page_start(string $title): void {
    $flash=get_flash();
    echo '<html lang="en">
    <head>
    <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><meta name="theme-color" content="#111621">
    <title>'.h($title).' · AI Freelancing Platform</title>
    <link rel="stylesheet" href="../public/css/style.css"></head>
    <body class="app-page">';
    echo '<header>
    <a href="../interfaces/'.strtolower(current_role()).'/dashboard.php">AI Freelancing Platform</a> | Signed in: '.h(current_user()['name']??'').' ('.h(current_role()).') | 
    <a href="../public/logout.php">Sign out</a></header><nav>';
    $links=['Dashboard'=>'../interfaces/'.strtolower(current_role()).'/dashboard.php','Profile'=>'profile.php','Projects'=>'projects.php'];
    if(in_array(current_role(),['Freelancer','Client','Admin'],true)) $links['Proposals']='proposals.php';
    if(in_array(current_role(),['Freelancer','Client','Admin','Manager'],true)) $links['Assignments']='assignments.php';
    if(in_array(current_role(),['Freelancer','Client','Admin','Manager'],true)) $links['Payments']='payments.php';
    if(in_array(current_role(),['Freelancer','Client','Admin','Manager'],true)) $links['Reviews']='reviews.php';
    if(in_array(current_role(),['Freelancer','Client','Admin'],true)) $links['Complaints']='complaints.php';
    if(current_role()==='Admin') {$links['Users']='users.php';$links['Skills']='skills.php';$links['Services']='services.php';} 
    elseif(current_role()==='Manager') {$links['Skills']='skills.php';$links['Services']='services.php';}
    if(in_array(current_role(),['Admin','Manager'],true)) $links['Reports']='reports.php';
    foreach($links as $label=>$url) echo '<a href="'.h($url).'">'.h($label).'</a> | ';
    echo '</nav>
    <main class="page-content">
    <h1>'.h($title).'</h1>';
    if($flash) echo '<p><strong>'.h(strtoupper($flash['type'])).':</strong> '.h($flash['message']).'</p>';
}
function page_end(): void { echo '</main>
<script src="../public/js/script.js" defer></script></body></html>'; }
function field(string $label,string $name,string $value='',string $type='text',array $attrs=[]): void {
    echo '<label>'.h($label).'<br><input type="'.h($type).'" name="'.h($name).'" value="'.h($value).'"';
    foreach($attrs as $k=>$v) echo ' '.h($k).'="'.h($v).'"';
    echo '></label><br>';
}
function post_only(): void { if($_SERVER['REQUEST_METHOD']!=='POST') {http_response_code(405);exit('Method not allowed');} csrf_check(); }
function role_home(string $role): string {
    return match($role) {'Freelancer'=>'../interfaces/freelancer/dashboard.php','Client'=>'../interfaces/client/dashboard.php',
    'Admin'=>'../interfaces/admin/dashboard.php','Manager'=>'../interfaces/manager/dashboard.php',default=>'index.php'};
}

