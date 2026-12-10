<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Enrollzy's online admission partner universities: shown first (with a badge) on the website's Online Degrees pages.
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('organisations', 'is_online_partner')) {
            Schema::table('organisations', function (Blueprint $t) {
                $t->boolean('is_online_partner')->default(false)->after('is_top')->index();
            });
        }
    }

    public function down(): void
    {
        Schema::table('organisations', fn (Blueprint $t) => $t->dropColumn('is_online_partner'));
    }
};
