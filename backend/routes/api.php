<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\PasswordResetController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\ProductController;
use App\Http\Controllers\Api\FavoriteController;


// Public routes
Route::prefix('auth')->group(function () {
    Route::post('/register', [AuthController::class, 'register']);
    Route::post('/login', [AuthController::class, 'login']);
    
    // Password Reset Routes
    Route::post('/password/forgot', [PasswordResetController::class, 'sendResetLink']);
    Route::post('/password/verify-token', [PasswordResetController::class, 'verifyToken']);
    Route::post('/password/reset', [PasswordResetController::class, 'resetPassword']);
});

// Public product routes (no auth needed)
Route::get('/products', [ProductController::class, 'index']);
Route::get('/products/{id}', [ProductController::class, 'show']);

// Protected routes
Route::middleware('firestore.auth')->group(function () {
    Route::prefix('auth')->group(function () {
        Route::post('/logout', [AuthController::class, 'logout']);
        Route::get('/user', [AuthController::class, 'user']);
        Route::post('/verify-email', [AuthController::class, 'verifyEmail']);
        Route::post('/password/change', [PasswordResetController::class, 'changePassword']);
        Route::post('/fcm-token', [AuthController::class, 'updateFcmToken']);
    });
    
    // Profile routes
    Route::prefix('profile')->group(function () {
        Route::get('/', [ProfileController::class, 'show']);
        Route::put('/', [ProfileController::class, 'update']);
        Route::post('/photo', [ProfileController::class, 'updateProfilePhoto']);
        Route::get('/{userId}', [ProfileController::class, 'getUserById']);
        Route::get('/{userId}/products', [ProfileController::class, 'getUserProducts']); 
        Route::post('/{userId}/follow', [ProfileController::class, 'followUser']);
        Route::delete('/{userId}/follow', [ProfileController::class, 'unfollowUser']);
        Route::get('/{userId}/is-following', [ProfileController::class, 'isFollowing']);
        Route::get('/{userId}/followers', [ProfileController::class, 'getFollowers']);
        Route::get('/{userId}/following', [ProfileController::class, 'getFollowing']);
    });

    // Product routes (protected by firestore.auth only)
    Route::post('/products', [ProductController::class, 'store']);
    Route::get('/my-products', [ProductController::class, 'getUserProducts']);
    Route::delete('/products/{id}', [ProductController::class, 'destroy']);
    Route::put('/products/{id}', [ProductController::class, 'update']);

    // Favorite/Wishlist routes
    Route::prefix('favorites')->group(function () {
        Route::get('/', [FavoriteController::class, 'getFavorites']);
        Route::post('/', [FavoriteController::class, 'addFavorite']);
        Route::delete('/{productId}', [FavoriteController::class, 'removeFavorite']);
        Route::delete('/', [FavoriteController::class, 'clearAllFavorites']);
        Route::get('/check/{productId}', [FavoriteController::class, 'isFavorited']);
    });
});