<?php //Member 01: Adithi Arundi
require_once __DIR__.'/../../includes/functions.php';
require_roles(['Client']);
require_once __DIR__.'/../../config/database.php';
$uid=user_id();
$projects=(int)one('SELECT COUNT(*) AS n FROM PROJECT WHERE clientID=?',[$uid])['n'];
$pending=(int)one("SELECT COUNT(*) AS n FROM PROPOSAL pr JOIN PROJECT p ON p.projectID=pr.projectID WHERE p.clientID=? AND pr.status='Pending'",[$uid])['n'];
$active=(int)one("SELECT COUNT(*) AS n FROM ASSIGNMENT a JOIN PROPOSAL pr ON pr.proposalID=a.proposalID JOIN PROJECT p ON p.projectID=pr.projectID WHERE p.clientID=? AND a.status IN ('Assigned','In Progress')",[$uid])['n'];
$completed=(int)one("SELECT COUNT(*) AS n FROM PROJECT WHERE clientID=? AND status='Completed'",[$uid])['n'];
?>
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Client dashboard · AI Freelancing Platform</title>
    <link rel="stylesheet" href="../../public/css/style.css">
  </head>
  <body class="dashboard-page">
    <header><a href="../../public/index.php">AI Freelancing Platform</a><span>Welcome, <?=h(current_user()['name'])?> · Client</span><a href="../../public/logout.php">Sign out</a></header>
    <nav>
      <a href="../../modules/profile.php">Profile</a>
      <a href="../../modules/projects.php">Projects</a>
      <a href="../../modules/proposals.php">Proposals</a>
      <a href="../../modules/assignments.php">Assignments</a>
      <a href="../../modules/payments.php">Payments</a>
      <a href="../../modules/reviews.php">Reviews</a>
      <a href="../../modules/complaints.php">Complaints</a>
    </nav>
    <main class="page-content">
      <span class="eyebrow">CLIENT WORKSPACE</span>
      <h1>Your projects, moving forward.</h1>
      <p>Manage your AI project requirements, review proposals and keep delivery on track.</p>
      <section class="stats-grid">
        <article class="stat-card">
          <span>My projects</span>
          <strong><?=$projects?></strong>
        </article><article class="stat-card">
          <span>Pending proposals</span>
          <strong><?=$pending?></strong>
        </article><article class="stat-card">
          <span>Active assignments</span>
          <strong><?=$active?></strong>
        </article><article class="stat-card">
          <span>Completed projects</span>
          <strong><?=$completed?></strong>
        </article>
      </section>
      <section class="dashboard-actions">
        <h2>What would you like to do?</h2>
        <a class="action-card" href="../../modules/projects.php">
          <b>＋ Post or manage a project</b>
          <span>Create project briefs, add required AI skills and manage your listings.</span>
        </a><a class="action-card" href="../../modules/proposals.php">
          <b>↗ Review proposals</b>
          <span>Compare freelancer submissions and select the right expertise.</span></a>
        <a class="action-card" href="../../modules/assignments.php">
          <b>◷ Track assignments</b><span>Follow accepted work, progress and delivery.</span></a>
        <a class="action-card" href="../../modules/payments.php">
          <b>◇ Payments and reviews</b>
          <span>Record project payments and review completed collaborations.</span></a>
      </section>
    </main>
    <script src="../../public/js/script.js" defer></script>
  </body>
</html>
