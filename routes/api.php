<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\Admin\CustomerController;
use App\Http\Controllers\Api\Admin\ProductController;
use App\Http\Controllers\Api\Admin\RouteController;

// Public routes
Route::post('/login', [AuthController::class, 'login']);

// Authenticated routes
Route::middleware('auth:sanctum')->group(function () {

    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    // Admin only
    Route::middleware('role:admin')->prefix('admin')->group(function () {
        // Customers
        Route::get('/customers', [CustomerController::class, 'index']);
        Route::post('/customers', [CustomerController::class, 'store']);
        Route::get('/customers/{customer}', [CustomerController::class, 'show']);
        Route::put('/customers/{customer}', [CustomerController::class, 'update']);
        Route::get('/customers/{customer}/prices', [CustomerController::class, 'prices']);

        // Users (for POS dropdown)
        Route::get('/users', function () {
            return response()->json(
                \App\Models\User::select('id', 'name', 'role')->get()
            );
        });

        // Products
        Route::get('/products', [ProductController::class, 'index']);
        Route::post('/products', [ProductController::class, 'store']);
        Route::put('/products/{product}', [ProductController::class, 'update']);
        Route::delete('/products/{product}', [ProductController::class, 'destroy']);

        // Routes
        Route::get('/routes', [RouteController::class, 'index']);
        Route::post('/routes', [RouteController::class, 'store']);
        Route::get('/routes/{route}', [RouteController::class, 'show']);
        Route::patch('/routes/{route}/close', [RouteController::class, 'close']);
    });

    // POS only
    Route::middleware('role:pos')->prefix('pos')->group(function () {
        Route::get('/route/today', [App\Http\Controllers\Api\Pos\RouteController::class, 'today']);
        Route::get('/orders/{order}', [App\Http\Controllers\Api\Pos\OrderController::class, 'show']);
        Route::post('/orders/{order}/items', [App\Http\Controllers\Api\Pos\OrderController::class, 'addItem']);
        Route::delete('/orders/{order}/items/{item}', [App\Http\Controllers\Api\Pos\OrderController::class, 'removeItem']);
        Route::patch('/orders/{order}/deliver', [App\Http\Controllers\Api\Pos\OrderController::class, 'deliver']);
        Route::post('/orders/{order}/payment', [App\Http\Controllers\Api\Pos\PaymentController::class, 'store']);
        Route::post('/shift/close', [App\Http\Controllers\Api\Pos\ShiftController::class, 'close']);
    });

});