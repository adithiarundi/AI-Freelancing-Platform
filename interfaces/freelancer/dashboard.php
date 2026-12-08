<?php //Member 01: Teesha Udari
require_once __DIR__.'/../../includes/functions.php';
require_roles(['Freelancer']);
require_once __DIR__.'/../../config/database.php';
$uid=user_id();

$proposals=(int)one('SELECT COUNT(*) AS n FROM PROPOSAL WHERE UserID=?',[$uid])['n'];
$pending=(int)one("SELECT COUNT(*) AS n FROM PROPOSAL WHERE UserID=? AND status='Pending'",[$uid])['n'];
$active=(int)one("SELECT COUNT(*) AS n FROM ASSIGNMENT a JOIN PROPOSAL p ON p.proposalID=a.proposalID WHERE p.UserID=? AND a.status IN ('Assigned','In Progress')",[$uid])['n'];
$open=(int)db()->query("SELECT COUNT(*) FROM PROJECT WHERE status='Open'")->fetchColumn();
?>

<html>
    <head>
        <meta charset="utf-8">
        <meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Freelancer dashboard · AI Freelancing Platform</title>
        <link rel="stylesheet" href="../../public/css/style.css">
    </head>
    
    <body class="dashboard-page">
        <header>
            <a href="../../public/index.php">AI Freelancing Platform</a>
            <span>Welcome, <?=h(current_user()['name'])?> · Freelancer</span>
            <a href="../../public/logout.php">Sign out</a>
        </header>
        <nav>
            <a href="../../modules/profile.php">Profile & skills</a>
            <a href="../../modules/projects.php">Explore projects</a>
            <a href="../../modules/proposals.php">My proposals</a>
            <a href="../../modules/assignments.php">Assignments</a>
            <a href="../../modules/payments.php">Payments</a>
            <a href="../../modules/reviews.php">Reviews</a>
            <a href="../../modules/complaints.php">Complaints</a>
        </nav>
        <main class="page-content">
            <span class="eyebrow">FREELANCER WORKSPACE</span>
            <h1>Make your expertise matter.</h1>
            <p>Discover AI opportunities, showcase your skills and manage your accepted work.</p>
            <section class="stats-grid">
                <article class="stat-card">
                    <span>Open projects</span>
                    <strong><?=$open?></strong>
                </article>
                <article class="stat-card">
                    <span>My proposals</span>
                    <strong><?=$proposals?></strong>
                </article>
                <article class="stat-card">
                    <span>Awaiting decisions</span>
                    <strong><?=$pending?></strong>
                </article>
                <article class="stat-card">
                    <span>Active assignments</span>
                    <strong><?=$active?></strong>
                </article>
            </section>
            <section class="dashboard-actions">
                <h2>Your workspace</h2>
                <a class="action-card" href="../../modules/profile.php"><b>✧ Maintain your profile</b>
                <span>Update your professional bio, hourly rate, AI skills and services.</span></a>
                <a class="action-card" href="../../modules/projects.php"><b>⌕ Find AI projects</b>
                <span>Browse open projects and review client requirements.</span></a>
                <a class="action-card" href="../../modules/proposals.php"><b>↗ Manage proposals</b>
                <span>Submit proposals and follow client decisions.</span></a>
                <a class="action-card" href="../../modules/assignments.php"><b>◷ Manage assignments</b>
                <span>Update project progress and follow active work.</span></a> <!-- All the symbols used above are taken from an emoticons website -->
            </section>
        </main>
        <script src="../../public/js/script.js" defer></script>
    </body>
</html>

