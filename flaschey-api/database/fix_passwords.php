<?php
// One-off fix: convert bcrypt hashes with $2b$ prefix (from Python bcrypt)
// to $2y$ prefix so Laravel's Hash::check() recognizes them as valid bcrypt.
// Run from flaschey-api folder: php database/fix_passwords.php

require __DIR__.'/../vendor/autoload.php';
$app = require_once __DIR__.'/../bootstrap/app.php';
$kernel = $app->make(Illuminate\Contracts\Console\Kernel::class);
$kernel->bootstrap();

$affected = \Illuminate\Support\Facades\DB::update(
    "UPDATE users SET password = CONCAT('\$2y\$', SUBSTRING(password, 5)) WHERE password LIKE '\$2b\$%'"
);

echo "Updated {$affected} user password hash(es).\n";
