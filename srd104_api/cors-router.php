<?php

$uri = urldecode(parse_url($_SERVER['REQUEST_URI'], PHP_URL_PATH));

$file = __DIR__ . '/public' . $uri;

// Handle image files directly and add CORS headers.
if (preg_match('/\.(jpg|jpeg|png|gif|webp|svg)$/i', $uri)
    && is_file($file)) {

    header('Access-Control-Allow-Origin: *');
    header('Content-Type: ' . mime_content_type($file));

    readfile($file);
    exit;
}

// Handle other static files.
if ($uri !== '/' && is_file($file)) {
    return false;
}

// Handle Laravel application routes.
require __DIR__ . '/public/index.php';