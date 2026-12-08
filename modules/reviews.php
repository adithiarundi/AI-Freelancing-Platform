<?php //Member 03: Mewni Kulathunga
require_once __DIR__.'/../includes/functions.php';
require_roles(['Freelancer','Client','Admin','Manager']);
require_once __DIR__.'/../config/database.php';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    post_only();
    require_roles(['Freelancer','Client']);
    $aid = (int)($_POST['assignment_id'] ?? 0);
    $rating = (int)($_POST['rating'] ?? 0);
    $comment = trim($_POST['comment'] ?? '');
    $eligible = one(
        "SELECT a.assignmentID
         FROM ASSIGNMENT a
         JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
         JOIN PROJECT p ON p.projectID = pr.projectID
         WHERE a.assignmentID = ?
           AND a.status = 'Completed'
           AND p.status = 'Completed'
           AND (pr.UserID = ? OR p.clientID = ?)",
        [$aid, user_id(), user_id()]
    );
    // A review is permitted only when both the assignment and the project are completed

    if (!$eligible || $rating < 1 || $rating > 5 || strlen($comment) > 1000) {
        flash('You can review only a completed project you participated in. Please check the rating and comment length.', 'error');
        redirect('reviews.php');
    }

    if (one('SELECT reviewID FROM REVIEW WHERE assignmentID = ? AND reviewerID = ?', [$aid, user_id()])) {
        flash('You have already submitted a review for this completed project.', 'error');
        redirect('reviews.php');
    }

    try {
        run('INSERT INTO REVIEW(assignmentID, reviewerID, rating, comment) VALUES(?,?,?,?)',
            [$aid, user_id(), $rating, $comment !== '' ? $comment : null]);
        flash('Your review has been submitted successfully.');
    } catch (Throwable $e) {
        flash('The review could not be submitted. You may already have reviewed this project.', 'error');
    }
    redirect('reviews.php');
}

$where = '1=1';
$params = [];
if (current_role() === 'Freelancer') {
    $where = '(pr.UserID = ? OR r.reviewerID = ?)';
    $params = [user_id(), user_id()];
} elseif (current_role() === 'Client') {
    $where = '(p.clientID = ? OR r.reviewerID = ?)';
    $params = [user_id(), user_id()];
}

$rows = all(
    "SELECT r.*, p.title, CONCAT(ru.Fname, ' ', ru.Lname) reviewerName,
            a.status assignmentStatus, pr.UserID freelancerID, p.clientID
     FROM REVIEW r
     JOIN ASSIGNMENT a ON a.assignmentID = r.assignmentID
     JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
     JOIN PROJECT p ON p.projectID = pr.projectID
     JOIN [USER] ru ON ru.UserID = r.reviewerID
     WHERE $where
     ORDER BY r.reviewDate DESC",
    $params
);

$eligibleAssignments = [];
if (in_array(current_role(), ['Freelancer','Client'], true)) {
    $eligibleAssignments = all(
        "SELECT a.assignmentID, p.title, p.projectID,
                CASE WHEN pr.UserID = ? THEN 'Freelancer' ELSE 'Client' END AS yourRole
        FROM ASSIGNMENT a
        JOIN PROPOSAL pr ON pr.proposalID = a.proposalID
        JOIN PROJECT p ON p.projectID = pr.projectID
        WHERE a.status = 'Completed'
        AND p.status = 'Completed'
        AND (pr.UserID = ? OR p.clientID = ?)
        AND NOT EXISTS (
            SELECT 1 FROM REVIEW existing
            WHERE existing.assignmentID = a.assignmentID
            AND existing.reviewerID = ?
        )
        ORDER BY p.title, a.assignmentID",
        [user_id(), user_id(), user_id(), user_id()]
    );
}

page_start('Reviews and ratings');

if (in_array(current_role(), ['Freelancer','Client'], true)) {
    echo '<section class="review-intro"><span class="eyebrow">COMPLETED COLLABORATIONS</span>';
    echo '<h2>Share your experience.</h2>';
    echo '<p>Both clients and freelancers can review a project once it and its assignment are marked Completed. Each participant can submit one review per assignment.</p></section>';

    if ($eligibleAssignments) {
        $selectedId = (int)($_GET['assignment_id'] ?? $eligibleAssignments[0]['assignmentID']);
        $selected = null;
        foreach ($eligibleAssignments as $candidate) {
            if ((int)$candidate['assignmentID'] === $selectedId) { $selected = $candidate; break; }
        }
        if (!$selected) $selected = $eligibleAssignments[0];

        echo '<div class="review-project-list"><h3>Projects ready for your review</h3>';
        foreach ($eligibleAssignments as $candidate) {
            $isSelected = (int)$candidate['assignmentID'] === (int)$selected['assignmentID'];
            echo '<a class="review-project'.($isSelected ? ' selected' : '').'" href="reviews.php?assignment_id='.(int)$candidate['assignmentID'].'">';
            echo '<span class="review-project-icon">✦</span><span><b>'.h($candidate['title']).'</b><small>Assignment #'.(int)$candidate['assignmentID'].' · You participated as '.h($candidate['yourRole']).'</small></span>';
            echo '<span class="review-arrow">↗</span></a>';
        }
        echo '</div>';

        echo '<form method="post" class="review-form">'.csrf_field();
        echo '<input type="hidden" name="assignment_id" value="'.(int)$selected['assignmentID'].'">';
        echo '<h3>Review: '.h($selected['title']).'</h3>';
        echo '<label>Rating <select name="rating" required><option value="5">5 — Excellent</option><option value="4">4 — Very good</option><option value="3">3 — Good</option>
        <option value="2">2 — Fair</option><option value="1">1 — Poor</option></select></label>';
        echo '<label>Your feedback <textarea name="comment" maxlength="1000" placeholder="Share constructive feedback about your completed collaboration..."></textarea></label>';
        echo '<button type="submit">Submit review&nbsp; ↗</button></form>';
    } else {
        echo '<div class="empty-state"><span>✧</span><h3>No projects ready for review yet</h3><p>Once a project and its assignment are both marked Completed, it will appear here.</p></div>';
    }
}

echo '<section class="reviews-list"><h2>Community reviews</h2>';
if (!$rows) {
    echo '<div class="empty-state"><p>No reviews to display yet.</p></div>';
} else {
    echo '<div class="reviews-grid">';
    foreach ($rows as $r) {
        echo '<article class="review-card"><div class="review-card-top"><span class="review-project-name">'.h($r['title']).'</span><span class="review-rating">'
        .str_repeat('★', (int)$r['rating']).str_repeat('☆', 5-(int)$r['rating']).'</span></div>';
        echo '<p>'.h($r['comment'] ?: 'No written comment provided.').'</p>';
        echo '<small>By '.h($r['reviewerName']).' · '.h(date('d M Y', strtotime((string)$r['reviewDate']))).'</small></article>';
    }
    echo '</div>';
}

echo '</section>';
page_end();
