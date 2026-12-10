<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/** A programme's total fee after the scholarship every student gets (e.g. Shoolini Online); total_fees stays the regular fee. The website shows both. */
return new class extends Migration
{
    public function up(): void
    {
        if (Schema::hasColumn('organisation_courses', 'fee_after_scholarship')) return;
        Schema::table('organisation_courses', function (Blueprint $table) {
            $table->decimal('fee_after_scholarship', 10, 2)->nullable()->after('total_fees');
        });
    }

    public function down(): void
    {
        if (!Schema::hasColumn('organisation_courses', 'fee_after_scholarship')) return;
        Schema::table('organisation_courses', fn (Blueprint $table) => $table->dropColumn('fee_after_scholarship'));
    }
};
