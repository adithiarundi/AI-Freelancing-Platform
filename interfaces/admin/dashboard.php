<?php
require_once __DIR__.'/../../includes/functions.php';
require_roles(['Admin']);
require_once __DIR__.'/../../config/database.php';
$users=(int)db()->query('SELECT COUNT(*) FROM [USER]')->fetchColumn();
$projects=(int)db()->query('SELECT COUNT(*) FROM PROJECT')->fetchColumn();
$openComplaints=(int)db()->query("SELECT COUNT(*) FROM COMPLAINT WHERE Status IN ('Open','In Review')")->fetchColumn();
$pendingPayments=(int)db()->query("SELECT COUNT(*) FROM PAYMENT WHERE status='Pending'")->fetchColumn();
?>
<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Admin dashboard · AI Freelancing Platform</title><link rel="stylesheet" href="../../public/css/style.css"></head><body class="dashboard-page">
<header><a href="../../public/index.php">AI Freelancing Platform</a><span>Welcome, <?=h(current_user()['name'])?> · Administrator</span><a href="../../public/logout.php">Sign out</a></header>
<nav><a href="../../modules/users.php">Accounts</a><a href="../../modules/projects.php">Projects</a><a href="../../modules/proposals.php">Proposals</a><a href="../../modules/payments.php">Payments</a><a href="../../modules/complaints.php">Complaints</a><a href="../../modules/skills.php">AI skills</a><a href="../../modules/services.php">AI services</a><a href="../../modules/reports.php">Reports</a></nav>
<main class="page-content"><span class="eyebrow">ADMINISTRATION</span><h1>Platform control centre.</h1><p>Manage platform records, maintain service quality and oversee operational activity.</p>
<section class="stats-grid"><article class="stat-card"><span>Registered users</span><strong><?=$users?></strong></article><article class="stat-card"><span>Projects</span><strong><?=$projects?></strong></article><article class="stat-card"><span>Open complaints</span><strong><?=$openComplaints?></strong></article><article class="stat-card"><span>Pending payments</span><strong><?=$pendingPayments?></strong></article></section>
<section class="dashboard-actions"><h2>Administration tools</h2><a class="action-card" href="../../modules/users.php"><b>♙ Manage user accounts</b><span>Review accounts and manage account status.</span></a><a class="action-card" href="../../modules/skills.php"><b>✧ AI skill catalogue</b><span>Maintain the platform's AI skill categories.</span></a><a class="action-card" href="../../modules/services.php"><b>◈ AI service catalogue</b><span>Maintain available AI services.</span></a><a class="action-card" href="../../modules/complaints.php"><b>⚑ Complaints and disputes</b><span>Review complaints and record resolutions.</span></a><a class="action-card" href="../../modules/payments.php"><b>◇ Payment verification</b><span>Review and update payment records.</span></a><a class="action-card" href="../../modules/reports.php"><b>▤ Platform reports</b><span>Monitor activity and performance.</span></a></section></main>
<script src="../../public/js/script.js" defer></script></body></html>