<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// In-house scholarships: the university or college that runs the scholarship itself.
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('scholarships', 'organisation_id')) {
            Schema::table('scholarships', function (Blueprint $t) {
                $t->unsignedBigInteger('organisation_id')->nullable()->after('provider_url')->index();
            });
        }
    }

    public function down(): void
    {
        Schema::table('scholarships', fn (Blueprint $t) => $t->dropColumn('organisation_id'));
    }
};
