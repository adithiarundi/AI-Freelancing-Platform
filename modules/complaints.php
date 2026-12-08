<?php //Member 03: Mewni Kulathunga
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin']); 
require_once __DIR__.'/../config/database.php';

if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); $action=$_POST['action']??'';
    try {
        if($action==='raise') { $d=trim($_POST['description']??''); if($d==='') throw new RuntimeException('Complaint description is required.'); 
        run("INSERT INTO COMPLAINT(UserID,Description,Status) VALUES(?,?,'Open')",[user_id(),$d]); flash('Complaint submitted.'); }
        elseif($action==='assign') {require_roles(['Admin']);$cid=(int)$_POST['complaint_id'];$stmt=db()->prepare('EXEC dbo.usp_AssignComplaint @ComplaintID=?, @AdminUserID=?');
        $stmt->execute([$cid,user_id()]);flash('Complaint assigned to you.');}
        elseif($action==='resolve') {require_roles(['Admin']);$cid=(int)$_POST['complaint_id'];$out=$_POST['outcome']??'';
        $stmt=db()->prepare('EXEC dbo.usp_ResolveComplaint @ComplaintID=?, @AdminUserID=?, @Outcome=?');
        $stmt->execute([$cid,user_id(),$out]);flash('Complaint status updated.');}
    } catch(Throwable $e){flash($e->getMessage(),'error');}
    redirect('complaints.php');
}
$rows=current_role()==='Admin'?all("SELECT c.*,CONCAT(u.Fname,' ',u.Lname) raiser,CONCAT(a.Fname,' ',a.Lname) handler FROM COMPLAINT c JOIN [USER] u ON u.UserID=c.UserID LEFT JOIN [USER] a 
ON a.UserID=c.AdminUserID ORDER BY c.Raised_date DESC"):
all("SELECT c.*,CONCAT(u.Fname,' ',u.Lname) raiser,CONCAT(a.Fname,' ',a.Lname) handler FROM COMPLAINT c JOIN [USER] u ON u.UserID=c.UserID LEFT JOIN [USER] a ON a.UserID=c.AdminUserID WHERE 
c.UserID=? ORDER BY c.Raised_date DESC",[user_id()]);

page_start('Complaints and disputes');

if(current_role()!=='Admin') echo '<h2>Raise a complaint</h2><form method="post">'.csrf_field().
'<input type="hidden" name="action" value="raise"><textarea name="description" required></textarea><button>Submit complaint</button></form>';

echo '<table border="1"><tr><th>ID</th><th>Raised by</th><th>Description</th><th>Status</th><th>Assigned admin</th><th>Action</th></tr>';
foreach($rows as $r){echo '<tr><td>'.(int)$r['complaintID'].'</td><td>'.h($r['raiser']).'</td><td>'.h($r['Description']).'</td><td>'.h($r['Status']).
'</td><td>'.h($r['handler']).'</td><td>';
if(current_role()==='Admin'&&in_array($r['Status'],['Open','In Review'],true)){if(!$r['AdminUserID']) echo 
'<form method="post">'.csrf_field().'<input type="hidden" name="action" value="assign"><input type="hidden" 
name="complaint_id" value="'.(int)$r['complaintID'].'"><button>Assign to me</button></form>';else echo '<form method="post">'.csrf_field().
'<input type="hidden" name="action" value="resolve"><input type="hidden" name="complaint_id" value="'.(int)$r['complaintID'].'"><select name="outcome">
<option>Resolved</option><option>Rejected</option></select><button>Close</button></form>';}
echo '</td></tr>';} 
echo '</table>';
page_end();


