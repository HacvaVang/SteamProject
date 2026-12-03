<?php
$pdo = new PDO('mysql:host=127.0.0.1;port=3306;dbname=game_store;charset=utf8mb4', 'root', '');
$row = $pdo->query("SELECT DATABASE() db, @@port port, @@hostname host, @@version ver, @@datadir datadir,
  (SELECT COUNT(*) FROM games) games_total,
  (SELECT COUNT(*) FROM games WHERE is_active = 1) games_active")->fetch(PDO::FETCH_ASSOC);
print_r($row);