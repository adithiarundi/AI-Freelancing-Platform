<?php

$server = "LAPTOP-A0SICM4T\SQLEXPRESS";
$database = "AI_FreelancingPlatform";

try {

    $connectionString = "sqlsrv:Server=" . $server .
                        ";Database=" . $database .
                        ";Encrypt=true;TrustServerCertificate=true";

    $pdo = new PDO($connectionString);

    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

} catch (PDOException $e) {

    die("Database connection failed: " . $e->getMessage());

}
