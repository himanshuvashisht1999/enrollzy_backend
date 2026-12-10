<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

/**
 * Claim your institution: claims of an organisation (campus_id NULL) or one campus by a website account, and the owners'
 * change requests. Live: database/db_changes_2026_11_19_listing_claims.sql (same tables).
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('listing_claims')) {
            Schema::create('listing_claims', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('user_id');
                $t->unsignedBigInteger('organisation_id');
                $t->char('campus_id', 36)->nullable();
                $t->string('claimant_name', 150);
                $t->string('designation', 150);
                $t->string('phone', 20)->nullable();
                $t->string('official_email', 190);
                $t->timestamp('email_verified_at')->nullable();
                $t->boolean('domain_match')->default(false);
                $t->text('message')->nullable();
                $t->string('document')->nullable();
                $t->string('status', 12)->default('pending');
                $t->string('note', 1000)->nullable();
                $t->unsignedBigInteger('reviewed_by')->nullable();
                $t->timestamp('reviewed_at')->nullable();
                $t->timestamps();
                $t->index(['organisation_id', 'campus_id', 'status'], 'listing_claims_listing_index');
                $t->index(['user_id', 'status'], 'listing_claims_user_index');
                $t->index('status', 'listing_claims_status_index');
            });
        }
        if (!Schema::hasTable('listing_change_requests')) {
            Schema::create('listing_change_requests', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('claim_id');
                $t->unsignedBigInteger('user_id');
                $t->unsignedBigInteger('organisation_id');
                $t->char('campus_id', 36)->nullable();
                $t->longText('changes')->nullable();
                $t->longText('previous')->nullable();
                $t->text('other_changes')->nullable();
                $t->longText('attachments')->nullable();
                $t->string('status', 12)->default('pending');
                $t->longText('applied')->nullable();
                $t->string('note', 1000)->nullable();
                $t->unsignedBigInteger('reviewed_by')->nullable();
                $t->timestamp('reviewed_at')->nullable();
                $t->timestamps();
                $t->index(['claim_id', 'status'], 'listing_change_requests_claim_index');
                $t->index(['organisation_id', 'campus_id', 'status'], 'listing_change_requests_listing_index');
                $t->index('status', 'listing_change_requests_status_index');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('listing_change_requests');
        Schema::dropIfExists('listing_claims');
    }
};
