<?php //Member 01: Teesha Udari
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Admin','Freelancer','Client','Manager']); 
require_once __DIR__.'/../config/database.php';

$categories=['Machine Learning','Deep Learning','NLP','Computer Vision','Generative AI','Data Analytics'];

if($_SERVER['REQUEST_METHOD']==='POST'){
    post_only();require_roles(['Admin']);$id = (int)($_POST['service_id']??0);$action =$_POST['action']??'save';if($action==='delete'){
        try{
            run('DELETE FROM AISERVICE WHERE serviceID=?',[$id]);
            flash('Service deleted.');
        }catch(Throwable $e){
            flash('This service is in use and cannot be deleted.','error');
        }
        redirect('services.php');
    }
    $name=trim($_POST['service_name']??'');$desc=trim($_POST['description']??'');$cat=$_POST['category']??'';if($name===''||!in_array($cat,$categories,true)){
        flash('Enter a service name and valid category.','error');redirect('services.php');
    }
if($id)run('UPDATE AISERVICE SET serviceName=?,description=?,category=? WHERE serviceID=?',[$name,$desc,$cat,$id]);
else run('INSERT INTO AISERVICE(serviceName,description,category) VALUES(?,?,?)',[$name,$desc,$cat]);
flash('Service saved.');
redirect('services.php');}
$rows=all('SELECT * FROM AISERVICE ORDER BY category,serviceName');
page_start('AI Services');

if(current_role()==='Admin'){
    echo '<h2>Add service</h2><form method="post">'.csrf_field().'<input type="hidden" name="action" value="save"><input type="hidden" name="service_id" value="0">';
    field('Service name','service_name');
    echo '<label>Description <textarea name="description"></textarea></label><br><label>Category <select name="category">';
    foreach($categories as $c)echo '<option>'.h($c).'</option>';
    echo '</select></label><button>Save</button></form>';
}
echo '<table border="1"><tr><th>Service</th><th>Category</th><th>Description</th><th>Action</th></tr>';
foreach($rows as $r){
    echo '<tr><td>'.h($r['serviceName']).'</td><td>'.h($r['category']).'</td><td>'.h($r['description']).'</td><td>';if(current_role()==='Admin')
    echo '<form method="post">'.csrf_field().'<input type="hidden" name="action" value="delete"><input type="hidden" name="service_id" value="'.(int)$r['serviceID'].'"><button>Delete</button></form>';
    echo '</td></tr>';
}

echo '</table>';
page_end();
