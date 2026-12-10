<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * 29 Nov 2026: Enrollzy Calling App (Android). Calls go out from the caller's own SIM; the app reports each call here.
 * - calling_devices: a staff member's paired phone (token stored as a SHA-256 hash, never in plain text)
 * - call_requests:   "ring on my phone" clicks in the CRM, picked up by the app within a few seconds
 * - phone_calls:     the real call facts the app reports (time, duration, SIM, missed / callback, recording)
 * Live: database/db_changes_2026_11_29_calling_app.sql (same changes, safe to run twice).
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('calling_devices')) {
            Schema::create('calling_devices', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('admin_id')->index();
                $t->string('name', 100)->nullable();
                $t->char('token_hash', 64)->unique();
                $t->json('sims')->nullable();
                $t->string('app_version', 20)->nullable();
                $t->timestamp('last_seen_at')->nullable();
                $t->timestamp('revoked_at')->nullable();
                $t->timestamps();
            });
        }
        if (!Schema::hasTable('call_requests')) {
            Schema::create('call_requests', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('admin_id')->index();
                $t->unsignedBigInteger('customer_id')->index();
                $t->unsignedBigInteger('device_id')->nullable();
                $t->string('status', 12)->default('pending'); // pending, picked, done, expired, refused
                $t->string('note', 160)->nullable();
                $t->timestamp('picked_at')->nullable();
                $t->timestamps();
            });
        }
        if (!Schema::hasTable('phone_calls')) {
            Schema::create('phone_calls', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('admin_id')->index();
                $t->unsignedBigInteger('device_id')->index();
                $t->unsignedBigInteger('customer_id')->nullable()->index();
                $t->unsignedBigInteger('call_request_id')->nullable();
                $t->string('phone', 15);
                $t->string('direction', 10); // outgoing, incoming, missed, rejected
                $t->unsignedTinyInteger('sim_slot')->nullable();
                $t->string('sim_label', 40)->nullable();
                $t->dateTime('started_at')->index();
                $t->unsignedInteger('duration_sec')->default(0);
                $t->string('device_call_key', 64);
                $t->string('recording_path', 255)->nullable();
                $t->unsignedInteger('recording_size')->nullable();
                $t->timestamps();
                $t->unique(['device_id', 'device_call_key']);
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('phone_calls');
        Schema::dropIfExists('call_requests');
        Schema::dropIfExists('calling_devices');
    }
};
