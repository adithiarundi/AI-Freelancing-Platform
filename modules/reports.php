<?php //Member 03: Mewni Kulathunga
require_once __DIR__.'/../includes/functions.php'; 
require_roles(['Admin','Manager']); 
require_once __DIR__.'/../config/database.php';
$stats=[
    'users'=>(int)db()->query("SELECT COUNT(*) FROM [USER]")->fetchColumn(),
    'freelancers'=>(int)db()->query("SELECT COUNT(*) FROM FREELANCER")->fetchColumn(),
    'clients'=>(int)db()->query("SELECT COUNT(*) FROM CLIENT")->fetchColumn(),
    'projects'=>(int)db()->query("SELECT COUNT(*) FROM PROJECT")->fetchColumn(),
    'open'=>(int)db()->query("SELECT COUNT(*) FROM PROJECT WHERE status='Open'")->fetchColumn(),
    'assignments'=>(int)db()->query("SELECT COUNT(*) FROM ASSIGNMENT")->fetchColumn(),
    'proposals'=>(int)db()->query("SELECT COUNT(*) FROM PROPOSAL")->fetchColumn(),
    'ai_services'=>(int)db()->query("SELECT COUNT(*) FROM AISERVICE")->fetchColumn(),
    'ai_skills'=>(int)db()->query("SELECT COUNT(*) FROM AISKILL")->fetchColumn(),
    'revenue'=>(float)db()->query("SELECT ISNULL(SUM(amount),0) FROM PAYMENT WHERE status='Completed'")->fetchColumn(),
    'pending'=>(float)db()->query("SELECT ISNULL(SUM(amount),0) FROM PAYMENT WHERE status='Pending'")->fetchColumn()
];
$byStatus=all('SELECT status,COUNT(*) total FROM PROJECT GROUP BY status');

$monthly=all("SELECT YEAR([date]) [year],MONTH([date]) [month],SUM(amount) revenue,COUNT(*) payments FROM PAYMENT WHERE status='Completed' 
GROUP BY YEAR([date]),MONTH([date]) ORDER BY [year],[month]");

$topClients=all("SELECT TOP 10 c.UserID,COALESCE(c.organization_name,CONCAT(u.Fname,' ',u.Lname)) clientName,COUNT(p.projectID) projectCount,ISNULL(SUM(p.budget),0) totalBudget 
FROM CLIENT c JOIN [USER] u ON u.UserID=c.UserID LEFT JOIN PROJECT p ON p.clientID=c.UserID GROUP BY c.UserID,c.organization_name,u.Fname,u.Lname 
ORDER BY projectCount DESC,totalBudget DESC");

$topServices=all("SELECT TOP 10 s.serviceID,s.serviceName,s.category,COUNT(fs.freelancerUserID) freelancerCount FROM AISERVICE s LEFT JOIN FREELANCER_AISERVICE fs 
ON fs.serviceID=s.serviceID GROUP BY s.serviceID,s.serviceName,s.category ORDER BY freelancerCount DESC,s.serviceName");

$topFreelancers=all("SELECT TOP 10 f.UserID,CONCAT(u.Fname,' ',u.Lname) name,COUNT(DISTINCT a.assignmentID) assignments,ISNULL(dbo.fn_AverageFreelancerRating(f.UserID),0) rating 
FROM FREELANCER f JOIN [USER] u ON u.UserID=f.UserID LEFT JOIN PROPOSAL pr ON pr.UserID=f.UserID LEFT JOIN ASSIGNMENT a ON a.proposalID=pr.proposalID 
GROUP BY f.UserID,u.Fname,u.Lname ORDER BY assignments DESC,rating DESC");

page_start('Platform reports');

echo '<h2>Platform overview</h2><ul>';
foreach($stats as $k=>$v)echo '<li>'.h(ucfirst($k)).': '.(is_float($v)?number_format($v,2):$v).'</li>';echo '</ul><h2>Projects by status</h2>
<table border="1"><tr><th>Status</th><th>Count</th></tr>';foreach($byStatus as $r)echo '<tr><td>'.h($r['status']).'</td><td>'.(int)$r['total'].'</td></tr>';

echo '</table><h2>Monthly completed revenue</h2><table border="1"><tr><th>Year</th><th>Month</th><th>Revenue</th><th>Payments</th></tr>';foreach($monthly as $r)
echo '<tr><td>'.(int)$r['year'].'</td><td>'.(int)$r['month'].'</td><td>'.number_format($r['revenue'],2).'</td><td>'.(int)$r['payments'].'</td></tr>';

echo '</table><h2>Freelancer performance</h2><table border="1"><tr><th>Freelancer</th><th>Assignments</th><th>Client rating</th></tr>';foreach($topFreelancers as $r)
echo '<tr><td>'.h($r['name']).'</td><td>'.(int)$r['assignments'].'</td><td>'.number_format($r['rating'],2).'</td></tr>';

echo '</table><h2>Client activity</h2><table border="1"><tr><th>Client / Organization</th><th>Projects posted</th><th>Total posted budget</th></tr>';

foreach($topClients as $r)echo '<tr><td>'.h($r['clientName']).'</td><td>'.(int)$r['projectCount'].'</td><td>'.number_format($r['totalBudget'],2).'</td></tr>';

echo '</table><h2>AI services offered by freelancers</h2><table border="1"><tr><th>Service</th><th>Category</th><th>Freelancers offering</th></tr>';

foreach($topServices as $r)echo '<tr><td>'.h($r['serviceName']).'</td><td>'.h($r['category']).'</td><td>'.(int)$r['freelancerCount'].'</td></tr>';

echo '</table>';
page_end();
