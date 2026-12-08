<?php //Member 04: Chavini Dinisha
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin','Manager']); 
require_once __DIR__.'/../config/database.php';
if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); $action=$_POST['action']??'';
    try {
        if($action==='record') {
            require_roles(['Client']); $aid=(int)$_POST['assignment_id'];
            $a=one('SELECT a.assignmentID,a.outstandingAmount,p.clientID FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID=a.proposalID JOIN PROJECT p ON 
            p.projectID=pr.projectID WHERE a.assignmentID=?',[$aid]);
            if(!$a||(int)$a['clientID']!==user_id()) throw new RuntimeException('You can only pay for your own project assignments.');
            $amount=(float)$_POST['amount']; $method=$_POST['method']??'';
            if($amount<=0||$amount>(float)$a['outstandingAmount']||!in_array($method,['Bank Transfer','Credit Card','Cash'],true)) throw new 
            RuntimeException('Enter a valid amount not exceeding the outstanding balance and a valid payment method.');
            $st=db()->prepare('EXEC dbo.usp_RecordPayment @AssignmentID=?, @Amount=?, @Method=?, @Status=?'); 
            $st->execute([$aid,$amount,$method,'Pending']);
            flash('Payment recorded as Pending. An administrator must verify its completion.');
        } elseif($action==='verify') {
            require_roles(['Admin']); $id=(int)$_POST['payment_id']; $status=$_POST['status']??'';
            if(!in_array($status,['Completed','Failed','Refunded'],true)) throw new 
            RuntimeException('Invalid payment status.');
            run('UPDATE PAYMENT SET status=? WHERE paymentID=?',[$status,$id]); flash('Payment status updated.');
        }
    } catch(Throwable $e) {
        flash($e->getMessage(),'error');
    }
    redirect('payments.php');
}
$where='1=1';$params=[];
if(current_role()==='Freelancer') {$where='pr.UserID=?';$params=[user_id()];}
if(current_role()==='Client') {$where='p.clientID=?';$params=[user_id()];}
$rows=all("SELECT pay.paymentID,pay.assignmentID,pay.amount,pay.[status] AS paymentStatus,pay.[date] AS paymentDate,pay.[method] AS paymentMethod,
a.outstandingAmount,pr.UserID AS freelancerID,p.clientID,p.title,CONCAT(fu.Fname,' ',fu.Lname) AS freelancerName FROM PAYMENT AS pay JOIN 
ASSIGNMENT AS a ON a.assignmentID=pay.assignmentID JOIN PROPOSAL AS pr ON pr.proposalID=a.proposalID JOIN PROJECT AS p ON p.projectID=pr.projectID 
JOIN [USER] AS fu ON fu.UserID=pr.UserID WHERE $where ORDER BY pay.[date] DESC",$params);
page_start('Payments');
if(current_role()==='Client') {
    $aid=(int)($_GET['assignment_id']??0);
    if($aid) { $a=one('SELECT a.assignmentID,a.outstandingAmount,p.title,p.clientID FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID=a.proposalID 
    JOIN PROJECT p ON p.projectID=pr.projectID WHERE a.assignmentID=? AND p.clientID=?',[$aid,user_id()]); if($a&&(float)$a['outstandingAmount']>0) 
    {
        echo '<h2>Record payment for '.h($a['title']).'</h2><form method="post">'.csrf_field().'<input type="hidden" name="action" value="record"><input 
        type="hidden" name="assignment_id" value="'.$aid.'">'; field('Amount (outstanding '.number_format($a['outstandingAmount'],2).')','amount','',
        'number',['min'=>'0.01','max'=>$a['outstandingAmount'],'step'=>'0.01','required'=>'required']); 
        echo '<label>Method <select name="method"><option>Bank Transfer</option><option>Credit Card</option><option>Cash</option></select></label>
        <button>Submit payment record</button></form>'; 
    } }
}
echo '<table border="1" cellpadding="6"><tr><th>Project</th><th>Freelancer</th><th>Date</th><th>Amount</th>
<th>Method</th><th>Status</th><th>Action</th></tr>';
foreach($rows as $r) {
    echo '<tr><td>'.h($r['title']).'</td><td>'.h($r['freelancerName']).'</td><td>'.h($r['paymentDate']).'</td><td>'.number_format((float)$r['amount'],2).'</td><td>'.h($r['paymentMethod']).'</td><td>'.h($r['paymentStatus']).'</td><td>';
    if(current_role()==='Admin') echo '<form method="post">'.csrf_field().'<input type="hidden" name="action" value="verify">
    <input type="hidden" name="payment_id" value="'.(int)$r['paymentID'].'"><select name="status"><option>Completed</option>
    <option>Failed</option><option>Refunded</option></select><button>Update</button></form>';
    echo '</td></tr>'; }
if(!$rows) {
 echo '<tr><td colspan="7">No payment records are available for this account yet.</td></tr>';
}
echo '</table>'; 
page_end();

