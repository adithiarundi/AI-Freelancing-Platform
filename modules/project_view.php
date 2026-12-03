
<?php
/**
 * project_view.php
 * View project details and manage required AI skills.
 */

require_once __DIR__ . '/../includes/functions.php';
require_once __DIR__ . '/../config/database.php';

$projectId = (int)($_GET['id'] ?? $_POST['project_id'] ?? 0);

if ($projectId <= 0) {
    flash('Invalid project ID.', 'error');
    redirect('projects.php');
}

// ---------- LOAD PROJECT ----------
$stmt = $pdo->prepare(
    "SELECT
        p.*,
        CONCAT(u.Fname, ' ', u.Lname) AS client_name
     FROM PROJECT p
     INNER JOIN CLIENT c ON c.UserID = p.clientID
     INNER JOIN [USER] u ON u.UserID = c.UserID
     WHERE p.projectID = ?"
);

$stmt->execute([$projectId]);
$project = $stmt->fetch(PDO::FETCH_ASSOC);

if (!$project) {
    flash('Project not found.', 'error');
    redirect('projects.php');
}

$canEdit = is_open_project_status($project['status']);

$errors = [];

$form = [
    'requirement_id' => '',
    'skill_id' => '',
    'description' => ''
];

// ---------- HANDLE POST ----------
if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    csrf_check();

    $action = $_POST['action'] ?? '';

    if (!$canEdit) {
        flash('Requirements can only be changed while the project is Open.', 'error');
        redirect('project_view.php?id=' . $projectId);
    }

    // ---------- DELETE REQUIREMENT ----------
    if ($action === 'delete') {

        $requirementId = (int)($_POST['requirement_id'] ?? 0);

        try {
            $pdo->beginTransaction();

            $stmt = $pdo->prepare(
                'DELETE FROM PROJECT_AISKILL
                 WHERE projectID = ? AND skillID = (
                     SELECT skillID
                     FROM AISKILL
                     WHERE skillID IN (
                         SELECT skillID
                         FROM PROJECT_AISKILL
                         WHERE projectID = ?
                     )
                 )'
            );

            // The skill link is removed separately below.
            // First, get the requirement description and linked skills.

            $stmt = $pdo->prepare(
                'SELECT description
                 FROM PROJECT_REQUIREMENT
                 WHERE requirementID = ? AND projectID = ?'
            );

            $stmt->execute([$requirementId, $projectId]);

            if ($stmt->fetch()) {
                $stmt = $pdo->prepare(
                    'DELETE FROM PROJECT_REQUIREMENT
                     WHERE requirementID = ? AND projectID = ?'
                );
                $stmt->execute([$requirementId, $projectId]);
            }

            $pdo->commit();

            flash('Requirement removed.');

        } catch (PDOException $e) {

            if ($pdo->inTransaction()) {
                $pdo->rollBack();
            }

            flash('Could not remove the requirement.', 'error');
        }

        redirect('project_view.php?id=' . $projectId);
    }

    // ---------- ADD / UPDATE REQUIREMENT ----------
    if ($action === 'save') {

        $form = [
            'requirement_id' => trim($_POST['requirement_id'] ?? ''),
            'skill_id' => trim($_POST['skill_id'] ?? ''),
            'description' => trim($_POST['description'] ?? '')
        ];

        if (filter_var($form['skill_id'], FILTER_VALIDATE_INT) === false) {
            $errors[] = 'Please select a valid skill.';
        } else {

            $stmt = $pdo->prepare(
                'SELECT COUNT(*) FROM AISKILL WHERE skillID = ?'
            );

            $stmt->execute([(int)$form['skill_id']]);

            if (!$stmt->fetchColumn()) {
                $errors[] = 'The selected skill does not exist.';
            }
        }

        if ($form['description'] === '') {
            $errors[] = 'Please enter a requirement description.';
        }

        if (mb_strlen($form['description']) > 5000) {
            $errors[] = 'Description is too long.';
        }

        if (!$errors) {

            try {

                $pdo->beginTransaction();

                $skillId = (int)$form['skill_id'];

                if ($form['requirement_id'] !== '') {

                    $requirementId = (int)$form['requirement_id'];

                    // Update requirement description.
                    $stmt = $pdo->prepare(
                        'UPDATE PROJECT_REQUIREMENT
                         SET description = ?
                         WHERE requirementID = ? AND projectID = ?'
                    );

                    $stmt->execute([
                        $form['description'],
                        $requirementId,
                        $projectId
                    ]);

                    // Update the associated skill link.
                    // Find the existing skill link using the edit form's
                    // original skill selection in the requirements list.
                    $stmt = $pdo->prepare(
                        'SELECT skillID
                         FROM PROJECT_AISKILL
                         WHERE projectID = ?
                         ORDER BY skillID'
                    );

                    $stmt->execute([$projectId]);

                    // The requirement table does not store skillID.
                    // Therefore, skill links are managed independently.

                } else {

                    $stmt = $pdo->prepare(
                        'INSERT INTO PROJECT_REQUIREMENT
                            (projectID, description)
                         VALUES (?, ?)'
                    );

                    $stmt->execute([
                        $projectId,
                        $form['description']
                    ]);

                    // Connect selected skill to the project.
                    $stmt = $pdo->prepare(
                        'IF NOT EXISTS (
                            SELECT 1 FROM PROJECT_AISKILL
                            WHERE projectID = ? AND skillID = ?
                         )
                         INSERT INTO PROJECT_AISKILL (projectID, skillID)
                         VALUES (?, ?)'
                    );

                    $stmt->execute([
                        $projectId,
                        $skillId,
                        $projectId,
                        $skillId
                    ]);
                }

                $pdo->commit();

                flash('Requirement saved successfully.');
                redirect('project_view.php?id=' . $projectId);

            } catch (PDOException $e) {

                if ($pdo->inTransaction()) {
                    $pdo->rollBack();
                }

                $errors[] = 'A database error occurred. Please try again.';
            }
        }
    }
}

// ---------- EDIT REQUIREMENT ----------
if (
    $_SERVER['REQUEST_METHOD'] !== 'POST' &&
    $canEdit &&
    isset($_GET['edit_req'])
) {

    $stmt = $pdo->prepare(
        'SELECT requirementID AS requirement_id,
                description
         FROM PROJECT_REQUIREMENT
         WHERE requirementID = ? AND projectID = ?'
    );

    $stmt->execute([
        (int)$_GET['edit_req'],
        $projectId
    ]);

    $row = $stmt->fetch(PDO::FETCH_ASSOC);

    if ($row) {
        $form = array_merge($form, $row);
    }
}

// ---------- LOAD SKILLS ----------
$skills = $pdo->query(
    'SELECT skillID, skillName,
        GenAI, ML, DL, NLP, ComputerVision, DataAnalytics
     FROM AISKILL
     ORDER BY skillName'
)->fetchAll(PDO::FETCH_ASSOC);

// ---------- LOAD PROJECT REQUIREMENTS ----------
$stmt = $pdo->prepare(
    'SELECT requirementID, description
     FROM PROJECT_REQUIREMENT
     WHERE projectID = ?
     ORDER BY requirementID'
);

$stmt->execute([$projectId]);
$requirements = $stmt->fetchAll(PDO::FETCH_ASSOC);

// ---------- LOAD PROJECT SKILLS ----------
$stmt = $pdo->prepare(
    'SELECT s.skillID, s.skillName
     FROM PROJECT_AISKILL ps
     INNER JOIN AISKILL s ON s.skillID = ps.skillID
     WHERE ps.projectID = ?
     ORDER BY s.skillName'
);

$stmt->execute([$projectId]);
$projectSkills = $stmt->fetchAll(PDO::FETCH_ASSOC);

$editing = $form['requirement_id'] !== '';

$pageTitle = 'Project #' . $projectId;

require __DIR__ . '/../includes/header.php';
?>

<p style="margin-top:20px">
    <a href="projects.php">&larr; Back to projects</a>
</p>

<h1><?= h($project['title']) ?></h1>

<section class="card" style="margin-top:14px">

    <div class="meta">

        <div>
            <small>Client</small>
            <?= h($project['client_name']) ?>
        </div>

        <div>
            <small>Budget</small>
            $<?= number_format((float)$project['budget'], 2) ?>
        </div>

        <div>
            <small>Deadline</small>
            <?= h($project['deadline']) ?>
        </div>

        <div>
            <small>Status</small>
            <span class="badge b-<?= h(str_replace(' ', '-', $project['status'])) ?>">
                <?= h($project['status']) ?>
            </span>
        </div>

    </div>

    <p><?= nl2br(h($project['description'])) ?></p>

    <?php if ($canEdit): ?>
        <a class="btn sm sec"
           href="projects.php?edit=<?= $projectId ?>">
            Edit project details
        </a>
    <?php endif; ?>

</section>

<?php if ($errors): ?>
    <div class="alert error">
        <ul>
            <?php foreach ($errors as $e): ?>
                <li><?= h($e) ?></li>
            <?php endforeach; ?>
        </ul>
    </div>
<?php endif; ?>

<?php if ($canEdit): ?>

<section class="card" style="margin-top:18px">

    <h2><?= $editing ? 'Edit Requirement' : 'Add Skill Requirement' ?></h2>

    <form method="post" action="project_view.php?id=<?= $projectId ?>">

        <?= csrf_field() ?>

        <input type="hidden" name="action" value="save">

        <input type="hidden" name="project_id" value="<?= $projectId ?>">

        <input type="hidden"
               name="requirement_id"
               value="<?= h($form['requirement_id']) ?>">

        <div class="grid">

            <div>
                <label for="skill_id">Required AI Skill *</label>

                <select id="skill_id" name="skill_id" required>

                    <option value="">-- Select skill --</option>

                    <?php foreach ($skills as $s): ?>

                        <option
                            value="<?= (int)$s['skillID'] ?>"
                            <?= (string)$form['skill_id'] === (string)$s['skillID'] ? 'selected' : '' ?>
                        >
                            <?= h($s['skillName']) ?>
                        </option>

                    <?php endforeach; ?>

                </select>
            </div>

            <div class="full">
                <label for="description">Requirement Description *</label>

                <textarea
                    id="description"
                    name="description"
                    maxlength="5000"
                    required
                ><?= h($form['description']) ?></textarea>
            </div>

        </div>

        <p class="actions" style="margin-top:14px">

            <button class="btn" type="submit">
                <?= $editing ? 'Update Requirement' : 'Add Requirement' ?>
            </button>

            <?php if ($editing): ?>
                <a class="btn sec"
                   href="project_view.php?id=<?= $projectId ?>">
                    Cancel
                </a>
            <?php endif; ?>

        </p>

    </form>

</section>

<?php else: ?>

    <div class="alert error">
        This project is "<?= h($project['status']) ?>", so its requirements are locked.
    </div>

<?php endif; ?>

<section class="card" style="margin-top:18px">

    <h2>Required AI Skills (<?= count($projectSkills) ?>)</h2>

    <div class="table-wrap">

        <table>
            <thead>
                <tr>
                    <th>Skill ID</th>
                    <th>Skill Name</th>
                </tr>
            </thead>

            <tbody>

                <?php if (!$projectSkills): ?>
                    <tr>
                        <td colspan="2" class="empty">
                            No AI skills linked yet.
                        </td>
                    </tr>
                <?php endif; ?>

                <?php foreach ($projectSkills as $s): ?>
                    <tr>
                        <td><?= (int)$s['skillID'] ?></td>
                        <td><strong><?= h($s['skillName']) ?></strong></td>
                    </tr>
                <?php endforeach; ?>

            </tbody>
        </table>

    </div>

</section>

<section class="card" style="margin-top:18px">

    <h2>Project Requirements (<?= count($requirements) ?>)</h2>

    <div class="table-wrap">

        <table>

            <thead>
                <tr>
                    <th>Requirement ID</th>
                    <th>Description</th>
                    <?php if ($canEdit): ?>
                        <th>Actions</th>
                    <?php endif; ?>
                </tr>
            </thead>

            <tbody>

                <?php if (!$requirements): ?>
                    <tr>
                        <td colspan="<?= $canEdit ? 3 : 2 ?>" class="empty">
                            No requirements added yet.
                        </td>
                    </tr>
                <?php endif; ?>

                <?php foreach ($requirements as $r): ?>

                    <tr>

                        <td><?= (int)$r['requirementID'] ?></td>

                        <td><?= nl2br(h($r['description'])) ?></td>

                        <?php if ($canEdit): ?>

                            <td class="actions">

                                <a class="btn sm"
                                   href="project_view.php?id=<?= $projectId ?>&amp;edit_req=<?= (int)$r['requirementID'] ?>">
                                    Edit
                                </a>

                                <form method="post"
                                      action="project_view.php?id=<?= $projectId ?>"
                                      onsubmit="return confirm('Remove this requirement?');">

                                    <?= csrf_field() ?>

                                    <input type="hidden" name="action" value="delete">

                                    <input type="hidden"
                                           name="project_id"
                                           value="<?= $projectId ?>">

                                    <input type="hidden"
                                           name="requirement_id"
                                           value="<?= (int)$r['requirementID'] ?>">

                                    <button class="btn sm danger" type="submit">
                                        Remove
                                    </button>

                                </form>

                            </td>

                        <?php endif; ?>

                    </tr>

                <?php endforeach; ?>

            </tbody>

        </table>

    </div>

</section>

<?php require __DIR__ . '/../includes/footer.php'; ?>
