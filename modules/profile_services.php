<?php //Member 02: Adithi Arundi
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Freelancer']); 
require_once __DIR__.'/../config/database.php'; 
post_only();
$ids=array_unique(array_filter(array_map('intval',$_POST['services']??[])));
db()->beginTransaction(); 
try { 
    run('DELETE FROM FREELANCER_AISERVICE WHERE freelancerUserID=?',[user_id()]); 
    foreach($ids as $sid) { 
        if(one('SELECT serviceID FROM AISERVICE WHERE serviceID=?',[$sid])) 
        run('INSERT INTO FREELANCER_AISERVICE(freelancerUserID,serviceID) VALUES(?,?)',
        [user_id(),$sid]); } db()->commit(); flash('Services updated.'); 
    } catch(Throwable $e){
        db()->rollBack();flash($e->getMessage(),'error');
    } 
redirect('profile.php');
