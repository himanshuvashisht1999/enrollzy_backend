<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/** 30 Nov 2026: "Punch lead" requests (App\Support\Calling\LeadPunch). Live: database/db_changes_2026_11_30_lead_punches.sql */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('lead_punches')) {
            Schema::create('lead_punches', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('customer_id')->index();
                $t->unsignedBigInteger('calling_history_id')->nullable();
                $t->unsignedBigInteger('requested_by');
                $t->unsignedBigInteger('punch_to')->nullable();
                $t->string('university', 255)->default('');
                $t->text('message');
                $t->string('status', 10)->default('open');
                $t->unsignedBigInteger('done_by')->nullable();
                $t->timestamp('done_at')->nullable();
                $t->string('done_note', 300)->nullable();
                $t->timestamps();
                $t->index(['status', 'punch_to']);
            });
        }
        if (Schema::hasTable('lead_hub_settings') && !DB::table('lead_hub_settings')->where('key', 'calling_app_punch_to')->exists()) {
            $id = DB::table('admin')->where('name', 'like', 'Manpreet%')->orderBy('id')->value('id');
            if ($id) DB::table('lead_hub_settings')->insert(['key' => 'calling_app_punch_to', 'value' => (string) $id, 'updated_at' => now()]);
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('lead_punches');
    }
};
