<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * 29 Nov 2026: Vendor Types master (CRM > Accounting > Vendor Types) and the type picked on each vendor (parties.vendor_type_id).
 * Live: database/db_changes_2026_11_29_vendor_types.sql (same changes, safe to run twice).
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('vendor_types')) {
            Schema::create('vendor_types', function (Blueprint $table) {
                $table->id();
                $table->string('name', 100)->unique();
                $table->string('description', 255)->nullable();
                $table->boolean('status')->default(true);
                $table->unsignedInteger('sort_order')->default(0);
                $table->timestamps();
            });
        }
        if (!Schema::hasColumn('parties', 'vendor_type_id')) {
            Schema::table('parties', function (Blueprint $table) {
                $table->unsignedBigInteger('vendor_type_id')->nullable()->after('party_type')->index();
            });
        }
    }

    public function down(): void
    {
        if (Schema::hasColumn('parties', 'vendor_type_id')) {
            Schema::table('parties', function (Blueprint $table) {
                $table->dropIndex(['vendor_type_id']);
                $table->dropColumn('vendor_type_id');
            });
        }
        Schema::dropIfExists('vendor_types');
    }
};
