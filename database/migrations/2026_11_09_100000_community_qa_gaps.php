<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Ask Enrollzy, the rest of the gaps (9 Nov 2026):
 *  - questions: best answer, when the author last read the answers, edited / staff-posted;
 *  - replies: posted by staff from the CRM ("Enrollzy counsellor", admin_id, no website account), edited;
 *  - reports: what visitors flag, reviewed in the CRM;
 *  - members: who joined which community;
 *  - settings.community_rules: the rules shown beside the questions, edited in the CRM.
 * Same changes as database/db_changes_2026_11_09_community.sql (for the live database).
 */
return new class extends Migration
{
    public function up(): void
    {
        Schema::table('community_questions', function (Blueprint $t) {
            if (!Schema::hasColumn('community_questions', 'best_reply_id')) $t->unsignedBigInteger('best_reply_id')->nullable()->after('is_verified');
            if (!Schema::hasColumn('community_questions', 'admin_id')) $t->unsignedBigInteger('admin_id')->nullable()->after('user_id');
            if (!Schema::hasColumn('community_questions', 'author_seen_at')) $t->timestamp('author_seen_at')->nullable()->after('views');
            if (!Schema::hasColumn('community_questions', 'edited_at')) $t->timestamp('edited_at')->nullable()->after('author_seen_at');
        });
        Schema::table('community_replies', function (Blueprint $t) {
            if (!Schema::hasColumn('community_replies', 'admin_id')) $t->unsignedBigInteger('admin_id')->nullable()->after('user_id');
            if (!Schema::hasColumn('community_replies', 'edited_at')) $t->timestamp('edited_at')->nullable()->after('is_active');
        });
        // staff questions / answers have no website account
        DB::statement('ALTER TABLE community_questions MODIFY user_id BIGINT UNSIGNED NULL');
        DB::statement('ALTER TABLE community_replies MODIFY user_id BIGINT UNSIGNED NULL');

        if (!Schema::hasTable('community_reports')) {
            Schema::create('community_reports', function (Blueprint $t) {
                $t->id();
                $t->enum('reportable_type', ['question', 'reply']);
                $t->unsignedBigInteger('reportable_id');
                $t->unsignedBigInteger('user_id')->nullable();
                $t->string('reason', 40);
                $t->string('note', 500)->nullable();
                $t->enum('status', ['open', 'dismissed', 'removed'])->default('open');
                $t->unsignedBigInteger('handled_by')->nullable();
                $t->timestamp('handled_at')->nullable();
                $t->timestamps();
                $t->unique(['reportable_type', 'reportable_id', 'user_id'], 'community_reports_once');
                $t->index(['status', 'created_at']);
            });
        }
        if (!Schema::hasTable('community_members')) {
            Schema::create('community_members', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('category_id');
                $t->unsignedBigInteger('user_id');
                $t->timestamps();
                $t->unique(['category_id', 'user_id']);
                $t->index('user_id');
            });
        }
        if (!Schema::hasColumn('settings', 'community_rules')) {
            Schema::table('settings', fn (Blueprint $t) => $t->longText('community_rules')->nullable());
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('community_reports');
        Schema::dropIfExists('community_members');
        Schema::table('community_questions', fn (Blueprint $t) => $t->dropColumn(['best_reply_id', 'admin_id', 'author_seen_at', 'edited_at']));
        Schema::table('community_replies', fn (Blueprint $t) => $t->dropColumn(['admin_id', 'edited_at']));
        if (Schema::hasColumn('settings', 'community_rules')) Schema::table('settings', fn (Blueprint $t) => $t->dropColumn('community_rules'));
    }
};
