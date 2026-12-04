<?php
// Member 04 : Chavini Dinisha
session_start();
require_once __DIR__ . '/../includes/data.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_payment'])) {

    $id = $_POST['id'] ?? '';
    $status = $_POST['status'] ?? '';

    if (in_array($status, ['Pending','Paid','Failed'], true)) {

        foreach ($_SESSION['payments'] as &$p) {

            if ($p['id'] === $id) {
                $p['status'] = $status;
                break;
            }
        }

        unset($p);
    }

    header('Location: payments.php?updated=1');
    exit;
}

$pageTitle = 'Payments';
$activePage = 'payments';

require __DIR__ . '/../includes/header.php';

$paid = array_filter($_SESSION['payments'], fn($p) => $p['status'] === 'Paid');

$pending = array_filter($_SESSION['payments'], fn($p) => $p['status'] === 'Pending');
?>

<section class="page-heading">
    <div>
        <span class="eyebrow">FINANCIAL OPERATIONS</span>
        <h1>Payment Management</h1>
        <p>Review transactions and manage payment statuses.</p>
    </div>

    <span class="date-chip">
        <?= count($_SESSION['payments']) ?> Transactions
    </span>
</section>

<?php if (isset($_GET['updated'])): ?>
    <div class="alert">Payment status successfully updated!</div>
<?php endif; ?>

<section class="stats-grid">

    <article class="glass-card stat-card">
        <span class="stat-icon mint">✓</span>
        <p>Paid Transactions</p>
        <strong><?= count($paid) ?></strong>
        <small><?= money(array_sum(array_column($paid,'amount'))) ?></small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon gold">◷</span>
        <p>Pending Transactions</p>
        <strong><?= count($pending) ?></strong>
        <small><?= money(array_sum(array_column($pending,'amount'))) ?></small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon violet">⇄</span>
        <p>Total Transactions</p>
        <strong><?= count($_SESSION['payments']) ?></strong>
        <small>All payment records</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon blue">LKR</span>
        <p>Total Transaction Value</p>
        <strong><?= money(array_sum(array_column($_SESSION['payments'],'amount'))) ?></strong>
        <small>All statuses included</small>
    </article>

</section>

<div class="toolbar">

    <input type="search"
           class="search-input"
           placeholder="Search payments..."
           data-search="#payment-table">

    <select class="filter-select"
            data-filter
            data-target="#payment-table">

        <option value="all">All Statuses</option>
        <option>Paid</option>
        <option>Pending</option>
        <option>Failed</option>

    </select>

</div>

<section class="glass-card panel">

    <div class="table-wrap">

        <table id="payment-table">

            <thead>
                <tr>
                    <th>Payment ID</th>
                    <th>Project</th>
                    <th>Payer</th>
                    <th>Date</th>
                    <th>Method</th>
                    <th>Amount</th>
                    <th>Status</th>
                    <th>Manage</th>
                </tr>
            </thead>

            <tbody>

            <?php foreach ($_SESSION['payments'] as $p): ?>

                <tr data-row data-status="<?= e($p['status']) ?>">

                    <td class="primary-cell"><?= e($p['id']) ?></td>

                    <td><?= e($p['project']) ?></td>

                    <td><?= e($p['payer']) ?></td>

                    <td><?= e($p['date']) ?></td>

                    <td><?= e($p['method']) ?></td>

                    <td class="primary-cell"><?= money($p['amount']) ?></td>

                    <td>
                        <span class="status <?= status_class($p['status']) ?>">
                            <?= e($p['status']) ?>
                        </span>
                    </td>

                    <td>

                        <form method="post" class="inline-form">

                            <input type="hidden"
                                   name="id"
                                   value="<?= e($p['id']) ?>">

                            <select name="status" class="filter-select">

                                <?php foreach (['Pending','Paid','Failed'] as $s): ?>

                                    <option <?= $p['status']===$s?'selected':'' ?>>
                                        <?= $s ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>

                            <button name="update_payment"
                                    value="1"
                                    class="btn btn-small">
                                Save
                            </button>

                        </form>

                    </td>

                </tr>

            <?php endforeach; ?>

            </tbody>

        </table>

    </div>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>
