<?php //Member 01: Teesha Udari
require_once __DIR__.'/../includes/functions.php'; 
require_login(); 
require_once __DIR__.'/../config/database.php';

$id=user_id(); 
$role=current_role(); 
$errors=[];

if($_SERVER['REQUEST_METHOD']==='POST') {
    post_only();
    $fname=trim($_POST['fname']??''); $lname=trim($_POST['lname']??''); $country=trim($_POST['country']??''); $phone=trim($_POST['phone']??'');
    if($fname===''||$lname===''||$country==='') $errors[]='Name and country are required.';
    if($phone!==''&&!preg_match('/^[0-9+]{9,13}$/',$phone)) $errors[]='Invalid phone number.';
    if(!$errors) {
        db()->beginTransaction();
        try {
            run('UPDATE [USER] SET Fname=?,Lname=?,country=? WHERE UserID=?',[$fname,$lname,$country,$id]);
            run('DELETE FROM USER_PHONE WHERE UserID=?',[$id]);
            if($phone!=='') run('INSERT INTO USER_PHONE(UserID,phone) VALUES(?,?)',[$id,$phone]);
            if($role==='Freelancer') {
                run('UPDATE FREELANCER SET Bio=?,hourly_rate=?,experience_years=? WHERE UserID=?',[trim($_POST['bio']??''),
                (float)($_POST['hourly_rate']??0),(int)($_POST['experience_years']??0),$id]);
            } elseif($role==='Client') {
                $type= $_POST['client_type']??'Individual'; $org =trim($_POST['organization_name']??'');
                if(!in_array($type,['Individual','Organization'],true)||($type==='Organization'&&$org==='')) throw new 
                RuntimeException('A valid client type and organization name are required.');
                run('UPDATE CLIENT SET client_type=?,organization_name=? WHERE UserID=?',[$type,$type==='Organization'?$org:null,$id]);
            }
            db()->commit(); $_SESSION['user']['name']=$fname.' '.$lname; flash('Profile updated.'); redirect('profile.php');
        } catch(Throwable $e) { 
            if(db()->inTransaction())db()->rollBack(); 
            $errors[]=$e->getMessage(); 
        }
    }
}

$u=one('SELECT u.*,c.organization_name,c.client_type,f.Bio,f.hourly_rate,f.experience_years,(SELECT TOP 1 phone FROM USER_PHONE WHERE UserID=u.UserID) 
phone FROM [USER] u LEFT JOIN CLIENT c ON c.UserID=u.UserID LEFT JOIN FREELANCER f ON f.UserID=u.UserID WHERE u.UserID=?',[$id]);

page_start('My Profile'); 
foreach($errors as $e) echo '<p>'.h($e).'</p>';
echo '<form method="post">'.csrf_field();
foreach(['Fname'=>'First name','Lname'=>'Last name','country'=>'Country'] as $k=>$label) field($label,strtolower($k),$u[$k]??'');
field('Phone','phone',$u['phone']??'');
if($role==='Freelancer') { 
    echo '<label>Bio<br><textarea name="bio">'.h($u['Bio']??'').'</textarea></label><br>'; 
    field ('Hourly rate (LKR)','hourly_rate',$u['hourly_rate'],'number',['step'=>'0.01','min'=>'1']); 
    field('Experience years','experience_years',$u['experience_years'],'number',['min'=>'0','max'=>'50']); 
}
if($role==='Client') { 
    echo '<label>Client type <select name = "client_type"><option '.(($u['client_type']??'')==='Individual'?'selected':'').'>
    Individual</option><option '.(($u['client_type']??'')==='Organization'?'selected':'').'>Organization</option></select></label><br>'; 
    field('Organization name','organization_name',$u['organization_name']??''); 
}

echo '<button>Save profile</button></form>';
if($role==='Freelancer') {
    echo '<h2>My AI Skills</h2><form method="post" action="profile_skills.php">'.csrf_field();
    foreach(all('SELECT skillID,skillName FROM AISKILL ORDER BY skillName') as $s) 
        { 
            $has=one('SELECT skillID FROM FREELANCER_AISKILL WHERE freelancerUserID=? AND skillID=?',[$id,$s['skillID']]); 
            echo '<label><input type="checkbox" name="skills[]" value="'.(int)$s['skillID'].'" '.($has?'checked':'').'>'.h($s['skillName']).
            '</label><br>'; 
        }
    echo '<button>Save skills</button></form>
    <h2>My Services</h2>
    <form method="post" action="profile_services.php">'.csrf_field();
    foreach(all('SELECT serviceID,serviceName FROM AISERVICE ORDER BY serviceName') as $s) 
        { 
            $has=one('SELECT serviceID FROM FREELANCER_AISERVICE WHERE freelancerUserID=? AND serviceID=?',[$id,$s['serviceID']]); 
            echo '<label><input type="checkbox" name="services[]" value="'.(int)$s['serviceID'].'" 
            '.($has?'checked':'').'>'.h($s['serviceName']).'</label><br>'; 
        }
    echo '<button>Save services</button></form>';
}

page_end();
