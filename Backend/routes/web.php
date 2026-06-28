<?php

use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| Web Routes
|--------------------------------------------------------------------------
|
| Here is where you can register web routes for your application. These
| routes are loaded by the RouteServiceProvider and all of them will
| be assigned to the "web" middleware group. Make something great!
|
*/


Route::view('/', 'auth.login');
Route::view('/login', 'auth.login')->name('login');
Route::view('/register', 'auth.register')->name('register');
Route::view('/reset-password', 'auth.reset-password')->name('reset-password');

Route::view('/user/dashboard', 'user.dashboard')->name('user.dashboard');
Route::view('/user/events', 'user.events.index')->name('user.events.index');
Route::view('/user/cancelled-events', 'user.events.cancelled')->name('user.events.cancelled');
Route::view('/user/my-cancelled-events', 'user.events.my-cancelled')->name('user.events.my-cancelled');
Route::view('/user/bookings', 'user.bookings.index')->name('user.bookings.index');
Route::view('/user/change-password', 'user.profile.change-password')->name('user.change-password');

Route::get('/user/events/{id}', function ($id) {
    return view('user.events.show', ['eventId' => $id]);
})->name('user.events.show');

Route::view('/admin/dashboard', 'admin.dashboard')->name('admin.dashboard');
Route::view('/admin/events', 'admin.events.index')->name('admin.events.index');
Route::view('/admin/events/create', 'admin.events.create')->name('admin.events.create');
Route::view('/admin/participants/events', 'admin.participants.events')->name('admin.participants.events');
Route::view('/admin/logs/events', 'admin.logs.events')->name('admin.logs.events');
Route::view('/admin/logs/bookings', 'admin.logs.bookings')->name('admin.logs.bookings');
Route::view('/admin/logs/logins', 'admin.logs.logins')->name('admin.logs.logins');

