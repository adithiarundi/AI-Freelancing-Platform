
<?php
/**
 * services.php - AI Service Management
 * Matches the SQL Server AISERVICE table.
 */

require_once __DIR__ . '/../includes/functions.php';
require_once __DIR__ . '/../config/database.php';

$errors = [];

$form = [
    'service_id' => '',
    'service_name' => '',
    'category' => '',
    'description' => ''
];

$categories = [
    'Machine Learning',
    'Deep Learning',
    'Natural Language Processing',
    'Computer Vision',
    'Generative AI',
    'Data Analytics',
    'Other'
];

// ---------- POST ACTIONS ----------
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    csrf_check();

    $action = $_POST['action'] ?? '';

    // ---------- DELETE ----------
    if ($action === 'delete') {

        $id = (int)($_POST['service_id'] ?? 0);

        try {

            $stmt = $pdo->prepare(
                'DELETE FROM AISERVICE WHERE serviceID = ?'
            );

            $stmt->execute([$id]);

            flash('AI Service deleted successfully.');

        } catch (PDOException $e) {

            flash(
                'This service cannot be deleted because it is linked to other records.',
                'error'
            );
        }

        redirect('services.php');
    }

    // ---------- CREATE / UPDATE ----------
    if ($action === 'save') {

        $form = [
            'service_id' => trim($_POST['service_id'] ?? ''),
            'service_name' => trim($_POST['service_name'] ?? ''),
            'category' => trim($_POST['category'] ?? ''),
            'description' => trim($_POST['description'] ?? '')
        ];

        if (
            $form['service_name'] === '' ||
            mb_strlen($form['service_name']) > 5000
        ) {
            $errors[] = 'Service name is required (maximum 5000 characters).';
        }

        if (!in_array($form['category'], $categories, true)) {
            $errors[] = 'Please select a valid category.';
        }

        if (mb_strlen($form['description']) > 4000) {
            $errors[] = 'Description cannot exceed 4000 characters.';
        }

        if (!$errors) {

            try {

                if ($form['service_id'] !== '') {

                    $stmt = $pdo->prepare(
                        'UPDATE AISERVICE
                         SET serviceName = ?,
                             description = ?,
                             category = ?
                         WHERE serviceID = ?'
                    );

                    $stmt->execute([
                        $form['service_name'],
                        $form['description'] ?: null,
                        $form['category'],
                        (int)$form['service_id']
                    ]);

                    flash('AI Service updated successfully.');

                } else {

                    $stmt = $pdo->prepare(
                        'INSERT INTO AISERVICE
                            (serviceName, description, category)
                         VALUES (?, ?, ?)'
                    );

                    $stmt->execute([
                        $form['service_name'],
                        $form['description'] ?: null,
                        $form['category']
                    ]);

                    flash('AI Service added successfully.');
                }

                redirect('services.php');

            } catch (PDOException $e) {

                $errors[] = 'A database error occurred. Please check the information and try again.';
            }
        }
    }
}

// ---------- LOAD SERVICE FOR EDITING ----------
elseif (isset($_GET['edit'])) {

    $stmt = $pdo->prepare(
        'SELECT
            serviceID AS service_id,
            serviceName AS service_name,
            description,
            category
         FROM AISERVICE
         WHERE serviceID = ?'
    );

    $stmt->execute([(int)$_GET['edit']]);

    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($row) {
        $form = array_merge($form, $row);
    }
}

// ---------- SEARCH + CATEGORY FILTER ----------
$q = trim($_GET['q'] ?? '');
$cat = $_GET['cat'] ?? '';

$sql = "
    SELECT
        sv.serviceID AS service_id,
        sv.serviceName AS service_name,
        sv.description,
        sv.category,
        (
            SELECT COUNT(*)
            FROM FREELANCER_AISERVICE fs
            WHERE fs.serviceID = sv.serviceID
        ) AS freelancer_count
    FROM AISERVICE sv
    WHERE 1 = 1
";

$params = [];

if ($q !== '') {

    $sql .= ' AND (sv.serviceName LIKE ? OR sv.description LIKE ?)';

    $params[] = "%$q%";
    $params[] = "%$q%";
}

if (in_array($cat, $categories, true)) {

    $sql .= ' AND sv.category = ?';

    $params[] = $cat;
}

$sql .= ' ORDER BY sv.category, sv.serviceName';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);

$services = $stmt->fetchAll(PDO::FETCH_ASSOC);

$editing = $form['service_id'] !== '';

$pageTitle = 'AI Service Management';

require __DIR__ . '/../includes/header.php';
?>

<h1>AI Service Management</h1>

<p class="sub">
    Maintain the AI services offered on the platform.
</p>

<?php if ($errors): ?>

    <div class="alert error">
        <ul>
            <?php foreach ($errors as $e): ?>
                <li><?= h($e) ?></li>
            <?php endforeach; ?>
        </ul>
    </div>

<?php endif; ?>

<section class="card" style="margin-top:18px">

    <h2>
        <?= $editing ? 'Edit Service #' . h($form['service_id']) : 'Add New Service' ?>
    </h2>

    <form method="post" action="services.php">

        <?= csrf_field() ?>

        <input type="hidden" name="action" value="save">

        <input
            type="hidden"
            name="service_id"
            value="<?= h($form['service_id']) ?>"
        >

        <div class="grid">

            <div>
                <label for="service_name">Service Name *</label>

                <input
                    type="text"
                    id="service_name"
                    name="service_name"
                    maxlength="5000"
                    required
                    value="<?= h($form['service_name']) ?>"
                >
            </div>

            <div>
                <label for="category">Category *</label>

                <select id="category" name="category" required>

                    <option value="">-- Select --</option>

                    <?php foreach ($categories as $c): ?>

                        <option
                            value="<?= h($c) ?>"
                            <?= $form['category'] === $c ? 'selected' : '' ?>
                        >
                            <?= h($c) ?>
                        </option>

                    <?php endforeach; ?>

                </select>
            </div>

            <div class="full">

                <label for="description">Description</label>

                <textarea
                    id="description"
                    name="description"
                    maxlength="4000"
                ><?= h($form['description']) ?></textarea>

            </div>

        </div>

        <p class="actions" style="margin-top:14px">

            <button class="btn" type="submit">
                <?= $editing ? 'Update Service' : 'Add Service' ?>
            </button>

            <?php if ($editing): ?>
                <a class="btn sec" href="services.php">Cancel</a>
            <?php endif; ?>

        </p>

    </form>

</section>

<section class="card">

    <h2>All Services (<?= count($services) ?>)</h2>

    <form class="filter" method="get" action="services.php">

        <input
            type="text"
            name="q"
            placeholder="Search services..."
            value="<?= h($q) ?>"
        >

        <select name="cat">

            <option value="">All categories</option>

            <?php foreach ($categories as $c): ?>

                <option
                    value="<?= h($c) ?>"
                    <?= $cat === $c ? 'selected' : '' ?>
                >
                    <?= h($c) ?>
                </option>

            <?php endforeach; ?>

        </select>

        <button class="btn sec" type="submit">Filter</button>

        <a class="btn sec" href="services.php">Reset</a>

    </form>

    <div class="table-wrap">

        <table>

            <thead>
                <tr>
                    <th>ID</th>
                    <th>Service</th>
                    <th>Category</th>
                    <th>Freelancers Offering</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <?php if (!$services): ?>

                    <tr>
                        <td colspan="5" class="empty">No services found.</td>
                    </tr>

                <?php endif; ?>

                <?php foreach ($services as $sv): ?>

                    <tr>

                        <td><?= (int)$sv['service_id'] ?></td>

                        <td>
                            <strong><?= h($sv['service_name']) ?></strong>
                            <br>
                            <small><?= h($sv['description']) ?></small>
                        </td>

                        <td><?= h($sv['category']) ?></td>

                        <td><?= (int)$sv['freelancer_count'] ?></td>

                        <td class="actions">

                            <a
                                class="btn sm sec"
                                href="services.php?edit=<?= (int)$sv['service_id'] ?>"
                            >
                                Edit
                            </a>

                            <form
                                method="post"
                                action="services.php"
                                onsubmit="return confirm('Delete this service?');"
                            >

                                <?= csrf_field() ?>

                                <input
                                    type="hidden"
                                    name="action"
                                    value="delete"
                                >

                                <input
                                    type="hidden"
                                    name="service_id"
                                    value="<?= (int)$sv['service_id'] ?>"
                                >

                                <button class="btn sm danger" type="submit">
                                    Delete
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
