<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Registration numbers for the new About Us page (live: database/db_changes_2026_11_10_about_page.sql).
return new class extends Migration
{
    private array $cols = ['company_cin', 'dpiit_number', 'gstin', 'udyam_number'];

    public function up(): void
    {
        foreach ($this->cols as $col) {
            if (! Schema::hasColumn('about_us_pages', $col)) {
                Schema::table('about_us_pages', fn (Blueprint $t) => $t->string($col, 40)->nullable());
            }
        }
    }

    public function down(): void
    {
        foreach ($this->cols as $col) {
            if (Schema::hasColumn('about_us_pages', $col)) {
                Schema::table('about_us_pages', fn (Blueprint $t) => $t->dropColumn($col));
            }
        }
    }
};
