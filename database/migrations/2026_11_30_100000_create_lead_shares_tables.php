<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * 30 Nov 2026: "Send details" - a personal details page per student (enrollzy.com/d/{code}) sent by SMS from the
 * caller's phone (Calling App), with open / click tracking. call_requests gets kind + payload so the phone app can
 * also be asked to send an SMS (app 1.1+ only).
 * Live: database/db_changes_2026_11_30_lead_shares.sql (same changes, safe to run twice).
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('lead_shares')) {
            Schema::create('lead_shares', function (Blueprint $t) {
                $t->id();
                $t->string('code', 12)->unique();
                $t->unsignedBigInteger('customer_id')->index();
                $t->unsignedBigInteger('admin_id')->index();
                $t->json('items');
                $t->string('note', 300)->nullable();
                $t->string('first_name', 60)->nullable();
                $t->string('sender_name', 60)->nullable();
                $t->unsignedBigInteger('call_request_id')->nullable();
                $t->unsignedInteger('opened_count')->default(0);
                $t->timestamp('first_opened_at')->nullable();
                $t->timestamp('last_opened_at')->nullable();
                $t->timestamp('expires_at')->nullable();
                $t->timestamps();
            });
        }
        if (!Schema::hasTable('lead_share_events')) {
            Schema::create('lead_share_events', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('share_id')->index();
                $t->string('type', 20); // open, course, university, scholarship, link, whatsapp, callback
                $t->string('ref', 60)->nullable();
                $t->timestamp('created_at')->nullable();
            });
        }
        if (Schema::hasTable('call_requests') && !Schema::hasColumn('call_requests', 'kind')) {
            Schema::table('call_requests', function (Blueprint $t) {
                $t->string('kind', 8)->default('call')->after('device_id');
                $t->text('payload')->nullable()->after('kind');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('lead_share_events');
        Schema::dropIfExists('lead_shares');
        if (Schema::hasColumn('call_requests', 'kind')) {
            Schema::table('call_requests', fn (Blueprint $t) => $t->dropColumn(['kind', 'payload']));
        }
    }
};
