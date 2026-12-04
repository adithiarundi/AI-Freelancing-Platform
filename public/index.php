<?php
// Member 04 
session_start();

require_once __DIR__ . '/../includes/data.php';

$pageTitle = 'Dashboard';
$activePage = 'dashboard';

$stats = get_dashboard_stats();

require __DIR__ . '/../includes/header.php';
?>

<section class="page-heading">
    <div>
        <span class="eyebrow">OVERVIEW</span>
        <h1>Dashboard</h1>
        <p>Monitor projects, payments and client feedback.</p>
    </div>

    <span class="date-chip"><?= date('d M Y') ?></span>
</section>

<section class="stats-grid">

    <article class="glass-card stat-card">
        <span class="stat-icon blue">▦</span>
        <p>Total Projects</p>
        <strong><?= $stats['total_projects'] ?></strong>
        <small>Across all project stages</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon mint">◷</span>
        <p>Active Projects</p>
        <strong><?= $stats['active_projects'] ?></strong>
        <small>Currently in progress</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon violet">↗</span>
        <p>Payments Received</p>
        <strong><?= money($stats['paid_total']) ?></strong>
        <small><?= $stats['paid_count'] ?> successful payments</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon gold">★</span>
        <p>Average Rating</p>
        <strong><?= number_format($stats['average_rating'],1) ?>/5</strong>
        <small><?= $stats['review_count'] ?> reviews</small>
    </article>

</section>

<section class="content-grid">

    <article class="glass-card panel">

        <div class="panel-title">
            <div>
                <span class="eyebrow">WORKFLOW</span>
                <h2>Project Overview</h2>
            </div>

            <a href="projects/projects.php" class="text-link">
                View all →
            </a>
        </div>

        <?php foreach ($stats['project_statuses'] as $status=>$count): ?>

            <?php
            $percentage = $stats['total_projects']
                ? round($count/$stats['total_projects']*100)
                : 0;
            ?>

            <div class="bar-row">

                <div class="bar-label">
                    <span><?= e($status) ?></span>
                    <b><?= $count ?></b>
                </div>

                <div class="track">
                    <span style="width:<?= $percentage ?>%"></span>
                </div>

            </div>

        <?php endforeach; ?>

    </article>

    <article class="glass-card panel">

        <div class="panel-title">
            <div>
                <span class="eyebrow">FINANCE</span>
                <h2>Payment Summary</h2>
            </div>

            <a href="payments/payments.php" class="text-link">
                Details →
            </a>
        </div>

        <div class="finance-number">
            <?= money($stats['paid_total']) ?>
        </div>

        <p class="muted">Total paid amount</p>

        <div class="mini-stat">
            <span>Pending payments</span>
            <strong><?= money($stats['pending_total']) ?></strong>
        </div>

        <div class="mini-stat">
            <span>Pending transactions</span>
            <strong><?= $stats['pending_count'] ?></strong>
        </div>

    </article>

</section>

<section class="glass-card panel">

    <div class="panel-title">
        <div>
            <span class="eyebrow">RECENT ACTIVITY</span>
            <h2>Latest Projects</h2>
        </div>

        <a href="projects/projects.php" class="text-link">
            Manage projects →
        </a>
    </div>

    <div class="table-wrap">

        <table>
            <thead>
                <tr>
                    <th>Project</th>
                    <th>Client</th>
                    <th>Freelancer</th>
                    <th>Due Date</th>
                    <th>Status</th>
                    <th>Progress</th>
                </tr>
            </thead>

            <tbody>

            <?php foreach (array_slice($_SESSION['projects'],0,5) as $p): ?>

                <tr>
                    <td class="primary-cell"><?= e($p['name']) ?></td>
                    <td><?= e($p['client']) ?></td>
                    <td><?= e($p['freelancer']) ?></td>
                    <td><?= e($p['due']) ?></td>

                    <td>
                        <span class="status <?= status_class($p['status']) ?>">
                            <?= e($p['status']) ?>
                        </span>
                    </td>

                    <td>
                        <div class="progress-cell">
                            <div class="track">
                                <span style="width:<?= (int)$p['progress'] ?>%"></span>
                            </div>
                            <small><?= (int)$p['progress'] ?>%</small>
                        </div>
                    </td>
                </tr>

            <?php endforeach; ?>

            </tbody>
        </table>

    </div>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>

