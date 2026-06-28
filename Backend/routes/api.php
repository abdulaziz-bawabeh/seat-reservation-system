<?php

use App\Http\Controllers\AdminEventParticipantController;
use App\Http\Controllers\AdminLogController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\BookingController;
use App\Http\Controllers\EventAdminController;
use App\Http\Controllers\EventController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);

Route::post('/forgot-password', [AuthController::class, 'forgotPassword']);
Route::post('/reset-password', [AuthController::class, 'resetPassword']);

Route::middleware('auth:sanctum')->group(function () {
    Route::post('/logout', [AuthController::class, 'logout']);

    Route::middleware('role:user')->prefix('user')->group(function () {
        Route::get('/events/available', [EventController::class, 'available']);
        Route::get('/events/cancelled', [EventController::class, 'cancelledEvents']);
        Route::get('/events/my-cancelled', [EventController::class, 'myCancelledEvents']);
        Route::get('/events/{event}', [EventController::class, 'show']);

        Route::post('/bookings', [BookingController::class, 'store']);
        Route::get('/bookings', [BookingController::class, 'index']);
        Route::patch('/bookings/{booking}/cancel-seats', [BookingController::class, 'cancelSeats']);
        Route::get('/bookings/{booking}/seats', [BookingController::class, 'seats']);

        Route::post('/change-password', [AuthController::class, 'changePassword']);
    });

    Route::middleware('role:admin')->prefix('admin')->group(function () {
        Route::get('/events', [EventAdminController::class, 'index']);
        Route::post('/events', [EventAdminController::class, 'store']);
        Route::patch('/events/{event}/cancel', [EventAdminController::class, 'cancel']);

        Route::get('/events/participants-index', [AdminEventParticipantController::class, 'eventsIndex']);
        Route::get('/events/{event}/participants', [AdminEventParticipantController::class, 'participants']);
        Route::get('/bookings/{booking}/seats', [AdminEventParticipantController::class, 'bookingSeats']);

        Route::get('/logs/events', [AdminLogController::class, 'eventLogs']);
        Route::get('/logs/bookings', [AdminLogController::class, 'bookingLogs']);
        Route::get('/logs/logins', [AdminLogController::class, 'loginLogs']);
    });
});