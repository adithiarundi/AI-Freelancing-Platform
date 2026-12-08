<?php //Member 03: Mewni Kulathunga

require_once __DIR__.'/../../includes/functions.php';
require_roles(['Manager']);
require_once __DIR__.'/../../config/database.php';
$users=(int)db()->query('SELECT COUNT(*) FROM [USER]')->fetchColumn();
$projects=(int)db()->query('SELECT COUNT(*) FROM PROJECT')->fetchColumn();
$assignments=(int)db()->query('SELECT COUNT(*) FROM ASSIGNMENT')->fetchColumn();
$completed=(int)db()->query("SELECT COUNT(*) FROM PROJECT WHERE status='Completed'")->fetchColumn();
?>
<html lang="en">
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Manager dashboard · AI Freelancing Platform</title>
        <link rel="stylesheet" href="../../public/css/style.css">
    </head>
    <body class="dashboard-page">
        <header>
            <a href="../../public/index.php">AI Freelancing Platform</a>
            <span>Welcome, <?=h(current_user()['name'])?> · Manager</span>
            <a href="../../public/logout.php">Sign out</a>
        </header>
        <nav>
            <a href="../../modules/projects.php">Projects overview</a>
            <a href="../../modules/assignments.php">Assignments</a>
            <a href="../../modules/payments.php">Payments</a>
            <a href="../../modules/skills.php">AI skills</a>
            <a href="../../modules/services.php">AI services</a>
            <a href="../../modules/reports.php">Reports</a>
        </nav>
        <main class="page-content">
            <span class="eyebrow">MANAGEMENT INSIGHTS</span>
            <h1>See the platform clearly.</h1>
            <p>Monitor platform-wide activity and use reporting tools to understand performance and trends.</p>

            <section class="stats-grid">
                <article class="stat-card">
                    <span>Registered users</span>
                    <strong><?=$users?></strong></article>
                <article class="stat-card">
                    <span>Total projects</span>
                    <strong><?=$projects?></strong></article>
                <article class="stat-card">
                    <span>Assignments</span>
                    <strong><?=$assignments?></strong></article>
                <article class="stat-card">
                    <span>Completed projects</span>
                    <strong><?=$completed?></strong></article>
            </section>

            <section class="dashboard-actions">
                <h2>Monitoring and reports</h2>
                <a class="action-card" href="../../modules/projects.php">
                    <b>▦ Project activity</b><span>Review platform project activity in read-only mode.</span></a>
                <a class="action-card" href="../../modules/assignments.php">
                    <b>◷ Assignment overview</b><span>Monitor assignment status and delivery.</span></a>
                <a class="action-card" href="../../modules/reports.php">
                    <b>▤ Generate reports</b><span>Explore project, user, service and payment summaries.</span></a>
            </section>
        </main>
<script src="../../public/js/script.js" defer></script>
</body>
</html>





