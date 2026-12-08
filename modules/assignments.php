
<?php //Member 01: Teeshaa Udari
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin','Manager']); 
require_once __DIR__.'/../config/database.php';

if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); $aid=(int)$_POST['assignment_id']; $status=$_POST['status']??'';
    if(current_role()!=='Freelancer'||!freelancer_owns_assignment($aid)) {
        http_response_code(403);exit('Only the assigned freelancer may update this assignment.');
    }
    if(!in_array($status,['In Progress','Completed'],true)) {
        http_response_code(400);exit('Invalid assignment status.');
    }
    run('UPDATE ASSIGNMENT SET status=? WHERE assignmentID=? AND status IN (\'Assigned\',\'In Progress\')',[$status,$aid]);
    flash('Assignment updated.'); redirect('assignments.php');
}

$where='1=1';$params=[];
if(current_role()==='Freelancer') {
    $where='pr.UserID=?';$params=[user_id()];
}

if(current_role()==='Client') {
    $where='p.clientID=?';$params=[user_id()];
}

$rows=all("SELECT a.*,pr.UserID freelancerID,pr.projectID,p.title,p.clientID,CONCAT(fu.Fname,' ',fu.Lname) freelancerName,CONCAT(cu.Fname,' ',cu.Lname) 
clientName FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID=a.proposalID JOIN PROJECT p ON p.projectID=pr.projectID JOIN [USER] fu ON fu.UserID=pr.UserID JOIN [USER] 
cu ON cu.UserID=p.clientID WHERE $where ORDER BY a.assignmentID DESC",$params);
page_start('Assignments'); echo '<table border="1" cellpadding="6">
<tr>
<th>Project</th>
<th>Client</th>
<th>Freelancer</th>
<th>Dates</th>
<th>Agreed</th>
<th>Paid</th>
<th>Outstanding</th>
<th>Status</th>
<th>Action</th>
</tr>';

if(!$rows) {
 echo '<tr>
       <td colspan="9">No assignments yet. If you are a client, open Proposals and accept a pending proposal to create an assignment.</td>
       </tr>';
}
foreach($rows as $r) {
    echo '<tr><td>'.h($r['title']).'</td><td>'.h($r['clientName']).'</td><td>'.h($r['freelancerName']).
    '</td><td>'.h($r['startDate']).' – '.h($r['endDate']).'</td><td>'.number_format($r['agreedAmount'],2).
    '</td><td>'.number_format($r['amountPaid'],2).'</td><td>'.number_format($r['outstandingAmount'],2).
    '</td><td>'.h($r['status']).'</td><td>';
    if(current_role()==='Freelancer'&&in_array($r['status'],['Assigned','In Progress'],true)) echo '<form method="post">'.csrf_field().
    '<input type="hidden" name="assignment_id" value="'.(int)$r['assignmentID'].'"><select name="status">
    <option>In Progress</option><option>Completed</option></select><button>Update</button></form>';
    echo '<a href="tracking.php?project_id='.(int)$r['projectID'].'">Tracking</a> | <a href="payments.php?assignment_id='.(int)$r['assignmentID'].'">Payments</a> | 
    <a href="reviews.php?assignment_id='.(int)$r['assignmentID'].'">Reviews</a></td></tr>'; 
}

echo '</table>'; 
page_end();


