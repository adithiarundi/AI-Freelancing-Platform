<?php //Member 04: Chavini Dinisha
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer','Client','Admin']); 
require_once __DIR__.'/../config/database.php';
$role=current_role();
if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only(); $action=$_POST['action']??'';
    try {
        if($action==='submit') {
            require_roles(['Freelancer']); $pid=(int)$_POST['project_id']; $days=(int)$_POST['estimated_days']; 
            $letter=trim($_POST['cover_letter']??'');
            $p=one("SELECT projectID FROM PROJECT WHERE projectID=? AND status='Open'",[$pid]);
            if(!$p||$days<1||$letter==='') throw new RuntimeException('Select an open project, enter estimated days and a cover letter.');
            run('INSERT INTO PROPOSAL(projectID,UserID,estimated_days,cover_letter,submitted_date,status) 
            VALUES(?,?,?,?,?,?)',[$pid,user_id(),$days,$letter,date('Y-m-d'),'Pending']);
            flash('Proposal submitted.'); redirect('proposals.php');
        }
        if($action==='accept'||$action==='reject') {
            require_roles(['Client']); $proposalId=(int)$_POST['proposal_id'];
            $pr=one('SELECT pr.proposalID,p.clientID,pr.status,p.budget FROM PROPOSAL pr JOIN PROJECT p ON p.projectID=pr.projectID WHERE pr.proposalID=?',[$proposalId]);
            if(!$pr||(int)$pr['clientID']!==user_id()) throw new RuntimeException('Proposal does not belong to your project.');
            if($pr['status']!=='Pending') throw new RuntimeException('Only pending proposals can be decided.');
            if($action==='reject') { run("UPDATE PROPOSAL SET status='Rejected' WHERE proposalID=? AND status='Pending'",[$proposalId]); 
            flash('Proposal rejected.'); }
            else {
                $amount=(float)$_POST['agreed_amount']; $start=$_POST['start_date']??''; $end=$_POST['end_date']??'';
                if($amount<=0||$amount>(float)$pr['budget']||$start===''||$end===''||$end<$start) throw new 
                RuntimeException('Enter valid dates and an agreed amount within project budget.');
                db()->beginTransaction();
                $stmt=db()->prepare('EXEC dbo.usp_AcceptProposal @ProposalID=?, @ClientID=?, @StartDate=?, @EndDate=?, @AgreedAmount=?');
                $stmt->execute([$proposalId,user_id(),$start,$end,$amount]);
                run("UPDATE PROPOSAL SET status='Rejected' WHERE projectID=(SELECT projectID FROM PROPOSAL WHERE proposalID=?) AND 
                proposalID<>? AND status='Pending'",[$proposalId,$proposalId]);
                db()->commit(); 
                flash('Freelancer selected and assignment created. Other pending proposals were closed.');
            }
            redirect('proposals.php');
        }
    } catch(Throwable $e) { 
        if(db()->inTransaction())db()->rollBack(); flash($e->getMessage(),'error'); redirect('proposals.php'.(isset($_POST['project_id'])?'?project_id='.(int)$_POST['project_id']:'')); }
}
page_start('Proposals');
if($role==='Freelancer') {
    $pid=(int)($_GET['project_id']??0);
    if($pid) { 
        $p=one("SELECT projectID,title FROM PROJECT WHERE projectID=? AND status='Open'",[$pid]); if($p) { 
            echo '<h2>Apply: '.h($p['title']).'</h2><form method="post">'.csrf_field().'<input type="hidden" name="action" value="submit">
            <input type="hidden" name="project_id" value="'.$pid.'">'; field('Estimated days','estimated_days','','number',['min'=>'1','required'=>'required']); 
            echo '<label>Cover letter<br><textarea name="cover_letter" required></textarea></label><br><button>Submit proposal</button></form>'; } }
    $rows=all('SELECT pr.*,p.title FROM PROPOSAL pr JOIN PROJECT p ON p.projectID=pr.projectID WHERE pr.UserID=? ORDER BY pr.submitted_date DESC',[user_id()]);
} else {
    $sql='SELECT pr.*,p.title,CONCAT(u.Fname,\' \',u.Lname) freelancerName,f.hourly_rate FROM PROPOSAL pr JOIN PROJECT p ON p.projectID=pr.projectID JOIN [USER] u ON 
    u.UserID=pr.UserID JOIN FREELANCER f ON f.UserID=pr.UserID';
    $params=[];
    if($role==='Client') {$sql.=' WHERE p.clientID=?';$params=[user_id()];}
    elseif(isset($_GET['project_id'])) {$sql.=' WHERE p.projectID=?';$params=[(int)$_GET['project_id']];}
    $rows=all($sql.' ORDER BY pr.submitted_date DESC',$params);
}
echo '<table border="1" cellpadding="6"><tr><th>Project</th><th>'.($role==='Freelancer'?'Your proposal':'Freelancer').'</th><th>Days</th><th>Submitted</th><th>Status</th><th>Action</th></tr>';
foreach($rows as $r) {
    echo '<tr><td>'.h($r['title']).'</td><td>'.($role==='Freelancer'?nl2br(h($r['cover_letter'])):h($r['freelancerName']).' (LKR '.number_format((float)
    $r['hourly_rate'],2).'/hr)').'</td><td>'.(int)$r['estimated_days'].'</td><td>'.h($r['submitted_date']).'</td><td>'.h($r['status']).'</td><td>';
    if($role==='Client' && $r['status']==='Pending') { 
        echo '<form method="post">'.csrf_field().'<input type="hidden" name="proposal_id" value="'.(int)$r['proposalID'].'"><label>Agreed amount 
        <input type="number" step=".01" min="1" name="agreed_amount" required></label><label>Start 
        <input type="date" name="start_date" required></label><label>End <input type="date" name="end_date" required></label>
        <button name="action" value="accept">Accept & assign</button><button name="action" value="reject">Reject</button></form>'; }
    echo '</td></tr>';
}
echo '</table>'; 
page_end();
