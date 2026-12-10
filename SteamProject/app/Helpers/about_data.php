<?php
require_once dirname(__DIR__, 2) . '/database/db_connect.php';

function getAboutPageContent(): array
{
    $row = getAppDatabaseConnection()->query(
        'SELECT stats_json, features_json, team_json FROM about_page_content WHERE id = 1'
    )->fetch();
    if (!is_array($row)) {
        return ['stats' => [], 'features' => [], 'team' => []];
    }

    $content = [];
    foreach (['stats' => 'stats_json', 'features' => 'features_json', 'team' => 'team_json'] as $key => $column) {
        $decoded = json_decode((string) $row[$column], true);
        $content[$key] = is_array($decoded) ? $decoded : [];
    }
    return $content;
}

function saveAboutPageContent(array $content): bool
{
    $encoded = [];
    foreach (['stats', 'features', 'team'] as $key) {
        $encoded[$key] = json_encode($content[$key] ?? [], JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
        if ($encoded[$key] === false) { return false; }
    }

    $statement = getAppDatabaseConnection()->prepare(
        'INSERT INTO about_page_content (id, stats_json, features_json, team_json)
         VALUES (1, :stats, :features, :team)
         ON DUPLICATE KEY UPDATE stats_json = VALUES(stats_json), features_json = VALUES(features_json), team_json = VALUES(team_json)'
    );
    return $statement->execute([
        ':stats' => $encoded['stats'],
        ':features' => $encoded['features'],
        ':team' => $encoded['team'],
    ]);
}
