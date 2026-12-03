<?php
/** header.php - page layout top. Set $pageTitle before including. */
$flash = get_flash();
$current = basename($_SERVER['SCRIPT_NAME']);
?>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title><?= h($pageTitle ?? 'AI Freelancing Platform') ?></title>
    <link rel="stylesheet" href="assets/style.css">
</head>
<body>
<header class="topbar">
    <div class="container bar">
        <span class="brand">AI Freelancing Platform</span>
        <nav>
            <a href="skills.php"   class="<?= $current === 'skills.php' ? 'active' : '' ?>">AI Skills</a>
            <a href="services.php" class="<?= $current === 'services.php' ? 'active' : '' ?>">AI Services</a>
            <a href="projects.php" class="<?= in_array($current, ['projects.php', 'project_view.php']) ? 'active' : '' ?>">Projects</a>
        </nav>
    </div>
</header>
<main class="container">
<?php if ($flash): ?>
    <div class="alert <?= h($flash['type']) ?>"><?= h($flash['message']) ?></div>
<?php endif; ?>
