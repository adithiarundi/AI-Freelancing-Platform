<?php
// Member 04 : Chavini Dinisha
session_start();
require_once __DIR__ . '/../includes/data.php';

$pageTitle = 'Reports';
$activePage = 'reports';

require __DIR__ . '/../includes/header.php';

$stats = get_dashboard_stats();

$projects = $_SESSION['projects'];
$payments = $_SESSION['payments'];
$reviews = $_SESSION['reviews'];

$projectLabels = ['Pending','In Progress','Review','Completed','On Hold'];

$maxProjects = max(1, max($stats['project_statuses']));

$paymentLabels = ['Paid','Pending','Failed'];
$paymentCounts = [];

foreach ($paymentLabels as $s) {
    $paymentCounts[$s] = count(
        array_filter($payments, fn($p) => $p['status'] === $s)
    );
}

$maxPayments = max(1, max($paymentCounts));
?>

<section class="page-heading">

    <div>
        <span class="eyebrow">INSIGHTS & ANALYTICS</span>
        <h1>Reporting Dashboard</h1>
        <p>Monitor platform performance and operational activities.</p>
    </div>

    <button class="btn" onclick="window.print()">
        Print Report
    </button>

</section>

<section class="stats-grid">

    <article class="glass-card stat-card">
        <span class="stat-icon blue">▦</span>
        <p>Projects Tracked</p>
        <strong><?= count($projects) ?></strong>
        <small>All project statuses</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon mint">✓</span>
        <p>Completed Projects</p>
        <strong><?= $stats['project_statuses']['Completed'] ?></strong>
        <small>Successfully completed</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon violet">↗</span>
        <p>Paid Value</p>
        <strong><?= money($stats['paid_total']) ?></strong>
        <small>Successful transactions</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon gold">★</span>
        <p>Average Rating</p>
        <strong><?= number_format($stats['average_rating'],1) ?>/5</strong>
        <small><?= count($reviews) ?> reviews</small>
    </article>

</section>

<section class="report-grid">

    <article class="glass-card chart-card">

        <div class="panel-title">
            <div>
                <span class="eyebrow">DELIVERY</span>
                <h2>Projects by Status</h2>
            </div>
        </div>

        <div class="chart-bars">

            <?php foreach ($projectLabels as $s): ?>

                <?php
                $n = $stats['project_statuses'][$s];
                $height = $n ? max(7,round($n/$maxProjects*100)) : 3;
                ?>

                <div class="chart-column">

                    <span><?= $n ?></span>

                    <i style="height:<?= $height ?>%"></i>

                </div>

            <?php endforeach; ?>

        </div>

        <div class="chart-labels">

            <?php foreach ($projectLabels as $s): ?>
                <span><?= e($s) ?></span>
            <?php endforeach; ?>

        </div>

    </article>

    <article class="glass-card chart-card">

        <div class="panel-title">
            <div>
                <span class="eyebrow">FINANCE</span>
                <h2>Payments by Status</h2>
            </div>
        </div>

        <div class="chart-bars">

            <?php foreach ($paymentLabels as $s): ?>

                <?php
                $n = $paymentCounts[$s];
                $height = $n ? max(7,round($n/$maxPayments*100)) : 3;
                ?>

                <div class="chart-column">

                    <span><?= $n ?></span>

                    <i style="height:<?= $height ?>%"></i>

                </div>

            <?php endforeach; ?>

        </div>

        <div class="chart-labels">

            <?php foreach ($paymentLabels as $s): ?>
                <span><?= e($s) ?></span>
            <?php endforeach; ?>

        </div>

    </article>

</section>

<section class="glass-card panel">

    <div class="panel-title">
        <div>
            <span class="eyebrow">FINANCIAL DETAIL</span>
            <h2>Payment Summary</h2>
        </div>
    </div>

    <div class="table-wrap">

        <table>

            <thead>
                <tr>
                    <th>Status</th>
                    <th>Transactions</th>
                    <th>Total Amount</th>
                </tr>
            </thead>

            <tbody>

            <?php foreach ($paymentLabels as $s): ?>

                <?php
                $items = array_filter(
                    $payments,
                    fn($p) => $p['status'] === $s
                );
                ?>

                <tr>

                    <td>
                        <span class="status <?= status_class($s) ?>">
                            <?= e($s) ?>
                        </span>
                    </td>

                    <td><?= count($items) ?></td>

                    <td class="primary-cell">
                        <?= money(array_sum(array_column($items,'amount'))) ?>
                    </td>

                </tr>

            <?php endforeach; ?>

            </tbody>

        </table>

    </div>

</section>

<section class="glass-card panel">

    <div class="panel-title">
        <div>
            <span class="eyebrow">CUSTOMER FEEDBACK</span>
            <h2>Rating Distribution</h2>
        </div>
    </div>

    <?php for ($i=5; $i>=1; $i--): ?>

        <?php
        $count = count(array_filter(
            $reviews,
            fn($r) => $r['rating'] === $i
        ));

        $percentage = count($reviews)
            ? round($count/count($reviews)*100)
            : 0;
        ?>

        <div class="bar-row">

            <div class="bar-label">
                <span><?= $i ?> Stars</span>
                <b><?= $count ?></b>
            </div>

            <div class="track">
                <span style="width:<?= $percentage ?>%"></span>
            </div>

        </div>

    <?php endfor; ?>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>
