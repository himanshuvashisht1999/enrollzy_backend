<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

// Counselling rows of an institute with many campuses (NIFT): cutoffs, seat-matrix rows and participants name the campus.
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE cns_cutoffs ADD COLUMN IF NOT EXISTS campus_id CHAR(36) NULL AFTER organisation_id, ADD INDEX IF NOT EXISTS cns_cutoffs_campus_id_index (campus_id)');
        DB::statement('ALTER TABLE cns_seat_matrix_rows ADD COLUMN IF NOT EXISTS campus_id CHAR(36) NULL AFTER organisation_id, ADD INDEX IF NOT EXISTS cns_seat_matrix_rows_campus_id_index (campus_id)');
        DB::statement('ALTER TABLE cns_participants ADD COLUMN IF NOT EXISTS campus_id CHAR(36) NULL AFTER organisation_id, ADD INDEX IF NOT EXISTS cns_participants_campus_id_index (campus_id)');
        DB::statement('ALTER TABLE cns_participants ADD UNIQUE INDEX IF NOT EXISTS cns_participants_unique_campus (cycle_id, organisation_id, course_id, quota_id, campus_id)');
        DB::statement('ALTER TABLE cns_participants DROP INDEX IF EXISTS cns_participants_unique');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE cns_participants DROP INDEX IF EXISTS cns_participants_unique_campus, DROP INDEX IF EXISTS cns_participants_campus_id_index, DROP COLUMN IF EXISTS campus_id');
        DB::statement('ALTER TABLE cns_seat_matrix_rows DROP INDEX IF EXISTS cns_seat_matrix_rows_campus_id_index, DROP COLUMN IF EXISTS campus_id');
        DB::statement('ALTER TABLE cns_cutoffs DROP INDEX IF EXISTS cns_cutoffs_campus_id_index, DROP COLUMN IF EXISTS campus_id');
    }
};
