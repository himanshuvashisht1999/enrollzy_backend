<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Claim your institution, owner tools: enquiries linked to the institution page they came from (shown to an owner only when
 * staff switch leads_access on), and owners' replies to reviews. Live: database/db_changes_2026_11_19_listing_owner_tools.sql.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasColumn('listing_claims', 'leads_access')) {
            Schema::table('listing_claims', fn (Blueprint $t) => $t->boolean('leads_access')->default(false)->after('domain_match'));
        }
        Schema::table('leads', function (Blueprint $t) {
            if (!Schema::hasColumn('leads', 'organisation_id')) $t->unsignedBigInteger('organisation_id')->nullable();
            if (!Schema::hasColumn('leads', 'campus_id')) $t->char('campus_id', 36)->nullable();
            if (!Schema::hasColumn('leads', 'shared_with_institution')) $t->boolean('shared_with_institution')->default(false);
        });
        if (!Schema::hasTable('listing_review_replies')) {
            Schema::create('listing_review_replies', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('claim_id');
                $t->unsignedBigInteger('user_id');
                $t->unsignedBigInteger('organisation_id');
                $t->char('campus_id', 36)->nullable();
                $t->string('review_key', 80);
                $t->string('review_excerpt', 500)->nullable();
                $t->text('reply');
                $t->string('status', 12)->default('pending');
                $t->string('note', 1000)->nullable();
                $t->unsignedBigInteger('reviewed_by')->nullable();
                $t->timestamp('reviewed_at')->nullable();
                $t->timestamps();
                $t->index(['review_key', 'status'], 'listing_review_replies_key_index');
                $t->index('status', 'listing_review_replies_status_index');
                $t->index('claim_id', 'listing_review_replies_claim_index');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('listing_review_replies');
    }
};
