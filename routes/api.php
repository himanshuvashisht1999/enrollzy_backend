<?php

use App\Http\Controllers\Api\V1\CounsellingApiController;
use App\Http\Controllers\Api\V1\ExamApiController;
use App\Http\Controllers\Api\V1\ExamBlockApiController;
use App\Http\Controllers\Api\V1\FollowApiController;
use App\Http\Controllers\Api\V1\OrganisationBlockApiController;
use Illuminate\Support\Facades\Route;

/*
| Public, read-only API for the student website (documented in docs/counselling-public-api.md).
| Everything here returns only PUBLISHED data. No login: students are identified by a confirmed
| email / phone only for "follow" and alerts.
*/
Route::prefix('v1')->name('api.v1.')->group(function () {
    // 29 Nov 2026: Enrollzy Calling App (Android). Pairing by a 6-digit code from CRM > Calling App; then a device token.
    Route::prefix('calling-app')->name('calling-app.')->controller(\App\Http\Controllers\Api\V1\CallingAppController::class)->group(function () {
        Route::post('pair', 'pair')->name('pair')->middleware('throttle:10,1');
        Route::middleware([\App\Http\Middleware\CallingDeviceAuth::class, 'throttle:1200,1'])->group(function () {
            Route::post('heartbeat', 'heartbeat')->name('heartbeat');
            Route::post('calls', 'calls')->name('calls');
            Route::post('recording', 'recording')->name('recording');
            Route::post('lookup', 'lookup')->name('lookup');
            Route::post('dial', 'dial')->name('dial');
            Route::post('requests/{id}/result', 'requestResult')->name('request-result')->whereNumber('id');
            // 1 Dec 2026: attendance from the app (office check: App\Support\Attendance\OfficeCheck)
            Route::post('attendance/status', [\App\Http\Controllers\Api\V1\AttendanceAppController::class, 'status'])->name('attendance.status');
            Route::post('attendance/punch', [\App\Http\Controllers\Api\V1\AttendanceAppController::class, 'punch'])->name('attendance.punch')->middleware('throttle:30,1');
            Route::post('attendance/office-setup', [\App\Http\Controllers\Api\V1\AttendanceAppController::class, 'officeSetup'])->name('attendance.office-setup')->middleware('throttle:10,1');
        });
    });
    // ---- Reads: cacheable ----
    Route::middleware(['throttle:cns-public', 'cache.headers:public;max_age=60;etag'])->group(function () {
        Route::get('masters', [CounsellingApiController::class, 'masters'])->name('masters');
        Route::get('counselling', [CounsellingApiController::class, 'index'])->name('counselling.index');
        Route::get('counselling/{slug}', [CounsellingApiController::class, 'show'])->name('counselling.show');
        Route::get('counselling/{slug}/institutes', [CounsellingApiController::class, 'institutes'])->name('counselling.institutes');
        Route::get('counselling/{slug}/cutoffs', [CounsellingApiController::class, 'cutoffs'])->name('counselling.cutoffs');
        Route::get('counselling/{slug}/cutoff-trend', [CounsellingApiController::class, 'cutoffTrend'])->name('counselling.cutoff-trend');
        Route::get('counselling/{slug}/seat-matrix', [CounsellingApiController::class, 'seatMatrix'])->name('counselling.seat-matrix');
        Route::get('exams', [ExamApiController::class, 'index'])->name('exams.index');
        Route::get('exam-lookup', [ExamApiController::class, 'lookup'])->name('exams.lookup');
        Route::get('exams/{slug}', [ExamApiController::class, 'show'])->name('exams.show');
        Route::get('exams/{slug}/counselling', [ExamBlockApiController::class, 'show'])->name('exams.counselling');
        Route::get('organisations/{organisation}/admission-through', [OrganisationBlockApiController::class, 'show'])->name('organisations.admission');
    });

    // ---- Expert documents for the website (signed requests only; App\Support\Experts\Bridge) ----
    Route::middleware('throttle:120,1,expert-docs')->controller(\App\Http\Controllers\Api\V1\ExpertDocsBridgeController::class)->group(function () {
        Route::get('expert-docs', 'show')->name('expert-docs.show');
        Route::post('expert-docs', 'store')->name('expert-docs.store');
        Route::delete('expert-docs', 'destroy')->name('expert-docs.destroy');
    });

    // ---- 5 Dec 2026: website chatbot answers (signed requests from the website only; App\Support\Chat\ChatBot) ----
    Route::middleware('throttle:240,1,chat-bridge')->post('chat', [\App\Http\Controllers\Api\V1\ChatBridgeController::class, 'answer'])->name('chat.answer');

    // ---- Follow and alerts: never cached ----
    Route::middleware('throttle:cns-follow')->post('follow', [FollowApiController::class, 'follow'])->name('follow');
    Route::middleware('throttle:cns-public')->group(function () {
        Route::post('follow/verify-phone', [FollowApiController::class, 'verifyPhone'])->name('follow.verify-phone');
        Route::get('follow/confirm', [FollowApiController::class, 'confirmEmail'])->name('follow.confirm')->middleware('signed');
        Route::get('unsubscribe', [FollowApiController::class, 'unsubscribe'])->name('unsubscribe')->middleware('signed');

        // The inbox token is issued only after an email / phone has been confirmed.
        Route::get('inbox', [FollowApiController::class, 'inbox'])->name('inbox');
        Route::post('inbox/read', [FollowApiController::class, 'markRead'])->name('inbox.read');
        Route::get('follows', [FollowApiController::class, 'follows'])->name('follows');
        Route::post('follows/{subscription}/channels', [FollowApiController::class, 'updateChannels'])->whereNumber('subscription')->name('follows.channels');
        Route::delete('follows/{subscription}', [FollowApiController::class, 'unfollow'])->whereNumber('subscription')->name('follows.destroy');
    });
});
