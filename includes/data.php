<?php
// Member 04 : Chavini Dinisha
if (session_status() === PHP_SESSION_NONE) {
    session_start();
}

if (!isset($_SESSION['projects'])) {
    $_SESSION['projects'] = [
        ['id'=>1001,'name'=>'AI Customer Support Bot','client'=>'Nova Labs','freelancer'=>'Maya Silva','due'=>'2026-12-18','status'=>'In Progress','progress'=>65,'budget'=>180000],
        ['id'=>1002,'name'=>'E-commerce Website','client'=>'Urban Cart','freelancer'=>'Daniel Perera','due'=>'2026-12-10','status'=>'Review','progress'=>90,'budget'=>250000],
        ['id'=>1003,'name'=>'Data Analysis Dashboard','client'=>'Bright Analytics','freelancer'=>'Ayesha Fernando','due'=>'2026-12-22','status'=>'Pending','progress'=>10,'budget'=>125000],
        ['id'=>1004,'name'=>'Brand Identity Design','client'=>'Cedar Studio','freelancer'=>'Maya Silva','due'=>'2026-11-28','status'=>'Completed','progress'=>100,'budget'=>75000],
        ['id'=>1005,'name'=>'Mobile App Prototype','client'=>'Loop Digital','freelancer'=>'Ravi Kumar','due'=>'2026-12-30','status'=>'In Progress','progress'=>42,'budget'=>310000],
        ['id'=>1006,'name'=>'SEO Content Strategy','client'=>'Northstar Media','freelancer'=>'Ishani Jay','due'=>'2026-12-15','status'=>'On Hold','progress'=>25,'budget'=>90000]
    ];

    $_SESSION['payments'] = [
        ['id'=>'PAY-501','project'=>'AI Customer Support Bot','payer'=>'Nova Labs','date'=>'2026-11-20','amount'=>90000,'method'=>'Bank transfer','status'=>'Paid'],
        ['id'=>'PAY-502','project'=>'E-commerce Website','payer'=>'Urban Cart','date'=>'2026-11-22','amount'=>125000,'method'=>'Card','status'=>'Pending'],
        ['id'=>'PAY-503','project'=>'Brand Identity Design','payer'=>'Cedar Studio','date'=>'2026-11-25','amount'=>75000,'method'=>'Bank transfer','status'=>'Paid'],
        ['id'=>'PAY-504','project'=>'Mobile App Prototype','payer'=>'Loop Digital','date'=>'2026-11-28','amount'=>50000,'method'=>'Card','status'=>'Failed'],
        ['id'=>'PAY-505','project'=>'Data Analysis Dashboard','payer'=>'Bright Analytics','date'=>'2026-12-01','amount'=>62500,'method'=>'Bank transfer','status'=>'Pending']
    ];

    $_SESSION['reviews'] = [
        ['id'=>301,'project'=>'Brand Identity Design','reviewer'=>'Cedar Studio','freelancer'=>'Maya Silva','rating'=>5,'date'=>'2026-11-29','comment'=>'Excellent communication and a polished final delivery.','status'=>'Published'],
        ['id'=>302,'project'=>'AI Customer Support Bot','reviewer'=>'Nova Labs','freelancer'=>'Maya Silva','rating'=>4,'date'=>'2026-11-26','comment'=>'Great progress and helpful documentation.','status'=>'Published'],
        ['id'=>303,'project'=>'E-commerce Website','reviewer'=>'Urban Cart','freelancer'=>'Daniel Perera','rating'=>3,'date'=>'2026-11-24','comment'=>'Good work; a few refinements are still needed.','status'=>'Pending'],
        ['id'=>304,'project'=>'SEO Content Strategy','reviewer'=>'Northstar Media','freelancer'=>'Ishani Jay','rating'=>5,'date'=>'2026-11-21','comment'=>'Thoughtful strategy and clear recommendations.','status'=>'Published']
    ];
}

function e($value) {
    return htmlspecialchars((string)$value, ENT_QUOTES, 'UTF-8');
}

function money($value) {
    return 'LKR ' . number_format((float)$value, 2);
}

function status_class($status) {
    return match ($status) {
        'Completed', 'Paid', 'Published' => 'success',
        'In Progress', 'Pending', 'Review' => 'warning',
        'Failed', 'On Hold', 'Hidden' => 'danger',
        default => 'neutral'
    };
}

function get_dashboard_stats() {
    $projects = $_SESSION['projects'];
    $payments = $_SESSION['payments'];
    $reviews = $_SESSION['reviews'];

    $statuses = [
        'Pending'=>0,
        'In Progress'=>0,
        'Review'=>0,
        'Completed'=>0,
        'On Hold'=>0
    ];

    foreach ($projects as $p) {
        if (isset($statuses[$p['status']])) {
            $statuses[$p['status']]++;
        }
    }

    $paid = array_filter($payments, fn($p) => $p['status'] === 'Paid');
    $pending = array_filter($payments, fn($p) => $p['status'] === 'Pending');

    $rating = count($reviews)
        ? array_sum(array_column($reviews, 'rating')) / count($reviews)
        : 0;

    return [
        'total_projects'=>count($projects),
        'active_projects'=>$statuses['In Progress'],
        'paid_total'=>array_sum(array_column($paid, 'amount')),
        'paid_count'=>count($paid),
        'pending_total'=>array_sum(array_column($pending, 'amount')),
        'pending_count'=>count($pending),
        'average_rating'=>$rating,
        'review_count'=>count($reviews),
        'project_statuses'=>$statuses
    ];
}
?>
