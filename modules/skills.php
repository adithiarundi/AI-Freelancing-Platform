<?php //Member 01: Teesha Udari
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Admin','Freelancer','Client','Manager']); 
require_once __DIR__.'/../config/database.php';

if($_SERVER['REQUEST_METHOD']==='POST'){
    post_only();require_roles(['Admin']);
    $id=(int)($_POST['skill_id']??0);
    $action=$_POST['action']??'save'; 
    if($action==='delete'){
        try{
            run('DELETE FROM AISKILL WHERE skillID=?',[$id]);
            flash('Skill deleted.');
        }catch(Throwable $e){
            flash('This skill is in use and cannot be deleted.','error');
        }
        redirect('skills.php');
    }$name= trim($_POST['skill_name']??'');
    if($name==='') {
        flash('Skill name is required.','error');
        redirect('skills.php');
    }
$flags=[];
foreach(['GenAI','ML','DL','NLP','ComputerVision','DataAnalytics'] as $f) $flags[$f]=isset($_POST[$f])?1:0;
try {
    if($id) run('UPDATE AISKILL SET skillName=?,GenAI=?,ML=?,DL=?,NLP=?,ComputerVision=?,DataAnalytics=? WHERE skillID=?',[$name,...array_values($flags),$id]);
    else run('INSERT INTO AISKILL(skillName,GenAI,ML,DL,NLP,ComputerVision,DataAnalytics) VALUES(?,?,?,?,?,?,?)',[$name,...array_values($flags)]);
    flash('Skill saved.');
}catch(Throwable $e){
    flash($e->getMessage(),'error');
}
redirect('skills.php');
}
$rows=all('SELECT * FROM AISKILL ORDER BY skillName');
page_start('AI Skills');
if(current_role()==='Admin'){
    echo '<h2>Add skill</h2><form method="post">'.csrf_field().'<input type="hidden" name="action" value="save"><input type="hidden" name="skill_id" value="0">';
    field('Skill name','skill_name');foreach(['GenAI','ML','DL','NLP','ComputerVision','DataAnalytics'] as $f)
    echo '<label><input type="checkbox" name="'.h($f).'">'.h($f).'</label> ';
    echo '<button>Save</button></form>';
}
echo '<ul>';
foreach($rows as $r){
    echo '<li>'.h($r['skillName']).' — '.implode(', ', array_keys(array_filter(['GenAI'=>$r['GenAI'], 'ML'=>$r['ML'], 'DL'=>$r['DL'],'NLP'=>$r['NLP'], 
    'ComputerVision'=>$r['ComputerVision'],'DataAnalytics'=>$r['DataAnalytics']]))).' '; if(current_role()==='Admin') 
    echo '<form method="post" style="display:inline">'.csrf_field().'<input type="hidden" name="action" value="delete"><input type="hidden" name="skill_id" 
    value="'.(int)$r['skillID'].'"><button>Delete</button></form>'; 
    echo '</li>';
}
echo '</ul>';
page_end();
