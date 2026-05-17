<?php

declare(strict_types=1);

// Silence the PHP 8.5 deprecations inside zircote/swagger-php (SplObjectStorage::contains/attach)
// and the E_STRICT constant removal in PHP 8.4. We can't pass `-d error_reporting=...` to the
// shipped `vendor/bin/openapi` binary because it calls `error_reporting(E_ALL)` itself before
// scanning. Calling the Generator class directly lets us set this once and have it stick.
error_reporting(E_ALL & ~E_DEPRECATED & ~E_USER_DEPRECATED);

require __DIR__ . '/../vendor/autoload.php';

$root = dirname(__DIR__);
$openapi = \OpenApi\Generator::scan([$root . '/src'], ['version' => '3.1.0']);

$output = $root . '/bmlt-semantic-openapi.json';
file_put_contents($output, $openapi->toJson() . "\n");

fwrite(STDERR, "wrote " . basename($output) . "\n");
