<?php //Member 01: Teesha Udari
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Admin']); 
require_once __DIR__.'/../config/database.php';

if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only();
    $id=(int)$_POST['user_id'];
    $status=$_POST['status']??'';
    if(!in_array($status,['Active','Inactive'],true))exit('Invalid status');
    if($id===user_id()&&$status==='Inactive')exit('You cannot deactivate your own account.');
    run('UPDATE [USER] SET Account_Status=? WHERE UserID=?',[$status,$id]);
    flash('Account status updated.');redirect('users.php');
}

$rows=all('SELECT UserID,Fname,Lname,Email,Role,Account_Status,Created_at FROM [USER] ORDER BY Created_at DESC');

page_start('User administration');

echo '<table border="1" cellpadding="6"><tr><th>ID</th><th>Name</th><th>Email</th><th>Role</th><th>Status</th><th>Action</th></tr>';
foreach($rows as $u) echo '<tr><td>'.(int)$u['UserID'].'</td><td>'.h($u['Fname'].' '.$u['Lname']).'</td><td>'.h($u['Email']).
'</td><td>'.h($u['Role']).'</td><td>'.h($u['Account_Status']).'</td><td><form method="post">'.csrf_field().
'<input type="hidden" name="user_id" value="'.(int)$u['UserID'].'"><select name="status"><option '.($u['Account_Status']==='Active'?'selected':'').'>Active</option>
<option '.($u['Account_Status']==='Inactive'?'selected':'').'>Inactive</option></select><button>Update</button></form></td></tr>';

echo '</table>';
page_end();
