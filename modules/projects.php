
<?php
/**
 * projects.php - Project posting (Create, Read, Update, Delete + filters).
 * Only projects with status 'Open' can be edited or deleted.
 */

require_once __DIR__ . '/../includes/functions.php';
require_once __DIR__ . '/../config/database.php';

$errors = [];

$statuses = ['Open', 'In Progress', 'Completed', 'Canceled'];

$form = [
    'project_id' => '',
    'client_id' => '',
    'title' => '',
    'description' => '',
    'budget' => '',
    'deadline' => '',
    'status' => 'Open'
];

/** Returns the status of a project, or null if it does not exist. */
function project_status(PDO $pdo, int $id): ?string
{
    $stmt = $pdo->prepare(
        'SELECT status FROM PROJECT WHERE projectID = ?'
    );

    $stmt->execute([$id]);
    $status = $stmt->fetchColumn();

    return $status === false ? null : (string)$status;
}

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    csrf_check();

    $action = $_POST['action'] ?? '';

    // ---------- DELETE ----------
    
// ---------- DELETE ----------
    if ($action === 'delete') {
        $id = (int)($_POST['project_id'] ?? 0);

        if ($id <= 0) {
            flash('Invalid project selected.', 'error');
            redirect('projects.php');
        }

        if (!is_open_project_status(project_status($pdo, $id))) {
            flash('Only projects with status "Open" can be deleted.', 'error');
            redirect('projects.php');
        }
    

        try {
            $pdo->beginTransaction();

        // Delete related AI skill records first.
            $stmt = $pdo->prepare(
                'DELETE FROM PROJECT_AISKILL WHERE projectID = ?'
            );
            $stmt->execute([$id]);

        // Delete related project requirements.
            $stmt = $pdo->prepare(
                'DELETE FROM PROJECT_REQUIREMENT WHERE projectID = ?'
            );
            $stmt->execute([$id]);

        // Finally, delete the project itself.
            $stmt = $pdo->prepare(
                "DELETE FROM PROJECT
                WHERE projectID = ?
                AND UPPER(LTRIM(RTRIM(status))) = 'OPEN'"
            );
            $stmt->execute([$id]);

            if ($stmt->rowCount() !== 1) {
                throw new RuntimeException('The project could not be deleted.');
            }

            $pdo->commit();

            flash('Project and its related requirements and AI skills deleted successfully.');

        } catch (Throwable $e) {
            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            flash(
                'Unable to delete this project. It may have other related records.',
                'error'
            );
        }
    
        redirect('projects.php');
    }


    // ---------- CREATE / UPDATE ----------
    if ($action === 'save') {
        $form = [
            'project_id' => trim($_POST['project_id'] ?? ''),
            'client_id' => trim($_POST['client_id'] ?? ''),
            'title' => trim($_POST['title'] ?? ''),
            'description' => trim($_POST['description'] ?? ''),
            'budget' => trim($_POST['budget'] ?? ''),
            'deadline' => trim($_POST['deadline'] ?? ''),
            'status' => trim($_POST['status'] ?? 'Open')
        ];

        $isUpdate = $form['project_id'] !== '';

        // Only currently Open projects may be updated.
        if (
            $isUpdate &&
            !is_open_project_status(
                project_status($pdo, (int)$form['project_id'])
            )
        ) {
            $errors[] = 'Only projects with status "Open" can be edited.';
        }

        if (!in_array($form['status'], $statuses, true)) {
            $errors[] = 'Please select a valid project status.';
        }

        if (filter_var($form['client_id'], FILTER_VALIDATE_INT) === false) {
            $errors[] = 'Please select a valid client.';
        }

        if ($form['title'] === '' || mb_strlen($form['title']) > 150) {
            $errors[] = 'Title is required (maximum 150 characters).';
        }

        if ($form['description'] === '') {
            $errors[] = 'Description is required.';
        }

        if (
            !is_numeric($form['budget']) ||
            (float)$form['budget'] <= 0 ||
            (float)$form['budget'] > 9999999999.99
        ) {
            $errors[] = 'Budget must be a valid number greater than 0.';
        }

        $d = DateTime::createFromFormat('Y-m-d', $form['deadline']);

        if (!$d || $d->format('Y-m-d') !== $form['deadline']) {
            $errors[] = 'Please enter a valid deadline.';
        } elseif (!$isUpdate && $form['deadline'] < date('Y-m-d')) {
            $errors[] = 'Deadline cannot be in the past.';
        }

        if (!$errors) {
            try {
                if ($isUpdate) {
                    $stmt = $pdo->prepare(
                        "UPDATE PROJECT
                         SET clientID = ?,
                             title = ?,
                             description = ?,
                             budget = ?,
                             deadline = ?,
                             status = ?
                         WHERE projectID = ?
                           AND UPPER(LTRIM(RTRIM(status))) = 'OPEN'"
                    );

                    $stmt->execute([
                        (int)$form['client_id'],
                        $form['title'],
                        $form['description'],
                        (float)$form['budget'],
                        $form['deadline'],
                        $form['status'],
                        (int)$form['project_id']
                    ]);

                    if ($stmt->rowCount() > 0) {
                        flash('Project updated successfully.');
                    } else {
                        flash('No project was updated. It may no longer have Open status.', 'error');
                    }

                    redirect(
                        'project_view.php?id=' . (int)$form['project_id']
                    );

                } else {
                    $stmt = $pdo->prepare(
                        "INSERT INTO PROJECT
                            (clientID, title, description, deadline, budget, status)
                         OUTPUT INSERTED.projectID
                         VALUES (?, ?, ?, ?, ?, ?)"
                    );

                    $stmt->execute([
                        (int)$form['client_id'],
                        $form['title'],
                        $form['description'],
                        $form['deadline'],
                        (float)$form['budget'],
                        $form['status']
                    ]);

                    $newId = $stmt->fetchColumn();

                    flash('Project posted. Now add its skill requirements.');

                    redirect('project_view.php?id=' . (int)$newId);
                }

            } catch (PDOException $e) {
                $errors[] = 'A database error occurred. Please check the entered information and try again.';
            }
        }
    }

} elseif (isset($_GET['edit'])) {

    $stmt = $pdo->prepare(
        "SELECT
            projectID AS project_id,
            clientID AS client_id,
            title,
            description,
            budget,
            deadline,
            status
         FROM PROJECT
         WHERE projectID = ?"
    );

    $stmt->execute([(int)$_GET['edit']]);
    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($row && is_open_project_status($row['status'])) {
        $form = array_merge($form, $row);
    } elseif ($row) {
        flash('Only projects with status "Open" can be edited.', 'error');
        redirect('projects.php');
    }
}

// ---------- LOOKUP DATA FOR THE FORM ----------
$clients = get_clients($pdo);

// ---------- LIST: SEARCH + STATUS FILTER ----------
$q = trim($_GET['q'] ?? '');
$statusFilter = $_GET['status'] ?? '';

$sql = "
    SELECT
        p.projectID AS project_id,
        p.title,
        p.budget,
        p.deadline,
        p.status,
        CONCAT(u.Fname, ' ', u.Lname) AS client_name,
        (
            SELECT COUNT(*)
            FROM PROJECT_REQUIREMENT r
            WHERE r.projectID = p.projectID
        ) AS req_count
    FROM PROJECT p
    INNER JOIN CLIENT c
        ON c.UserID = p.clientID
    INNER JOIN [USER] u
        ON u.UserID = c.UserID
    WHERE 1 = 1
";

$params = [];

if ($q !== '') {
    $sql .= " AND (
        p.title LIKE ?
        OR u.Fname LIKE ?
        OR u.Lname LIKE ?
    )";

    $params[] = "%$q%";
    $params[] = "%$q%";
    $params[] = "%$q%";
}

if (in_array($statusFilter, $statuses, true)) {
    $sql .= ' AND p.status = ?';
    $params[] = $statusFilter;
}

$sql .= ' ORDER BY p.postDate DESC, p.projectID DESC';

$stmt = $pdo->prepare($sql);
$stmt->execute($params);

$projects = $stmt->fetchAll(PDO::FETCH_ASSOC);

$editing = $form['project_id'] !== '';

$pageTitle = 'Project Posting';

require __DIR__ . '/../includes/header.php';
?>

<h1>Projects</h1>

<p class="sub">
    Clients post AI projects here. Open a project to manage its skill requirements.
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
        <?= $editing ? 'Edit Project #' . h($form['project_id']) : 'Post New Project' ?>
    </h2>

    <form method="post" action="projects.php">

        <?= csrf_field() ?>

        <input type="hidden" name="action" value="save">

        <input
            type="hidden"
            name="project_id"
            value="<?= h($form['project_id']) ?>"
        >

        <div class="grid">

            <div>
                <label for="client_id">Client *</label>

                <select id="client_id" name="client_id" required>
                    <option value="">-- Select client --</option>

                    <?php foreach ($clients as $c): ?>
                        <option
                            value="<?= (int)$c['client_id'] ?>"
                            <?= (string)$form['client_id'] === (string)$c['client_id'] ? 'selected' : '' ?>
                        >
                            <?= h($c['client_name']) ?>
                        </option>
                    <?php endforeach; ?>

                </select>
            </div>

            <div>
                <label for="status">Project Status *</label>

                <select id="status" name="status" required>
                    <?php foreach ($statuses as $s): ?>
                        <option
                            value="<?= h($s) ?>"
                            <?= $form['status'] === $s ? 'selected' : '' ?>
                        >
                            <?= h($s) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="full">
                <label for="title">Project Title *</label>

                <input
                    type="text"
                    id="title"
                    name="title"
                    maxlength="150"
                    required
                    value="<?= h($form['title']) ?>"
                >
            </div>

            <div>
                <label for="budget">Budget (USD) *</label>

                <input
                    type="number"
                    id="budget"
                    name="budget"
                    min="0.01"
                    step="0.01"
                    required
                    value="<?= h($form['budget']) ?>"
                >
            </div>

            <div>
                <label for="deadline">Deadline *</label>

                <input
                    type="date"
                    id="deadline"
                    name="deadline"
                    required
                    value="<?= h($form['deadline']) ?>"
                >
            </div>

            <div class="full">
                <label for="description">Description *</label>

                <textarea
                    id="description"
                    name="description"
                    required
                ><?= h($form['description']) ?></textarea>
            </div>

        </div>

        <p class="actions" style="margin-top:14px">

            <button class="btn" type="submit">
                <?= $editing ? 'Update Project' : 'Post Project' ?>
            </button>

            <?php if ($editing): ?>
                <a class="btn sec" href="projects.php">Cancel</a>
            <?php endif; ?>

        </p>

    </form>
</section>

<section class="card">

    <h2>All Projects (<?= count($projects) ?>)</h2>

    <form class="filter" method="get" action="projects.php">

        <input
            type="text"
            name="q"
            placeholder="Search title or client..."
            value="<?= h($q) ?>"
        >

        <select name="status">
            <option value="">All statuses</option>

            <?php foreach ($statuses as $s): ?>
                <option
                    value="<?= h($s) ?>"
                    <?= $statusFilter === $s ? 'selected' : '' ?>
                >
                    <?= h($s) ?>
                </option>
            <?php endforeach; ?>

        </select>

        <button class="btn sec" type="submit">Filter</button>

        <a class="btn sec" href="projects.php">Reset</a>

    </form>

    <div class="table-wrap">

        <table>

            <thead>
                <tr>
                    <th>ID</th>
                    <th>Title</th>
                    <th>Client</th>
                    <th>Budget</th>
                    <th>Deadline</th>
                    <th>Status</th>
                    <th>Reqs</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <?php if (!$projects): ?>
                    <tr>
                        <td colspan="8" class="empty">No projects found.</td>
                    </tr>
                <?php endif; ?>

                <?php foreach ($projects as $p): ?>

                    <tr>

                        <td><?= (int)$p['project_id'] ?></td>

                        <td>
                            <strong><?= h($p['title']) ?></strong>
                        </td>

                        <td><?= h($p['client_name']) ?></td>

                        <td>
                            $<?= number_format((float)$p['budget'], 2) ?>
                        </td>

                        <td><?= h($p['deadline']) ?></td>

                        <td>
                            <span class="badge b-<?= h(str_replace(' ', '-', $p['status'])) ?>">
                                <?= h($p['status']) ?>
                            </span>
                        </td>

                        <td><?= (int)$p['req_count'] ?></td>

                        <td class="actions">

                            <a
                                class="btn sm"
                                href="project_view.php?id=<?= (int)$p['project_id'] ?>"
                            >
                                View
                            </a>

                            <?php if (is_open_project_status($p['status'])): ?>

                                <a
                                    class="btn sm sec"
                                    href="projects.php?edit=<?= (int)$p['project_id'] ?>"
                                >
                                    Edit
                                </a>

                                <form
                                    method="post"
                                    action="projects.php"
                                    onsubmit="return confirm('Delete this project?');"
                                >

                                    <?= csrf_field() ?>

                                    <input type="hidden" name="action" value="delete">

                                    <input
                                        type="hidden"
                                        name="project_id"
                                        value="<?= (int)$p['project_id'] ?>"
                                    >

                                    <button class="btn sm danger" type="submit">
                                        Delete
                                    </button>

                                </form>

                            <?php endif; ?>

                        </td>

                    </tr>

                <?php endforeach; ?>

            </tbody>

        </table>

    </div>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>
