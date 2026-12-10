<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Coaching institutes: the rest of the scholarship / admission test shown on the institute page (who can take it,
 * how, its registration fee and what it gives), next to its name, dates and link (2026_11_06 brand fields).
 * TEXT, not VARCHAR: organisations is near MySQL's row-size limit (length is capped in validation).
 */
return new class extends Migration
{
    public const COLUMNS = ['scholarship_test_classes', 'scholarship_test_mode', 'scholarship_test_fee', 'scholarship_test_benefit'];

    public function up(): void
    {
        Schema::table('organisations', function (Blueprint $table) {
            foreach (self::COLUMNS as $name) {
                if (!Schema::hasColumn('organisations', $name)) $table->text($name)->nullable();
            }
        });
    }

    public function down(): void
    {
        Schema::table('organisations', function (Blueprint $table) {
            foreach (self::COLUMNS as $name) {
                if (Schema::hasColumn('organisations', $name)) $table->dropColumn($name);
            }
        });
    }
};
