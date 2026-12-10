<?php

namespace App\Console\Commands;

use App\Services\ExamModule\Watcher\Watcher;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;

/**
 * 27 Nov 2026: Official Site Watcher run (scheduled daily, routes/console.php). Reads the exam / counselling official pages that
 * are due (each one's own schedule, App\Services\ExamModule\Watcher\Season), asks the AI only about pages that changed, applies
 * verified dates and notices, queues the rest. Switch, AI engine and daily AI limit: CRM > Exam Module > Official Site Watcher.
 *   php artisan exm:watch                 the due pages
 *   php artisan exm:watch --source=12     one page now
 *   php artisan exm:watch --all           every page now (still within the daily AI limit)
 */
class ExamWatch extends Command
{
    protected $signature = 'exm:watch {--source= : check one source now} {--all : check every source now} {--limit=300 : most pages per run}';
    protected $description = 'Read exam and counselling official websites and apply verified date / notice changes';

    public function handle(Watcher $w): int
    {
        @set_time_limit(0);
        $set = $w->settings();
        if (!$set->enabled && !$this->option('source')) {
            $this->info('The watcher is switched off in the CRM.');
            return self::SUCCESS;
        }
        $added = $w->syncSources();
        $sum = $w->runDue($this->option('source') ? (int) $this->option('source') : null, (bool) $this->option('all'), (int) $this->option('limit'));
        $line = sprintf('%s: %d pages read (%d unchanged, %d changed, %d failed), %d AI checks, %d changes applied, %d waiting for approval, %d notices%s%s',
            now()->format('j M Y H:i'), $sum['checked'], $sum['unchanged'], $sum['changed'], $sum['failed'], $sum['ai'], $sum['auto_applied'], $sum['pending'], $sum['notices'],
            $sum['waiting_budget'] ? ", {$sum['waiting_budget']} changed pages wait for tomorrow (AI limit)" : '', $added ? ", {$added} new pages added" : '');
        DB::table('exm_watch_settings')->where('id', DB::table('exm_watch_settings')->min('id'))->update(['last_run_at' => now(), 'last_run_summary' => $line, 'updated_at' => now()]);
        $this->info($line);
        if (($sum['auto_applied'] || $sum['pending']) && !empty($set->notify_email)) {
            rescue(fn () => Mail::raw($line . "\n\nReview: " . url('/admin/exam-module/watcher'), fn ($m) => $m->to($set->notify_email)->subject('Exam watcher: ' . ($sum['auto_applied'] + $sum['pending']) . ' changes found')), null, false);
        }
        return self::SUCCESS;
    }
}
