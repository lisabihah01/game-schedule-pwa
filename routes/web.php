<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\ScheduleController;

/* Onboarding Routes */
Route::get('/onboarding', [AuthController::class, 'showOnboarding'])->name('onboarding');
Route::post('/onboarding', [AuthController::class, 'completeOnboarding'])->name('onboarding.complete');
Route::get('/reset', [AuthController::class, 'reset'])->name('reset');

/* Main Dashboard & Schedule Operations */
Route::get('/', [ScheduleController::class, 'index'])->name('dashboard');

Route::post('/schedules', [ScheduleController::class, 'store'])->name('schedules.store');
Route::put('/schedules/{schedule}', [ScheduleController::class, 'update'])->name('schedules.update');
Route::delete('/schedules/{schedule}', [ScheduleController::class, 'destroy'])->name('schedules.destroy');

/* Track Changes Workflow: Propose change & Approve/Reject */
Route::post('/schedules/{schedule}/propose', [ScheduleController::class, 'suggestChange'])->name('schedules.propose');
Route::get('/requests/{changeRequest}/review/{action}', [ScheduleController::class, 'reviewChangeRequest'])->name('requests.review');
