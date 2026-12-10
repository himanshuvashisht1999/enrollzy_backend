<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

/** 30 Nov 2026: call status "Lead Punched" (saved automatically when a punch request is marked punched). Live: database/db_changes_2026_11_30_lead_punched_status.sql */
return new class extends Migration
{
    public function up(): void
    {
        if (!DB::table('calling_status')->where('name', 'Lead Punched')->whereNull('deleted_at')->exists()) {
            DB::table('calling_status')->insert(['name' => 'Lead Punched', 'date_require' => 'no', 'comment_require' => 'no', 'is_more_details' => 'no',
                'is_connected' => 1, 'current_academic_details' => 'no', 'status' => 1, 'created_at' => now(), 'updated_at' => now()]);
        }
    }

    public function down(): void
    {
        DB::table('calling_status')->where('name', 'Lead Punched')->delete();
    }
};
