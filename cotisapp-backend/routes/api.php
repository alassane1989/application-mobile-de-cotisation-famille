<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\GroupController;
use App\Http\Controllers\ContributionController;
use App\Http\Controllers\DashboardController;
// Ajouter en haut du fichier après les use
use App\Http\Controllers\MessageController;
use App\Http\Controllers\AnnouncementController;

// Dans le groupe middleware auth:sanctum, ajouter :

    
/*
|--------------------------------------------------------------------------
| API Routes
|--------------------------------------------------------------------------
|
| Here is where you can register API routes for your application.
|
*/

// Routes publiques (authentification)
Route::post('/register', [AuthController::class, 'register']);
Route::post('/register/join', [AuthController::class, 'joinGroup']);
Route::post('/login', [AuthController::class, 'login']);

// Routes protégées (nécessitent un token)
Route::middleware('auth:sanctum')->group(function () {
    // Messages (chat)
    Route::get('/groups/{groupId}/messages', [MessageController::class, 'index']);
    Route::post('/groups/{groupId}/messages', [MessageController::class, 'store']);
    Route::post('/groups/{groupId}/typing', [MessageController::class, 'typing']);
    Route::post('/groups/{groupId}/stop-typing', [MessageController::class, 'stopTyping']);
    Route::put('/messages/{id}/pin', [MessageController::class, 'pin']);
    Route::put('/messages/{id}/unpin', [MessageController::class, 'unpin']);
    Route::delete('/messages/{id}', [MessageController::class, 'destroy']);
    
    // Annonces
    Route::get('/groups/{groupId}/announcements', [AnnouncementController::class, 'index']);
    Route::post('/groups/{groupId}/announcements', [AnnouncementController::class, 'store']);
    Route::post('/announcements/{id}/reaction', [AnnouncementController::class, 'addReaction']);
    Route::delete('/announcements/{id}/reaction', [AnnouncementController::class, 'removeReaction']);
    Route::put('/announcements/{id}/pin', [AnnouncementController::class, 'pin']);
    Route::put('/announcements/{id}/unpin', [AnnouncementController::class, 'unpin']);
    Route::delete('/announcements/{id}', [AnnouncementController::class, 'destroy']);

    
    // Authentification
    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);
    Route::put('/me/mobile-numbers', [AuthController::class, 'updateMobileNumbers']);
    
    // Groupes
    Route::get('/group', [GroupController::class, 'index']);
    Route::get('/group/{id}', [GroupController::class, 'show']);
    Route::put('/group/{id}', [GroupController::class, 'update']);
    Route::post('/group/{id}/invite', [GroupController::class, 'generateInvitation']);
    Route::get('/group/{id}/members', [GroupController::class, 'members']);
    
    // Cotisations et paiements
    Route::get('/contributions', [ContributionController::class, 'index']);
    Route::get('/contributions/{id}', [ContributionController::class, 'show']);
    Route::post('/payments', [ContributionController::class, 'storePayment']);
    Route::put('/payments/{id}/confirm', [ContributionController::class, 'confirmPayment']);
    Route::put('/payments/{id}/reject', [ContributionController::class, 'rejectPayment']);
    Route::get('/payments/pending', [ContributionController::class, 'pendingPayments']);
    Route::get('/history', [ContributionController::class, 'history']);
    
    // Tableau de bord
    Route::get('/dashboard', [DashboardController::class, 'index']);
    Route::get('/dashboard/chart', [DashboardController::class, 'chart']);
});