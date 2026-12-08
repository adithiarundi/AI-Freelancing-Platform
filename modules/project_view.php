<?php //Member 02: Adithi Arundi
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin','Manager']); 
require_once __DIR__.'/../config/database.php';

$id=(int)($_GET['id']??0); 
$p=one('SELECT p.*,CONCAT(u.Fname,\' \',u.Lname) clientName FROM PROJECT p JOIN [USER] u ON u.UserID=p.clientID WHERE p.projectID=?',[$id]);
if(!$p) {
    http_response_code(404);exit('Project not found.');}
if(current_role()==='Client' && (int)$p['clientID']!==user_id()) {
    http_response_code(403);exit('Not your project.');}
if(current_role()==='Freelancer' && $p['status']!=='Open' && !one('SELECT proposalID FROM PROPOSAL WHERE projectID=? AND UserID=?',[$id,user_id()])) {
    http_response_code(403);exit('This project is not available to your account.');}

$req=all('SELECT description FROM PROJECT_REQUIREMENT WHERE projectID=?',[$id]);
$skills=all('SELECT s.skillName FROM PROJECT_AISKILL ps JOIN AISKILL s ON s.skillID=ps.skillID WHERE ps.projectID=?',[$id]);

page_start('Project details'); 
echo '<h2>'.h($p['title']).'</h2><p>'.nl2br(h($p['description'])).'</p><p>Client: '.h($p['clientName']).' | 
Budget: '.number_format((float)$p['budget'],2).' | Deadline: '.h($p['deadline']).' | Status: '.h($p['status']).'</p><h3>Required skills</h3><ul>'; 
foreach($skills as $s) echo '<li>'.h($s['skillName']).'</li>'; 
echo '</ul><h3>Requirements</h3><ul>'; 
foreach($req as $r) 
echo '<li>'.h($r['description']).'</li>'; 
echo '</ul>';

if(current_role()==='Freelancer' && $p['status']==='Open') echo '<p><a href="proposals.php?project_id='.$id.'">Submit a proposal</a></p>';
if(current_role()==='Client' && (int)$p['clientID']===user_id()) echo '<p><a href="proposals.php?project_id='.$id.'">Review proposals</a></p>';

page_end();
