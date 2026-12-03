<?php
/** Member 02 functions */
/** functions.php - small helpers shared by all pages. */
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

/** Escape output (prevents XSS). */
function h($value): string
{
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

/** Check whether a project status is Open (case-insensitive). */
function is_open_project_status($status): bool
{
    return strcasecmp(trim((string)$status), 'Open') === 0;
}

function redirect(string $url): void
{
    header('Location: ' . $url);
    exit;
}

/** One-time flash message shown after a redirect. */
function flash(string $message, string $type = 'success'): void
{
    $_SESSION['flash'] = ['message' => $message, 'type' => $type];
}

function get_flash(): ?array
{
    $f = $_SESSION['flash'] ?? null;
    unset($_SESSION['flash']);
    return $f;
}

/** CSRF protection for every POST form. */
function csrf_token(): string
{
    if (empty($_SESSION['csrf'])) {
        $_SESSION['csrf'] = bin2hex(random_bytes(32));
    }
    return $_SESSION['csrf'];
}

function csrf_field(): string
{
    return '<input type="hidden" name="csrf" value="' . h(csrf_token()) . '">';
}

function csrf_check(): void
{
    if (!hash_equals($_SESSION['csrf'] ?? '', $_POST['csrf'] ?? '')) {
        http_response_code(403);
        die('Invalid form submission (CSRF check failed).');
    }
}

/** Shared dropdown values - must match the ENUMs in the database. */
const AI_CATEGORIES = [
    'Machine Learning', 'Deep Learning', 'Natural Language Processing',
    'Computer Vision', 'Generative AI', 'Data Analytics', 'Other',
];
const RECORD_STATUSES = ['Active', 'Inactive'];
const EXPERIENCE_LEVELS = ['Beginner', 'Intermediate', 'Expert'];

/**
 * Clients come from Member 01's table.
 * If Member 01 named the table/columns differently, change ONLY this query
 * (and the JOIN in projects.php / project_view.php).
 */
function get_clients(PDO $pdo): array
{
    $sql = "SELECT
                c.UserID AS client_id,
                CONCAT(u.Fname, ' ', u.Lname) AS client_name
            FROM CLIENT c
            INNER JOIN [USER] u ON c.UserID = u.UserID
            ORDER BY u.Fname, u.Lname";

    return $pdo->query($sql)->fetchAll(PDO::FETCH_ASSOC);
}
