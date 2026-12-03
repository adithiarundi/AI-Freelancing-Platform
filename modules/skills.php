
<?php
/**
 * skills.php - AI Skill Management
 * Matches the SQL Server AISKILL table.
 */

require_once __DIR__ . '/../includes/functions.php';
require_once __DIR__ . '/../config/database.php';

$errors = [];

// Database category columns and their display labels
$skillCategoryColumns = [
    'GenAI' => 'Generative AI',
    'ML' => 'Machine Learning',
    'DL' => 'Deep Learning',
    'NLP' => 'Natural Language Processing',
    'ComputerVision' => 'Computer Vision',
    'DataAnalytics' => 'Data Analytics'
];

$form = [
    'skill_id' => '',
    'skill_name' => '',
    'categories' => []
];

// ---------- DELETE ----------
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();

    $action = $_POST['action'] ?? '';

    if ($action === 'delete') {
        $id = (int)($_POST['skill_id'] ?? 0);

        try {
            $stmt = $pdo->prepare(
                'DELETE FROM AISKILL WHERE skillID = ?'
            );

            $stmt->execute([$id]);

            flash('Skill deleted successfully.');

        } catch (PDOException $e) {
            flash(
                'This skill is linked to projects or freelancers and cannot be deleted.',
                'error'
            );
        }

        redirect('skills.php');
    }

    // ---------- CREATE / UPDATE ----------
    if ($action === 'save') {

        $form = [
            'skill_id' => trim($_POST['skill_id'] ?? ''),
            'skill_name' => trim($_POST['skill_name'] ?? ''),
            'categories' => $_POST['categories'] ?? []
        ];

        if (
            $form['skill_name'] === '' ||
            mb_strlen($form['skill_name']) > 5000
        ) {
            $errors[] = 'Skill name is required (maximum 5000 characters).';
        }

        if (!is_array($form['categories'])) {
            $form['categories'] = [];
            $errors[] = 'Invalid category selection.';
        }

        // Only accept the six category columns defined above
        $form['categories'] = array_values(
            array_intersect(
                $form['categories'],
                array_keys($skillCategoryColumns)
            )
        );

        if (!$form['categories']) {
            $errors[] = 'Please select at least one AI skill category.';
        }

        if (!$errors) {
            // Convert selected categories into BIT values (1 or 0)
            $flags = [];

            foreach ($skillCategoryColumns as $column => $label) {
                $flags[$column] = in_array(
                    $column,
                    $form['categories'],
                    true
                ) ? 1 : 0;
            }

            try {
                if ($form['skill_id'] !== '') {

                    $stmt = $pdo->prepare(
                        'UPDATE AISKILL
                         SET skillName = ?,
                             GenAI = ?,
                             ML = ?,
                             DL = ?,
                             NLP = ?,
                             ComputerVision = ?,
                             DataAnalytics = ?
                         WHERE skillID = ?'
                    );

                    $stmt->execute([
                        $form['skill_name'],
                        $flags['GenAI'],
                        $flags['ML'],
                        $flags['DL'],
                        $flags['NLP'],
                        $flags['ComputerVision'],
                        $flags['DataAnalytics'],
                        (int)$form['skill_id']
                    ]);

                    flash('Skill updated successfully.');

                } else {

                    $stmt = $pdo->prepare(
                        'INSERT INTO AISKILL
                            (skillName, GenAI, ML, DL, NLP,
                             ComputerVision, DataAnalytics)
                         VALUES (?, ?, ?, ?, ?, ?, ?)'
                    );

                    $stmt->execute([
                        $form['skill_name'],
                        $flags['GenAI'],
                        $flags['ML'],
                        $flags['DL'],
                        $flags['NLP'],
                        $flags['ComputerVision'],
                        $flags['DataAnalytics']
                    ]);

                    flash('Skill added successfully.');
                }

                redirect('skills.php');

            } catch (PDOException $e) {
                $errors[] = 'A database error occurred. Please check the information and try again.';
            }
        }
    }
}

// ---------- LOAD SKILL FOR EDITING ----------
elseif (isset($_GET['edit'])) {

    $stmt = $pdo->prepare(
        'SELECT *
         FROM AISKILL
         WHERE skillID = ?'
    );

    $stmt->execute([(int)$_GET['edit']]);

    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($row) {

        $form['skill_id'] = $row['skillID'];
        $form['skill_name'] = $row['skillName'];

        foreach ($skillCategoryColumns as $column => $label) {
            if ((int)$row[$column] === 1) {
                $form['categories'][] = $column;
            }
        }
    }
}

// ---------- SEARCH + CATEGORY FILTER ----------
$q = trim($_GET['q'] ?? '');
$cat = $_GET['cat'] ?? '';

$sql = "
    SELECT
        s.*,
        (
            SELECT COUNT(*)
            FROM PROJECT_AISKILL pa
            WHERE pa.skillID = s.skillID
        ) AS usage_count
    FROM AISKILL s
    WHERE 1 = 1
";

$params = [];

if ($q !== '') {
    $sql .= ' AND s.skillName LIKE ?';
    $params[] = "%$q%";
}

// Category is selected only from our predefined column names
if (array_key_exists($cat, $skillCategoryColumns)) {
    $sql .= " AND s.[$cat] = 1";
}

$sql .= ' ORDER BY s.skillName';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);

$skills = $stmt->fetchAll(PDO::FETCH_ASSOC);

$editing = $form['skill_id'] !== '';
$pageTitle = 'AI Skill Management';

require __DIR__ . '/../includes/header.php';
?>

<h1>AI Skill Management</h1>

<p class="sub">
    Maintain the catalogue of AI skills that freelancers offer and projects require.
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
        <?= $editing ? 'Edit Skill #' . h($form['skill_id']) : 'Add New Skill' ?>
    </h2>

    <form method="post" action="skills.php">

        <?= csrf_field() ?>

        <input type="hidden" name="action" value="save">

        <input
            type="hidden"
            name="skill_id"
            value="<?= h($form['skill_id']) ?>"
        >

        <div class="grid">

            <div class="full">
                <label for="skill_name">Skill Name *</label>

                <input
                    type="text"
                    id="skill_name"
                    name="skill_name"
                    maxlength="5000"
                    required
                    value="<?= h($form['skill_name']) ?>"
                >
            </div>

            <div class="full">
                <label>AI Skill Categories *</label>

                <p>Select all categories that apply:</p>

                <?php foreach ($skillCategoryColumns as $column => $label): ?>

                    <label>
                        <input
                            type="checkbox"
                            name="categories[]"
                            value="<?= h($column) ?>"
                            <?= in_array($column, $form['categories'], true) ? 'checked' : '' ?>
                        >

                        <?= h($label) ?>
                    </label>

                <?php endforeach; ?>

            </div>

        </div>

        <p class="actions" style="margin-top:14px">

            <button class="btn" type="submit">
                <?= $editing ? 'Update Skill' : 'Add Skill' ?>
            </button>

            <?php if ($editing): ?>
                <a class="btn sec" href="skills.php">Cancel</a>
            <?php endif; ?>

        </p>

    </form>

</section>

<section class="card">

    <h2>All Skills (<?= count($skills) ?>)</h2>

    <form class="filter" method="get" action="skills.php">

        <input
            type="text"
            name="q"
            placeholder="Search skills..."
            value="<?= h($q) ?>"
        >

        <select name="cat">

            <option value="">All categories</option>

            <?php foreach ($skillCategoryColumns as $column => $label): ?>

                <option
                    value="<?= h($column) ?>"
                    <?= $cat === $column ? 'selected' : '' ?>
                >
                    <?= h($label) ?>
                </option>

            <?php endforeach; ?>

        </select>

        <button class="btn sec" type="submit">Filter</button>

        <a class="btn sec" href="skills.php">Reset</a>

    </form>

    <div class="table-wrap">

        <table>

            <thead>
                <tr>
                    <th>ID</th>
                    <th>Skill</th>
                    <th>Categories</th>
                    <th>Used in Projects</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <?php if (!$skills): ?>
                    <tr>
                        <td colspan="5" class="empty">No skills found.</td>
                    </tr>
                <?php endif; ?>

                <?php foreach ($skills as $s): ?>

                    <tr>

                        <td><?= (int)$s['skillID'] ?></td>

                        <td>
                            <strong><?= h($s['skillName']) ?></strong>
                        </td>

                        <td>
                            <?php
                            $selectedLabels = [];

                            foreach ($skillCategoryColumns as $column => $label) {
                                if ((int)$s[$column] === 1) {
                                    $selectedLabels[] = $label;
                                }
                            }

                            echo h(implode(', ', $selectedLabels));
                            ?>
                        </td>

                        <td><?= (int)$s['usage_count'] ?></td>

                        <td class="actions">

                            <a
                                class="btn sm sec"
                                href="skills.php?edit=<?= (int)$s['skillID'] ?>"
                            >
                                Edit
                            </a>

                            <form
                                method="post"
                                action="skills.php"
                                onsubmit="return confirm('Delete this skill?');"
                            >

                                <?= csrf_field() ?>

                                <input
                                    type="hidden"
                                    name="action"
                                    value="delete"
                                >

                                <input
                                    type="hidden"
                                    name="skill_id"
                                    value="<?= (int)$s['skillID'] ?>"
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
