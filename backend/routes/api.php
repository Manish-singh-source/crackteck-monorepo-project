<?php

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\SDUIController;
use App\Http\Controllers\AuthController;

/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "api" middleware group. Make something great!
|
*/

// API Version 1
Route::prefix('v1')->group(function () {

    // SDUI Routes (Simple - No file dependencies)
    Route::prefix('sdui')->group(function () {
        Route::get('/list', [\App\Http\Controllers\SimpleSDUIController::class, 'listPages']);
        Route::get('/{page}', [\App\Http\Controllers\SimpleSDUIController::class, 'getPage'])
            ->where('page', '[a-z0-9\-]+');
    });

    // Authentication Routes (Test - No file dependencies)
    Route::prefix('auth')->group(function () {
        Route::post('/login', [\App\Http\Controllers\TestAuthController::class, 'login']);
        Route::post('/send-otp', [\App\Http\Controllers\TestAuthController::class, 'sendOtp']);
        Route::post('/verify-otp', [\App\Http\Controllers\TestAuthController::class, 'verifyOtp']);
        Route::post('/signup', [\App\Http\Controllers\TestAuthController::class, 'signup']);
        Route::post('/save-location', [\App\Http\Controllers\TestAuthController::class, 'saveLocation']);
        Route::get('/demo-users', [\App\Http\Controllers\TestAuthController::class, 'getDemoUsers']);
    });

    // Sales Dashboard Routes (Role-based access)
    Route::prefix('sales')->group(function () {
        Route::get('/dashboard/sdui', [\App\Http\Controllers\SalesDashboardController::class, 'getDashboardSdui']);
        Route::get('/tasks/{id}', [\App\Http\Controllers\SalesDashboardController::class, 'getTaskDetails']);
    });

    // Notifications Routes
    Route::get('/notifications/unread_count', [\App\Http\Controllers\SalesDashboardController::class, 'getNotificationsCount']);

    // Original Authentication Routes (with file dependencies - disabled for now)
    /*
    Route::prefix('auth-original')->group(function () {
        Route::post('/login', [AuthController::class, 'login']);
        Route::post('/send-otp', [AuthController::class, 'sendOtp']);
        Route::post('/verify-otp', [AuthController::class, 'verifyOtp']);
        Route::post('/signup', [AuthController::class, 'signUp']);
        Route::post('/logout', [AuthController::class, 'logout']);

        // Protected routes (future implementation)
        Route::middleware('auth:sanctum')->group(function () {
            Route::get('/profile', [AuthController::class, 'profile']);
        });
    });
    */

    // Demo data initialization
    Route::get('/init-demo', function () {
        try {
            $demoService = new \App\Services\DemoDataService();
            $demoService->initialize();
            return response()->json(['message' => 'Demo data initialized successfully']);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    });

    // Test demo data
    Route::get('/test-demo', function () {
        try {
            $demoService = new \App\Services\DemoDataService();
            $users = $demoService->getUsers();
            $roles = $demoService->getRoles();
            return response()->json(['users' => $users, 'roles' => $roles]);
        } catch (\Exception $e) {
            return response()->json(['error' => $e->getMessage()], 500);
        }
    });

    // Health check endpoint
    Route::get('/health', function () {
        return response()->json([
            'status' => 'ok',
            'timestamp' => now()->toISOString(),
            'version' => '1.0.0',
            'environment' => app()->environment()
        ]);
    });
});

// Legacy route for authenticated user (keep for compatibility)
Route::middleware('auth:sanctum')->get('/user', function (Request $request) {
    return $request->user();
});
