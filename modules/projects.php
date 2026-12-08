<?php //Member 04: Chavini Dinisha
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin','Manager']); 
require_once __DIR__.'/../config/database.php';
$role=current_role(); $errors=[];
if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); require_roles(['Client']);
    $action=$_POST['action']??'';
    try {
        if($action==='save') {
            $pid=(int)($_POST['project_id']??0); $title=trim($_POST['title']??''); $desc=trim($_POST['description']??'');
            $deadline=$_POST['deadline']??''; $budget=(float)($_POST['budget']??0);
            if($title===''||$desc===''||$budget<=0||!preg_match('/^\d{4}-\d{2}-\d{2}$/',$deadline)||$deadline<date('Y-m-d')) throw new 
            RuntimeException('Enter a title, description, positive budget and valid future deadline.');
            db()->beginTransaction();
            if($pid) {
                if(!client_owns_project($pid)) throw new RuntimeException('You can only edit your own projects.');
                $p=one('SELECT status FROM PROJECT WHERE projectID=?',[$pid]); if(!$p||$p['status']!=='Open') throw new 
                RuntimeException('Only open projects can be edited.');
                run('UPDATE PROJECT SET title=?,description=?,deadline=?,budget=? WHERE projectID=? AND clientID=? 
                AND status=?',[$title,$desc,$deadline,$budget,$pid,user_id(),'Open']);
            } else {
                run('INSERT INTO PROJECT(clientID,title,description,postDate,deadline,budget,status) VALUES(?,?,?,?,?,?,?)',
                [user_id(),$title,$desc,date('Y-m-d'),$deadline,$budget,'Open']);
                $pid=(int)db()->query('SELECT CAST(SCOPE_IDENTITY() AS INT)')->fetchColumn();
            }
            run('DELETE FROM PROJECT_AISKILL WHERE projectID=?',[$pid]); run('DELETE FROM PROJECT_REQUIREMENT WHERE projectID=?',[$pid]);
            foreach(array_unique(array_map('intval',$_POST['skills']??[])) as $sid) if(one('SELECT skillID FROM AISKILL WHERE skillID=?',[$sid])) 
            run('INSERT INTO PROJECT_AISKILL(skillID,projectID) VALUES(?,?)',[$sid,$pid]);
            foreach(array_filter(array_map('trim',$_POST['requirements']??[])) as $req) run('INSERT INTO PROJECT_REQUIREMENT(projectID,description) 
            VALUES(?,?)',[$pid,$req]);
            db()->commit(); 
            flash('Project saved successfully.'); 
            redirect('projects.php');
        } elseif($action==='delete') {
            $pid=(int)($_POST['project_id']??0); if(!client_owns_project($pid)) throw new RuntimeException('You cannot delete this project.');
            $p=one('SELECT status FROM PROJECT WHERE projectID=?',[$pid]); if(!$p||$p['status']!=='Open') throw new 
            RuntimeException('Only open projects can be deleted.');
            if(one('SELECT TOP 1 proposalID FROM PROPOSAL WHERE projectID=?',[$pid])) throw new 
            RuntimeException('A project with submitted proposals cannot be deleted. Cancel it instead.');
            db()->beginTransaction(); 
            run('DELETE FROM PROJECT_AISKILL WHERE projectID=?',[$pid]); 
            run('DELETE FROM PROJECT_REQUIREMENT WHERE projectID=?',[$pid]); 
            run('DELETE FROM PROJECT WHERE projectID=? AND clientID=?',[$pid,user_id()]); db()->commit(); flash('Project deleted.');
        }
    } catch(Throwable $e) { 
        if(db()->inTransaction())db()->rollBack(); flash($e->getMessage(),'error'); }
    redirect('projects.php');
}
$edit=null; 
if(isset($_GET['edit'])&&in_array($role,['Client','Admin'],true)) { 
    $edit=one('SELECT * FROM PROJECT WHERE projectID=?',[(int)$_GET['edit']]); if($edit && $role==='Client' && (int)$edit['clientID']!==user_id()) 
    $edit=null; }
page_start('Projects');
if($role==='Client') {
    echo '<h2>'.($edit?'Edit project':'Post a project').'</h2><form method="post">'.csrf_field().'<input type="hidden" name="action" value="save">
    <input type="hidden" name="project_id" value="'.(int)($edit['projectID']??0).'">';
    field('Project title','title',$edit['title']??''); 
    echo '<label>Description<br><textarea name="description" required>'.h($edit['description']??'').'</textarea></label><br>'; 
    field('Deadline','deadline',$edit['deadline']??'','date'); 
    field('Budget (LKR)','budget',$edit['budget']??'','number',['min'=>'1','step'=>'0.01']);
    echo '<h3>Required AI skills</h3>'; 
    foreach(all('SELECT skillID,skillName FROM AISKILL ORDER BY skillName') as $s) { 
        $selected=$edit?one('SELECT skillID FROM PROJECT_AISKILL WHERE projectID=? AND skillID=?',[$edit['projectID'],$s['skillID']]):false; 
        echo '<label><input type="checkbox" name="skills[]" value="'.(int)$s['skillID'].'" '.($selected?'checked':'').'>'.h($s['skillName']).'</label><br>'; }
    echo '<h3>Project requirements</h3>'; 
    for($i=0;$i<3;$i++) field('Requirement '.($i+1),'requirements[]',''); echo '<button>Save project</button></form>';
}
[$where,$params]=project_visible_sql();
if($role==='Admin'||$role==='Manager') {
    $where='1=1';$params=[];}
$projects=all("SELECT p.*,CONCAT(u.Fname,' ',u.Lname) clientName FROM PROJECT p JOIN [USER] u ON u.UserID=p.clientID WHERE $where ORDER BY p.postDate DESC",$params);
echo '<h2>'.($role==='Freelancer'?'Available and applied projects':'Project records').'</h2><table border="1" cellpadding="6"><tr><th>Project</th>
<th>Client</th><th>Deadline</th><th>Budget</th><th>Status</th><th>Actions</th></tr>';

foreach($projects as $p) { 
    echo '<tr><td>'.h($p['title']).'</td><td>'.h($p['clientName']).'</td><td>'.h($p['deadline']).'</td><td>'
    .number_format((float)$p['budget'],2).'</td><td>'.h($p['status']).'</td><td><a href="project_view.php?id='.(int)$p['projectID'].'">Details</a> ';
    if($role==='Client' && $p['status']==='Open' && (int)$p['clientID']===user_id()) echo '<a href="projects.php?edit='.(int)$p['projectID'].
    '">Edit</a> <form method="post" style="display:inline">'.csrf_field().'<input type="hidden" name="action" value="delete">
    <input type="hidden" name="project_id" value="'.(int)$p['projectID'].'"><button>Delete</button></form>';
    echo '</td></tr>'; } 
echo '</table>'; 
page_end();
