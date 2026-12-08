<?php
require_once __DIR__.'/../../includes/functions.php';
require_roles(['Freelancer']);
require_once __DIR__.'/../../config/database.php';
$uid=user_id();

$proposals=(int)one('SELECT COUNT(*) AS n FROM PROPOSAL WHERE UserID=?',[$uid])['n'];
$pending=(int)one("SELECT COUNT(*) AS n FROM PROPOSAL WHERE UserID=? AND status='Pending'",[$uid])['n'];
$active=(int)one("SELECT COUNT(*) AS n FROM ASSIGNMENT a JOIN PROPOSAL p ON p.proposalID=a.proposalID WHERE p.UserID=? AND a.status IN ('Assigned','In Progress')",[$uid])['n'];
$open=(int)db()->query("SELECT COUNT(*) FROM PROJECT WHERE status='Open'")->fetchColumn();
?>
