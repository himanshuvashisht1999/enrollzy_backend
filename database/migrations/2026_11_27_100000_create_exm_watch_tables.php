<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 27 Nov 2026: Official-site watcher (Exam Module > Official Site Watcher). Each exam / counselling official page is read on a
 * schedule that follows its own dates; when the page changes, Claude (or Gemini) reads it, and the dates, official notices and
 * new cut-off files it finds are applied (only when the exact words are on the official page) or queued for approval.
 */
return new class extends Migration
{
    public function up(): void
    {
        if (!Schema::hasTable('exm_watch_settings')) {
            Schema::create('exm_watch_settings', function (Blueprint $t) {
                $t->id();
                $t->boolean('enabled')->default(true);
                $t->string('engine', 20)->default('claude');            // claude | gemini (the other is the fallback)
                $t->string('claude_model', 60)->default('claude-sonnet-5-5');
                $t->unsignedInteger('max_ai_calls_per_day')->default(30);
                $t->boolean('auto_apply_dates')->default(true);        // verified date changes go live without approval
                $t->boolean('auto_publish_notices')->default(true);    // official notices (title found on the page, link on the official site)
                $t->decimal('min_confidence', 3, 2)->default(0.85);
                $t->string('notify_email')->nullable();
                $t->timestamp('last_run_at')->nullable();
                $t->text('last_run_summary')->nullable();
                $t->timestamps();
            });
            DB::table('exm_watch_settings')->insert(['created_at' => now(), 'updated_at' => now()]);
        }

        if (!Schema::hasTable('exm_watch_sources')) {
            Schema::create('exm_watch_sources', function (Blueprint $t) {
                $t->id();
                $t->string('entity_type', 20);                          // exam | counselling
                $t->unsignedBigInteger('entity_id');
                $t->string('label')->nullable();
                $t->string('url', 600);
                $t->boolean('is_active')->default(true);
                $t->boolean('auto_added')->default(false);              // from the exam's / counselling's official website field
                $t->string('season', 40)->nullable();                   // why the next check is when it is (shown in the CRM)
                $t->timestamp('next_check_at')->nullable();
                $t->timestamp('last_checked_at')->nullable();
                $t->string('last_status', 190)->nullable();
                $t->char('content_hash', 40)->nullable();
                $t->timestamp('last_changed_at')->nullable();
                $t->timestamp('last_ai_at')->nullable();
                $t->mediumText('last_text')->nullable();
                $t->longText('last_links')->nullable();                 // JSON [[text, url], ...]
                $t->timestamps();
                $t->index(['entity_type', 'entity_id']);
                $t->index(['is_active', 'next_check_at']);
            });
        }

        if (!Schema::hasTable('exm_watch_changes')) {
            Schema::create('exm_watch_changes', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('source_id')->nullable();
                $t->string('entity_type', 20);
                $t->unsignedBigInteger('entity_id');
                $t->string('kind', 30);                                 // date_change | new_date | cutoff_file | info
                $t->unsignedBigInteger('event_id')->nullable();         // exm_cycle_events row changed / created
                $t->text('summary');
                $t->longText('proposed')->nullable();                   // JSON
                $t->longText('before')->nullable();                     // JSON, for undo
                $t->text('evidence_quote')->nullable();
                $t->string('evidence_url', 600)->nullable();
                $t->decimal('confidence', 3, 2)->nullable();
                $t->boolean('quote_found')->default(false);
                $t->string('status', 20)->default('pending');           // pending | applied | auto_applied | rejected | undone | failed
                $t->string('status_note')->nullable();
                $t->string('ai_engine', 60)->nullable();
                $t->unsignedBigInteger('decided_by')->nullable();
                $t->timestamp('decided_at')->nullable();
                $t->timestamps();
                $t->index(['status', 'created_at']);
                $t->index(['entity_type', 'entity_id']);
            });
        }

        if (!Schema::hasTable('exm_watch_notices')) {
            Schema::create('exm_watch_notices', function (Blueprint $t) {
                $t->id();
                $t->unsignedBigInteger('source_id')->nullable();
                $t->string('entity_type', 20);
                $t->unsignedBigInteger('entity_id');
                $t->string('title', 500);
                $t->string('url', 600);
                $t->date('notice_date')->nullable();
                $t->string('kind', 30)->default('notice');              // notice | cutoff | seat_matrix | result | bulletin | admit_card | other
                $t->boolean('is_visible')->default(true);
                $t->boolean('title_found')->default(false);
                $t->timestamps();
                $t->unique(['entity_type', 'entity_id', 'url'], 'exm_watch_notices_unique');
            });
        }
    }

    public function down(): void
    {
        Schema::dropIfExists('exm_watch_notices');
        Schema::dropIfExists('exm_watch_changes');
        Schema::dropIfExists('exm_watch_sources');
        Schema::dropIfExists('exm_watch_settings');
    }
};
