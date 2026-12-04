<?php
// Member 04 : Chavini Dinisha
session_start();
require_once __DIR__ . '/../includes/data.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['update_review'])) {

    $id = (int)$_POST['id'];
    $status = $_POST['status'] ?? '';

    if (in_array($status, ['Published','Pending','Hidden'], true)) {

        foreach ($_SESSION['reviews'] as &$r) {

            if ($r['id'] === $id) {
                $r['status'] = $status;
                break;
            }
        }

        unset($r);
    }

    header('Location: reviews.php?updated=1');
    exit;
}

$pageTitle = 'Ratings & Reviews';
$activePage = 'reviews';

require __DIR__ . '/../includes/header.php';

$all = $_SESSION['reviews'];

$average = count($all)
    ? array_sum(array_column($all,'rating')) / count($all)
    : 0;

$published = count(array_filter($all, fn($r) => $r['status'] === 'Published'));

$pending = count(array_filter($all, fn($r) => $r['status'] === 'Pending'));
?>

<section class="page-heading">

    <div>
        <span class="eyebrow">CLIENT FEEDBACK</span>
        <h1>Ratings & Reviews</h1>
        <p>Monitor customer feedback and manage reviews.</p>
    </div>

    <span class="date-chip">
        <?= count($all) ?> Reviews
    </span>

</section>

<?php if (isset($_GET['updated'])): ?>
    <div class="alert">Review successfully updated!</div>
<?php endif; ?>

<section class="stats-grid">

    <article class="glass-card stat-card">
        <span class="stat-icon gold">★</span>
        <p>Average Rating</p>
        <strong><?= number_format($average,1) ?>/5</strong>
        <small>Average customer rating</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon mint">✓</span>
        <p>Published Reviews</p>
        <strong><?= $published ?></strong>
        <small>Visible feedback</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon violet">◷</span>
        <p>Pending Reviews</p>
        <strong><?= $pending ?></strong>
        <small>Awaiting moderation</small>
    </article>

    <article class="glass-card stat-card">
        <span class="stat-icon blue">▤</span>
        <p>Total Reviews</p>
        <strong><?= count($all) ?></strong>
        <small>All feedback records</small>
    </article>

</section>

<div class="toolbar">

    <input type="search"
           class="search-input"
           placeholder="Search reviews..."
           data-search="#review-grid">

</div>

<section class="review-grid" id="review-grid">

    <?php foreach ($all as $r): ?>

        <article class="glass-card review-card" data-card>

            <div class="review-top">

                <div>
                    <div class="review-name">
                        <?= e($r['reviewer']) ?>
                    </div>

                    <div class="review-project">
                        <?= e($r['project']) ?>
                    </div>
                </div>

                <span class="status <?= status_class($r['status']) ?>">
                    <?= e($r['status']) ?>
                </span>

            </div>

            <div class="stars">

                <?= str_repeat('★',$r['rating']) ?>
                <?= str_repeat('☆',5-$r['rating']) ?>

                <small><?= $r['rating'] ?>/5</small>

            </div>

            <p class="review-comment">
                "<?= e($r['comment']) ?>"
            </p>

            <div class="review-meta">

                <span>
                    For <?= e($r['freelancer']) ?>
                    · <?= e($r['date']) ?>
                </span>

                <form method="post" class="inline-form">

                    <input type="hidden"
                           name="id"
                           value="<?= $r['id'] ?>">

                    <select name="status" class="filter-select">

                        <?php foreach (['Published','Pending','Hidden'] as $s): ?>

                            <option <?= $r['status']===$s?'selected':'' ?>>
                                <?= $s ?>
                            </option>

                        <?php endforeach; ?>

                    </select>

                    <button name="update_review"
                            value="1"
                            class="btn btn-small">
                        Save
                    </button>

                </form>

            </div>

        </article>

    <?php endforeach; ?>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>
