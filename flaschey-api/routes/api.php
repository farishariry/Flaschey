<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\ConversationController;
use App\Http\Controllers\Api\FriendshipController;
use App\Http\Controllers\Api\MemoryController;
use App\Http\Controllers\Api\ProfileController;
use App\Http\Controllers\Api\TrinkController;
use App\Http\Controllers\Api\TumblerController;
use Illuminate\Support\Facades\Route;

// ── Public ─────────────────────────────────────────────────────────────────────

Route::prefix('auth')->group(function () {
    Route::post('register', [AuthController::class, 'register']);
    Route::post('login',    [AuthController::class, 'login']);
});

// ── Authenticated ──────────────────────────────────────────────────────────────

Route::middleware('auth:sanctum')->group(function () {

    // Auth
    Route::post('auth/logout', [AuthController::class, 'logout']);
    Route::get('auth/me',      [AuthController::class, 'me']);

    // Feed
    Route::get('feed', [TrinkController::class, 'feed']);

    // Trinks
    Route::post('trinks',                      [TrinkController::class, 'store']);
    Route::get('trinks/{trink}',               [TrinkController::class, 'show']);
    Route::delete('trinks/{trink}',            [TrinkController::class, 'destroy']);
    Route::post('trinks/{trink}/pin',          [TrinkController::class, 'pin']);
    Route::post('trinks/{trink}/like',         [TrinkController::class, 'like']);
    Route::post('trinks/{trink}/comments',     [TrinkController::class, 'comment']);

    // Leaderboard
    Route::get('leaderboard/daily',  [TrinkController::class, 'leaderboardDaily']);
    Route::get('leaderboard/weekly', [TrinkController::class, 'leaderboardWeekly']);

    // Profile
    Route::get('profile/trinks',        [ProfileController::class, 'trinks']);
    Route::patch('profile',             [ProfileController::class, 'update']);
    Route::post('profile/avatar',       [ProfileController::class, 'updateAvatar']);
    Route::get('users/{username}',      [ProfileController::class, 'show']);

    // Tumblers
    Route::get('tumblers',              [TumblerController::class, 'index']);
    Route::post('tumblers',             [TumblerController::class, 'store']);
    Route::delete('tumblers/{tumbler}', [TumblerController::class, 'destroy']);

    // Friends
    Route::get('friends',                       [FriendshipController::class, 'friends']);
    Route::get('friends/followers',             [FriendshipController::class, 'followers']);
    Route::get('friends/following',             [FriendshipController::class, 'following']);
    Route::get('friends/suggestions',           [FriendshipController::class, 'suggestions']);
    Route::get('friends/search',                [FriendshipController::class, 'search']);
    Route::get('friends/requests',              [FriendshipController::class, 'pendingRequests']);
    Route::post('friends/request/{user}',       [FriendshipController::class, 'sendRequest']);
    Route::post('friends/accept/{user}',        [FriendshipController::class, 'accept']);
    Route::delete('friends/{user}',             [FriendshipController::class, 'remove']);

    // Memories
    Route::get('memories',          [MemoryController::class, 'index']);
    Route::get('memories/{month}',  [MemoryController::class, 'show']);

    // Inbox / DM
    Route::get('inbox',                                     [ConversationController::class, 'index']);
    Route::post('inbox/start',                              [ConversationController::class, 'start']);
    Route::get('inbox/{conversation}',                      [ConversationController::class, 'messages']);
    Route::post('inbox/{conversation}/messages',            [ConversationController::class, 'send']);
});
