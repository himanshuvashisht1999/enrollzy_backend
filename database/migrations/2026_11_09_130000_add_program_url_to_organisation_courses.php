<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// The official course page of an E-Learning Platform programme (9 Nov 2026): the website's course page links to it.
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('organisation_courses', 'program_url')) {
            Schema::table('organisation_courses', function (Blueprint $table) {
                $table->string('program_url', 500)->nullable()->after('slug');
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('organisation_courses', 'program_url')) {
            Schema::table('organisation_courses', fn (Blueprint $table) => $table->dropColumn('program_url'));
        }
    }
};
