<?php //Member 03: Mewni Kulathunga
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin','Manager']); 
require_once __DIR__.'/../config/database.php';

$pid=(int)($_GET['project_id']??0); $p=one('SELECT * FROM PROJECT WHERE projectID=?',[$pid]); 
if(!$p) exit('Project not found.');
if(current_role()==='Client'&&(int)$p['clientID']!==user_id()) {
    http_response_code(403);exit('Forbidden');}
if(current_role()==='Freelancer'&&!one('SELECT proposalID FROM PROPOSAL WHERE projectID=? AND UserID=? AND status=\'Accepted\'',[$pid,user_id()])) {
    http_response_code(403);exit('Forbidden');}
if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); require_roles(['Freelancer']); if(!one("SELECT a.assignmentID FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID=a.proposalID WHERE 
    pr.projectID=? AND pr.UserID=? AND a.status IN ('Assigned','In Progress')",[$pid,user_id()])) {
        http_response_code(403);exit('No active assignment.');}
    $status=$_POST['status']??'';$progress=(int)$_POST['progress'];$desc=trim($_POST['description']??'');
    if(!in_array($status,['In Progress','Completed'],true)||$progress<0||$progress>100||($status==='Completed'&&$progress!==100)) 
    exit('Invalid tracking update. A completed assignment must be at 100% progress.');
    run('INSERT INTO PROJECT_TRACKING(projectID,projectStatus,progressPercentage,statusDescription) VALUES(?,?,?,?)',[$pid,$status,$progress,$desc]); 
    if($status==='Completed'&&$progress===100) run("UPDATE ASSIGNMENT SET status='Completed' WHERE proposalID IN (SELECT proposalID FROM PROPOSAL 
    WHERE projectID=? AND UserID=?)",[$pid,user_id()]); 
    flash('Progress update saved.'); 
    redirect('tracking.php?project_id='.$pid);}

$rows=all('SELECT * FROM PROJECT_TRACKING WHERE projectID=? ORDER BY updatedDate DESC',[$pid]); 
page_start('Project tracking'); 
echo '<h2>'.h($p['title']).'</h2>';
if(current_role()==='Freelancer') echo '<form method="post">'.csrf_field().'<label>Status <select name="status"><option>In Progress</option>
<option>Completed</option></select></label><br><label>Progress % <input type="number" name="progress" min="0" max="100" required></label>
<br><label>Update <textarea name="description"></textarea></label><button>Save update</button></form>';
echo '<table border="1"><tr><th>Date</th><th>Status</th><th>Progress</th><th>Update</th></tr>';
foreach($rows as $r) echo '<tr><td>'.h($r['updatedDate']).'</td><td>'.h($r['projectStatus']).'</td><td>'.(int)$r['progressPercentage'].'%</td><td>'.h($r['statusDescription']).'</td></tr>';
echo '</table>';
page_end();
