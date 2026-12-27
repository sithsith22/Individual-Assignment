<?php

// use App\Http\Controllers\Api\CategoryController;
// use App\Http\Controllers\Api\ProductController;
// use Illuminate\Support\Facades\Route;

// Route::apiResource('categories', CategoryController::class);
// Route::apiResource('products', ProductController::class);


use App\Http\Controllers\Api\CategoryController;
use App\Http\Controllers\Api\ProductController;
use Illuminate\Support\Facades\Route;
use Illuminate\Support\Facades\Storage;
use Symfony\Component\HttpFoundation\Response;

// Category API
Route::apiResource('categories', CategoryController::class);

// Product API
Route::apiResource('products', ProductController::class);

// Category Image API
Route::get('/category-image/{filename}', function ($filename) {

    $filename = basename($filename);

    $path = 'categories/' . $filename;

    if (!Storage::disk('public')->exists($path)) {
        return response()->json([
            'success' => false,
            'message' => 'Image not found',
        ], 404);
    }

    return response()->file(
        Storage::disk('public')->path($path),
        [
            'Access-Control-Allow-Origin' => '*',
            'Cross-Origin-Resource-Policy' => 'cross-origin',
            'Cache-Control' => 'public, max-age=3600',
        ]
    );
});
