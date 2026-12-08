<?php //Member 02: Adithi Arundi
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer']); 
require_once __DIR__.'/../config/database.php'; 
post_only();
$ids=array_unique(array_filter(array_map('intval',$_POST['skills']??[])));
db()->beginTransaction(); try { 
    run('DELETE FROM FREELANCER_AISKILL WHERE freelancerUserID=?',[user_id()]); 
    foreach($ids as $sid) { 
        if(one('SELECT skillID FROM AISKILL WHERE skillID=?',[$sid])) 
        run('INSERT INTO FREELANCER_AISKILL(freelancerUserID,skillID,Exp_years) VALUES(?,?,0)',[user_id(),$sid]); 
    } 

    db()->commit(); 
    flash('Skills updated.'); 
} catch(Throwable $e){
    db()->rollBack();
    flash($e->getMessage(),'error');
} 

redirect('profile.php');

