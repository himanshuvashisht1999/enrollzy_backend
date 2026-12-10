<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

// A scheme's own list of approved / notified institutes: the link to the official list and a short note shown with it.
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('scholarships', function (Blueprint $t) {
            if (!Schema::hasColumn('scholarships', 'institute_list_url')) $t->string('institute_list_url', 500)->nullable()->after('provider_url');
            if (!Schema::hasColumn('scholarships', 'institute_list_note')) $t->string('institute_list_note', 255)->nullable()->after('institute_list_url');
        });
    }

    public function down(): void
    {
        Schema::table('scholarships', fn (Blueprint $t) => $t->dropColumn(['institute_list_url', 'institute_list_note']));
    }
};
