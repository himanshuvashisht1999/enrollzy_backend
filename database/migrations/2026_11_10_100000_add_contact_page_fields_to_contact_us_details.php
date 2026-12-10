<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// Fields the new Contact Us page uses (live: database/db_changes_2026_11_10_contact_page.sql).
return new class extends Migration
{
    private array $cols = [
        'whatsapp_number' => 30,
        'head_office_city' => 100,
        'head_office_note' => 100,
        'regional_office_city' => 100,
        'regional_office_note' => 100,
        'regional_office_map_url' => 500,
        'grievance_officer_name' => 150,
        'grievance_officer_email' => 150,
    ];

    public function up(): void
    {
        foreach ($this->cols as $col => $len) {
            if (! Schema::hasColumn('contact_us_details', $col)) {
                Schema::table('contact_us_details', function (Blueprint $t) use ($col, $len) {
                    $t->string($col, $len)->nullable();
                });
            }
        }
    }

    public function down(): void
    {
        foreach (array_keys($this->cols) as $col) {
            if (Schema::hasColumn('contact_us_details', $col)) {
                Schema::table('contact_us_details', fn (Blueprint $t) => $t->dropColumn($col));
            }
        }
    }
};
