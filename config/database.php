<?php

$server = "SAN-W11PC\SQLEXPRESS"; //Add the server name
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
