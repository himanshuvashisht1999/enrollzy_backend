<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Support\Facades\DB;

// Cutoff finder: the categories / quotas / exams of a cycle's rounds are read from the index instead of every cutoff row.
return new class extends Migration
{
    public function up(): void
    {
        DB::statement('ALTER TABLE cns_cutoffs ADD INDEX IF NOT EXISTS cns_cutoffs_round_category (round_id, category_id),
            ADD INDEX IF NOT EXISTS cns_cutoffs_round_quota (round_id, quota_id), ADD INDEX IF NOT EXISTS cns_cutoffs_round_exam (round_id, exam_id)');
    }

    public function down(): void
    {
        DB::statement('ALTER TABLE cns_cutoffs DROP INDEX IF EXISTS cns_cutoffs_round_category, DROP INDEX IF EXISTS cns_cutoffs_round_quota, DROP INDEX IF EXISTS cns_cutoffs_round_exam');
    }
};
