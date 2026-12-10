<?php

namespace App\Services\ExamModule\Watcher;

use App\Models\ExamModule\CycleEvent;
use App\Models\ExamModule\WatchChange;
use App\Models\ExamModule\WatchNotice;
use App\Models\ExamModule\WatchSource;
use App\Services\GeminiOrganisationScraperService;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * 27 Nov 2026: Official Site Watcher (CRM > Exam Module > Official Site Watcher).
 *
 * For every public exam and counselling with an official website (plus any page added in the CRM), on the schedule from Season:
 *  1. read the page (free); unchanged page = nothing else happens;
 *  2. changed page (and the daily AI limit not reached) = Claude (or Gemini) compares it with the dates we hold and lists
 *     date changes, new dates, official notices and new cut-off / seat-matrix files, each with the exact words from the page;
 *  3. safety: a value counts only when its quoted words are really on the official page (and the date is in the quote);
 *     notices and files only when their link is on the page and on the official site;
 *  4. verified date changes and notices go live by themselves (switches in the CRM), everything else waits for approval;
 *     every change keeps its old value, so it can be undone with one click.
 */
class Watcher
{
    public array $log = [];

    public function __construct(private PageReader $reader, private Season $season) {}

    /** the latest visible official notices for the public exam / counselling page (API: 'official_updates') */
    public static function officialUpdates(string $type, int $id, int $limit = 8): array
    {
        return rescue(fn () => DB::table('exm_watch_notices')->where(['entity_type' => $type, 'entity_id' => $id, 'is_visible' => 1])
            ->orderByRaw('COALESCE(notice_date, DATE(created_at)) DESC')->orderByDesc('id')->limit($limit)->get(['title', 'url', 'notice_date', 'kind', 'created_at'])
            ->map(fn ($n) => ['title' => $n->title, 'url' => $n->url, 'date' => $n->notice_date ?: substr((string) $n->created_at, 0, 10), 'kind' => $n->kind])->all(), [], false);
    }

    public function settings(): object
    {
        return DB::table('exm_watch_settings')->orderBy('id')->first() ?? (object) ['enabled' => 1, 'engine' => 'claude', 'claude_model' => 'claude-sonnet-5-5',
            'max_ai_calls_per_day' => 30, 'auto_apply_dates' => 1, 'auto_publish_notices' => 1, 'min_confidence' => 0.85, 'notify_email' => null];
    }

    /** adds a source for every public exam / counselling with an official website; follows a changed website on auto-added rows */
    public function syncSources(): int
    {
        $added = 0;
        $rows = DB::table('exm_exams')->where('status', 1)->where('visibility', 'public')->where('is_archived', 0)->whereNull('deleted_at')
            ->whereNotNull('official_website')->where('official_website', '!=', '')->get(['id', 'official_website as url'])->map(fn ($r) => ['exam', $r->id, $r->url, 'Official website'])
            ->merge(DB::table('cns_counsellings')->where('is_active', 1)->where('visibility', 'public')->where('is_archived', 0)->whereNull('deleted_at')
                ->get(['id', 'official_website', 'registration_portal_url'])->flatMap(fn ($r) => array_filter([
                    $r->official_website ? ['counselling', $r->id, $r->official_website, 'Official website'] : null,
                    $r->registration_portal_url && rtrim($r->registration_portal_url, '/') !== rtrim((string) $r->official_website, '/') ? ['counselling', $r->id, $r->registration_portal_url, 'Registration portal'] : null,
                ])));
        foreach ($rows as [$type, $id, $url, $label]) {
            $url = trim((string) $url);
            if (!preg_match('~^https?://~i', $url) || preg_match('~example\.(org|com)~i', $url)) continue;
            $src = WatchSource::where(['entity_type' => $type, 'entity_id' => $id, 'auto_added' => true, 'label' => $label])->first();
            if (!$src) {
                WatchSource::create(['entity_type' => $type, 'entity_id' => $id, 'url' => $url, 'label' => $label, 'auto_added' => true, 'is_active' => true]);
                $added++;
            } elseif ($src->url !== $url) {
                $src->update(['url' => $url, 'content_hash' => null, 'last_text' => null, 'last_links' => null, 'next_check_at' => null]);
            }
        }
        return $added;
    }

    public function aiCallsToday(): int
    {
        return WatchSource::where('last_ai_at', '>=', now()->startOfDay())->count();
    }

    /** checks the sources that are due (or one source / all with $force); returns a summary */
    public function runDue(?int $sourceId = null, bool $force = false, int $limit = 500): array
    {
        $q = WatchSource::where('is_active', true);
        if ($sourceId) $q->where('id', $sourceId);
        elseif (!$force) $q->where(fn ($w) => $w->whereNull('next_check_at')->orWhere('next_check_at', '<=', now()));
        $sum = ['checked' => 0, 'unchanged' => 0, 'changed' => 0, 'failed' => 0, 'ai' => 0, 'auto_applied' => 0, 'pending' => 0, 'notices' => 0, 'waiting_budget' => 0];
        foreach ($q->orderBy('next_check_at')->limit($limit)->get() as $src) {
            $r = $this->check($src, (bool) $sourceId);
            $sum['checked']++;
            foreach ($r as $k => $v) if (is_int($v) && isset($sum[$k])) $sum[$k] += $v;
        }
        return $sum;
    }

    /** one source; $manual = "Check now" in the CRM (ignores the schedule, still respects the daily AI limit) */
    public function check(WatchSource $src, bool $manual = false): array
    {
        $out = ['unchanged' => 0, 'changed' => 0, 'failed' => 0, 'ai' => 0, 'auto_applied' => 0, 'pending' => 0, 'notices' => 0, 'waiting_budget' => 0];
        $page = $this->reader->read($src->url);
        [$next, $why] = $this->season->plan($src->entity_type, (int) $src->entity_id);
        $src->last_checked_at = now();
        $src->season = mb_substr($why, 0, 40);
        $src->next_check_at = $next;
        if (!$page['ok']) {
            $src->last_status = mb_substr($page['status'], 0, 190);
            $src->save();
            $out['failed'] = 1;
            return $out;
        }
        if ($src->content_hash === $page['hash']) {
            $src->last_status = 'no change';
            $src->save();
            $out['unchanged'] = 1;
            return $out;
        }
        // first visit of a page whose exam / counselling is out of season (next check more than a day and a half away): just keep
        // the page as the starting point, no AI. Only in-season pages get an AI check on their first visit.
        if ($src->content_hash === null && $next->gt(now()->addHours(36))) {
            $src->forceFill(['content_hash' => $page['hash'], 'last_text' => $page['text'], 'last_links' => json_encode($page['links'], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE)]);
            $src->last_status = 'first visit: page saved (out of season, no AI)';
            $src->save();
            $out['unchanged'] = 1;
            return $out;
        }
        $out['changed'] = 1;
        $set = $this->settings();
        if ($this->aiCallsToday() >= (int) $set->max_ai_calls_per_day) {
            // keep the old fingerprint so the change is picked up again tomorrow
            $src->last_status = 'page changed: waiting for tomorrow (daily AI limit reached)';
            $src->next_check_at = now()->addDay()->startOfDay()->addHours(6);
            $src->save();
            $out['waiting_budget'] = 1;
            return $out;
        }

        $oldLinks = array_column(json_decode((string) $src->last_links, true) ?: [], 1);
        $newLinks = array_values(array_filter($page['links'], fn ($l) => !in_array($l[1], $oldLinks, true)));
        try {
            [$ai, $engine] = $this->ask($src, $page, $newLinks, $set);
        } catch (\Throwable $e) {
            Log::warning('Exam watcher AI failed', ['source' => $src->id, 'error' => $e->getMessage()]);
            $src->last_status = mb_substr('page changed, AI failed: ' . $e->getMessage(), 0, 190);
            $src->next_check_at = now()->addDay();
            $src->save();
            $out['failed'] = 1;
            return $out;
        }
        $out['ai'] = 1;
        $src->forceFill(['content_hash' => $page['hash'], 'last_text' => $page['text'], 'last_links' => json_encode($page['links'], JSON_UNESCAPED_SLASHES | JSON_UNESCAPED_UNICODE),
            'last_changed_at' => now(), 'last_ai_at' => now()]);
        $res = $this->process($src, $page, $ai, $engine, $set);
        $src->last_status = mb_substr("page changed: {$res['auto_applied']} applied, {$res['pending']} for approval, {$res['notices']} notices", 0, 190);
        // something was applied: the schedule may have moved (e.g. a new date close by)
        if ($res['auto_applied']) { [$n2, $w2] = $this->season->plan($src->entity_type, (int) $src->entity_id); $src->next_check_at = $n2; $src->season = mb_substr($w2, 0, 40); }
        $src->save();
        return array_merge($out, $res);
    }

    // ---------------------------------------------------------------- AI

    private function ask(WatchSource $src, array $page, array $newLinks, object $set): array
    {
        $prompt = $this->prompt($src, $page, $newLinks);
        // the page's own site, plus the official file servers its documents live on (e.g. NTA keeps PDFs on cdnbbsr.s3waas.gov.in)
        $domains = [$this->regDomain($src->url)];
        [, , $events] = $this->context($src);
        $docUrls = DB::table('exm_cycle_events')->whereIn('id', array_column($events, 'id') ?: [0])->whereNotNull('source_url')->pluck('source_url')->all();
        foreach (array_merge($docUrls, array_column($page['links'], 1)) as $u) {
            if ($this->official((string) $u, $src) && preg_match('/\.(pdf)(\?|$)|\/uploads\//i', (string) $u)) $domains[] = $this->regDomain((string) $u);
        }
        $domains = array_slice(array_values(array_unique(array_filter($domains))), 0, 6);
        $engines = $set->engine === 'gemini' ? ['gemini', 'claude'] : ['claude', 'gemini'];
        $last = null;
        foreach ($engines as $engine) {
            try {
                $svc = app(GeminiOrganisationScraperService::class)->useEngine($engine);
                if ($engine === 'claude') config(['services.anthropic.model' => $set->claude_model ?: 'claude-sonnet-5-5', 'services.anthropic.effort' => 'low']);
                $data = $svc->runJsonCommand($prompt, ['date_changes', 'new_dates', 'notices', 'cutoff_files'], false, null, $domains ?: null);
                return [$data, $engine === 'claude' ? ($set->claude_model ?: 'claude') : 'gemini'];
            } catch (\Throwable $e) {
                $last = $e;
                Log::info("Exam watcher: {$engine} failed, trying the other engine", ['error' => $e->getMessage()]);
            }
        }
        throw $last ?? new \Exception('no AI engine configured');
    }

    private function prompt(WatchSource $src, array $page, array $newLinks): string
    {
        [$name, $cycleLine, $events] = $this->context($src);
        $evLines = $events ? implode("\n", array_map(fn ($e) => "#{$e['id']} | {$e['type']}" . ($e['label'] ? " | {$e['label']}" : '') . " | start: " . ($e['start'] ?? 'not announced')
            . ' | end: ' . ($e['end'] ?? '-') . " | {$e['precision']}" . ($e['status'] ? " | status: {$e['status']}" : ''), $events)) : '(no dates recorded yet)';
        $docs = DB::table('exm_cycle_events')->whereIn('id', array_column($events, 'id') ?: [0])->whereNotNull('source_url')->distinct()->pluck('source_url')
            ->filter(fn ($u) => $this->official((string) $u, $src))->take(6)->implode("
");
        $types = DB::table('exm_event_types')->where('status', 1)->orderBy('sort_order')->pluck('slug')->implode(', ');
        $linkList = implode("\n", array_map(fn ($l) => "- {$l[0]} => {$l[1]}", array_slice($newLinks ?: $page['links'], 0, 150)));
        $text = mb_substr($page['text'], 0, 60000);
        return <<<TXT
You check the OFFICIAL website of "{$name}" ({$src->entity_type}) for an Indian education portal. {$cycleLine}
Official page: {$src->url}

DATES WE CURRENTLY SHOW (times in India time):
{$evLines}

OFFICIAL DOCUMENTS OUR DATES CAME FROM (open them and the newest schedule / notice links below with web_fetch):
{$docs}

LINKS ON THE PAGE (new since our last check, or all if first check):
{$linkList}

PAGE TEXT:
<<<
{$text}
>>>

Task: check EVERY row of our dates against the official page and the newest official schedule notice / bulletin (open the PDFs). A different end date, an extended window or a newly announced date is exactly what we need. You may open linked notices (PDF or pages) on the same official website with web_fetch if a link looks like a new schedule or notice; never use any other website and never answer from memory.
Rules:
- Report only facts written on the official page or an official notice it links to. If unsure, leave it out.
- "evidence_quote": copy 5-40 consecutive words EXACTLY as written in the source that contain the date (no paraphrase); "evidence_url": the page or PDF where the quote is.
- Dates as YYYY-MM-DD, with " HH:MM" (24 h, India time) only when a time is written. Use the date of THIS cycle ({$cycleLine}), not past years.
- date_changes: an existing row (#id) whose date on the official site differs from ours, or whose "not announced" date is now announced, or a result / answer key now declared (status "declared"), postponed or cancelled.
- new_dates: a step we do not have at all (event_type must be one of: {$types}).
- notices: official notices / public notices / press releases / information bulletins listed on the page (title exactly as written, absolute URL, date if shown). Max 15, newest first. Skip menu items, tenders, recruitment and old-year items.
- cutoff_files: links to opening/closing rank lists, cut-off lists, seat matrix or seat allotment result files.
Reply with ONLY this JSON:
{"date_changes":[{"event_id":0,"start":"","end":"","precision":"exact|month_only|tentative","status":"","evidence_quote":"","evidence_url":"","confidence":0.0}],
 "new_dates":[{"event_type":"","label":"","start":"","end":"","precision":"exact","evidence_quote":"","evidence_url":"","confidence":0.0}],
 "notices":[{"title":"","url":"","date":"","kind":"notice|bulletin|admit_card|result|seat_matrix|cutoff|other"}],
 "cutoff_files":[{"title":"","url":"","kind":"cutoff|seat_matrix|allotment"}]}
TXT;
    }

    /** [display name, cycle line, events of the current cycle] */
    public function context(WatchSource $src): array
    {
        $isExam = $src->entity_type === 'exam';
        $row = DB::table($isExam ? 'exm_exams' : 'cns_counsellings')->where('id', $src->entity_id)->first(['name', 'short_name']);
        $name = $row ? trim($row->name . ($row->short_name && $row->short_name !== $row->name ? " ({$row->short_name})" : '')) : $src->entity_type . ' #' . $src->entity_id;
        $cycleId = $isExam ? $this->season->examCycle((int) $src->entity_id) : $this->season->counsellingCycle((int) $src->entity_id);
        $cycle = $cycleId ? DB::table($isExam ? 'exm_cycles' : 'cns_cycles')->where('id', $cycleId)->first(['year', 'session_label', 'timezone']) : null;
        $tz = $cycle->timezone ?? 'Asia/Kolkata';
        $cycleLine = $cycle ? "Current cycle: {$cycle->year}" . ($cycle->session_label ? " {$cycle->session_label}" : '') . '.' : 'No cycle recorded.';
        $events = [];
        if ($cycleId) {
            $fmt = fn ($v) => $v ? Carbon::parse($v, 'UTC')->setTimezone($tz)->format('Y-m-d H:i') : null;
            $q = DB::table('exm_cycle_events as ce')->leftJoin('exm_event_types as t', 't.id', '=', 'ce.event_type_id')->leftJoin('cns_rounds as r', 'r.id', '=', 'ce.round_id')
                ->where($isExam ? 'ce.cycle_id' : 'ce.counselling_cycle_id', $cycleId)->orderBy('ce.sort_order')->orderBy('ce.id')
                ->get(['ce.id', 't.slug', 'ce.label', 'r.name as round', 'ce.start_at', 'ce.end_at', 'ce.extended_end_at', 'ce.date_precision', 'ce.manual_status']);
            foreach ($q as $e) $events[] = ['id' => $e->id, 'type' => $e->slug ?: 'step', 'label' => trim(($e->round ? $e->round . ' ' : '') . (string) $e->label),
                'start' => $fmt($e->start_at), 'end' => $fmt($e->extended_end_at ?: $e->end_at), 'precision' => $e->date_precision, 'status' => $e->manual_status, 'extended' => (bool) $e->extended_end_at];
        }
        return [$name, $cycleLine, $events, $cycleId, $tz];
    }

    // ---------------------------------------------------------------- checking and applying

    private function process(WatchSource $src, array $page, array $ai, string $engine, object $set): array
    {
        $res = ['auto_applied' => 0, 'pending' => 0, 'notices' => 0];
        [, , $events, $cycleId, $tz] = $this->context($src);
        $byId = collect($events)->keyBy('id');
        $cycleYear = $cycleId ? (int) DB::table($src->entity_type === 'exam' ? 'exm_cycles' : 'cns_cycles')->where('id', $cycleId)->value('year') : 0;
        $minConf = (float) $set->min_confidence;
        $pageLinks = array_column($page['links'], 1);

        foreach ((array) ($ai['date_changes'] ?? []) as $c) {
            $id = (int) ($c['event_id'] ?? 0);
            if (!$id || !$byId->has($id)) continue;
            $cur = $byId[$id];
            $start = $this->date($c['start'] ?? null); $end = $this->date($c['end'] ?? null);
            $status = in_array($c['status'] ?? '', array_keys(CycleEvent::MANUAL_STATUSES), true) ? $c['status'] : null;
            if (!$start && !$end && !$status) continue;
            // the same as we already show: nothing to do
            if (($start === null || substr((string) $cur['start'], 0, strlen($start)) === $start) && ($end === null || substr((string) $cur['end'], 0, strlen($end)) === $end) && (!$status || $status === $cur['status'])) continue;
            [$found, $note] = $this->verify($page['text'], $c, [$start, $end], $src);
            $proposed = ['start' => $start, 'end' => $end, 'precision' => in_array($c['precision'] ?? '', ['exact', 'month_only', 'tentative'], true) ? $c['precision'] : 'exact', 'status' => $status, 'tz' => $tz];
            $summary = "{$cur['type']}" . ($cur['label'] ? " ({$cur['label']})" : '') . ': ' . ($cur['start'] ?? 'not announced') . ($cur['end'] ? " to {$cur['end']}" : '')
                . ' -> ' . ($start ?? $cur['start'] ?? '?') . ($end ? " to $end" : '') . ($status ? " [$status]" : '');
            $auto = $set->auto_apply_dates && $found && (float) ($c['confidence'] ?? 0) >= $minConf && $this->sane($start) && $this->sane($end);
            // a date with an extension (extended last date) is checked by hand: the official text may mean the original or the extended date
            if ($end && !empty($cur['extended'])) { $auto = false; $note = $note . '; has an extension: check by hand'; }
            $ch = $this->record($src, 'date_change', $id, $summary, $proposed, $c, $found, $note, $engine);
            if ($auto && $this->applyChange($ch, null, true)) $res['auto_applied']++; else $res['pending']++;
        }

        foreach ((array) ($ai['new_dates'] ?? []) as $c) {
            $type = DB::table('exm_event_types')->where('slug', (string) ($c['event_type'] ?? ''))->first(['id', 'name']);
            $start = $this->date($c['start'] ?? null); $end = $this->date($c['end'] ?? null);
            if (!$type || !$start || !$cycleId) continue;
            $label = mb_substr(trim((string) ($c['label'] ?? '')), 0, 120);
            // already there (same step and label): it is a change, not a new date
            if ($byId->first(fn ($e) => $e['type'] === ($c['event_type'] ?? '') && mb_strtolower((string) $e['label']) === mb_strtolower($label))) continue;
            [$found, $note] = $this->verify($page['text'], $c, [$start, $end], $src);
            $proposed = ['event_type_id' => $type->id, 'label' => $label ?: null, 'start' => $start, 'end' => $end, 'precision' => in_array($c['precision'] ?? '', ['exact', 'month_only', 'tentative'], true) ? $c['precision'] : 'exact', 'tz' => $tz, 'cycle_id' => $cycleId];
            $summary = "New: {$type->name}" . ($label ? " ($label)" : '') . " {$start}" . ($end ? " to $end" : '');
            // new counselling steps need a round: always for approval
            $auto = $src->entity_type === 'exam' && $set->auto_apply_dates && $found && (float) ($c['confidence'] ?? 0) >= $minConf && $this->sane($start) && $this->sane($end);
            $ch = $this->record($src, 'new_date', null, $summary, $proposed, $c, $found, $note, $engine);
            if ($auto && $this->applyChange($ch, null, true)) $res['auto_applied']++; else $res['pending']++;
        }

        foreach (array_merge(array_map(fn ($n) => $n + ['_file' => 0], (array) ($ai['notices'] ?? [])), array_map(fn ($n) => $n + ['_file' => 1], (array) ($ai['cutoff_files'] ?? []))) as $n) {
            $url = trim((string) ($n['url'] ?? '')); $title = trim(preg_replace('/\s+/u', ' ', (string) ($n['title'] ?? '')));
            if (!preg_match('~^https?://~i', $url) || $title === '' || !$this->official($url, $src)) continue;
            // an old year's bulletin / notice (e.g. a 2024 bulletin still linked from the page) is not news
            preg_match_all('/(?<!\d)(20\d{2})(?!\d)/', $title . ' ' . $url, $yrs);
            if ($cycleYear && $yrs[1] && max(array_map('intval', $yrs[1])) < $cycleYear - 1) continue;
            // a date in the file address (e.g. NTA's .../uploads/2026/10/202610302102025182.pdf = 30 Oct 2026) when none is shown
            if (empty($n['date']) && preg_match('~/(20\d{2})(\d{2})(\d{2})\d*\.pdf~i', $url, $dm) && checkdate((int) $dm[2], (int) $dm[3], (int) $dm[1])) $n['date'] = "{$dm[1]}-{$dm[2]}-{$dm[3]}";
            $onPage = in_array($url, $pageLinks, true);
            $titleFound = PageReader::contains($page['text'], $title);
            $kind = $n['_file'] ? (in_array($n['kind'] ?? '', ['seat_matrix', 'allotment'], true) ? 'seat_matrix' : 'cutoff')
                : (in_array($n['kind'] ?? '', ['notice', 'bulletin', 'admit_card', 'result', 'seat_matrix', 'cutoff', 'other'], true) ? $n['kind'] : 'notice');
            $notice = WatchNotice::firstOrNew(['entity_type' => $src->entity_type, 'entity_id' => $src->entity_id, 'url' => mb_substr($url, 0, 600)]);
            if ($notice->exists) continue;
            $notice->fill(['source_id' => $src->id, 'title' => mb_substr($title, 0, 500), 'notice_date' => $this->date($n['date'] ?? null) ? substr($this->date($n['date']), 0, 10) : null,
                'kind' => $kind, 'title_found' => $titleFound, 'is_visible' => $set->auto_publish_notices && $onPage && $titleFound])->save();
            $res['notices']++;
            if ($n['_file']) {
                // a new cut-off / seat list: the team imports it with the counselling import tool
                $this->record($src, 'cutoff_file', null, 'New ' . str_replace('_', ' ', $kind) . " file: {$title}", ['url' => $url, 'title' => $title], ['evidence_url' => $url, 'confidence' => 1], $onPage, $onPage ? 'link is on the official page' : 'link not found on the page', $engine);
                $res['pending']++;
            }
        }
        if ($res['auto_applied'] || $res['notices']) $this->ping($src);
        return $res;
    }

    /** [quote found on the official page (with the date in it), note] */
    private function verify(string $text, array $c, array $dates, WatchSource $src): array
    {
        $quote = trim((string) ($c['evidence_quote'] ?? ''));
        $url = (string) ($c['evidence_url'] ?? '');
        if ($quote === '') return [false, 'no quote given'];
        if ($url && !$this->official($url, $src)) return [false, 'source is not the official site'];
        $onPage = PageReader::contains($text, $quote);
        if (!$onPage && $url && $url !== $src->url && preg_match('~^https?://~i', $url)) {
            // the quote is in a linked official page: read it (PDFs cannot be checked here, so they wait for approval)
            $p = $this->reader->read($url);
            if ($p['ok']) $onPage = PageReader::contains($p['text'], $quote);
        }
        if (!$onPage && $url && $this->confirmed($url, $quote, array_filter($dates))) return [true, 'in an official PDF: confirmed by a second AI'];
        if (!$onPage) return [false, 'quote not found on the official page (or it is in a PDF)'];
        foreach (array_filter($dates) as $d) if (!$this->dateInQuote($quote, $d)) return [false, "date $d is not in the quote"];
        return [true, 'quote found on the official page'];
    }

    /**
     * A date the first AI read in an official PDF (which this server cannot read): the other engine opens the same file on its own
     * and must find the same date in the same words. Both must agree; otherwise the change waits for approval.
     */
    private function confirmed(string $url, string $quote, array $dates): bool
    {
        if (!$dates || !preg_match('~^https?://~i', $url)) return false;
        $set = $this->settings();
        $other = $set->engine === 'gemini' ? 'claude' : 'gemini';
        $ask = "Open this official document: {$url}
Find the sentence or table row that matches: \"{$quote}\".
Copy it EXACTLY as written in the document (5-40 words). If the document does not contain it, say so.
Reply with ONLY JSON: {\"found\": true|false, \"quote\": \"\"}";
        try {
            if ($other === 'claude') config(['services.anthropic.model' => $set->claude_model ?: 'claude-sonnet-5-5', 'services.anthropic.effort' => 'low']);
            $r = app(GeminiOrganisationScraperService::class)->useEngine($other)->runJsonCommand($ask, ['found'], false, null, [$this->regDomain($url)]);
        } catch (\Throwable $e) {
            Log::info('Exam watcher: second check failed', ['url' => $url, 'error' => $e->getMessage()]);
            return false;
        }
        if (empty($r['found']) || empty($r['quote'])) return false;
        foreach ($dates as $d) if (!$this->dateInQuote((string) $r['quote'], $d)) return false;
        return true;
    }

    private function dateInQuote(string $quote, string $date): bool
    {
        $t = strtotime(substr($date, 0, 10)); if (!$t) return false;
        $d = (int) date('j', $t); $m = (int) date('n', $t);
        $q = mb_strtolower($quote);
        $months = [1 => 'jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
        if (preg_match('/\b0?' . $d . '\s*[\.\/-]\s*0?' . $m . '\b/', $q)) return true;
        $dayOk = (bool) preg_match('/\b0?' . $d . '(st|nd|rd|th)?\b/', $q);
        $monthOk = str_contains($q, $months[$m]) || ($m === 9 && str_contains($q, 'sept'));
        return $dayOk && $monthOk;
    }

    private function record(WatchSource $src, string $kind, ?int $eventId, string $summary, array $proposed, array $c, bool $found, string $note, string $engine): WatchChange
    {
        return WatchChange::create(['source_id' => $src->id, 'entity_type' => $src->entity_type, 'entity_id' => $src->entity_id, 'kind' => $kind, 'event_id' => $eventId,
            'summary' => mb_substr($summary, 0, 1000), 'proposed' => $proposed, 'evidence_quote' => mb_substr((string) ($c['evidence_quote'] ?? ''), 0, 2000),
            'evidence_url' => mb_substr((string) ($c['evidence_url'] ?? $src->url), 0, 600), 'confidence' => min(1, max(0, (float) ($c['confidence'] ?? 0))),
            'quote_found' => $found, 'status' => 'pending', 'status_note' => mb_substr($note, 0, 190), 'ai_engine' => mb_substr($engine, 0, 60)]);
    }

    /** applies a date change / new date (approval in the CRM, or automatically); false when it could not be applied */
    public function applyChange(WatchChange $ch, ?int $userId = null, bool $auto = false): bool
    {
        if (!in_array($ch->kind, ['date_change', 'new_date'], true) || $ch->status !== 'pending') return false;
        $p = $ch->proposed ?? [];
        try {
            DB::transaction(function () use ($ch, $p) {
                $tz = $p['tz'] ?? 'Asia/Kolkata';
                $local = fn ($v) => $v ? Carbon::parse($v, 'UTC')->setTimezone($tz) : null;
                if ($ch->kind === 'date_change') {
                    $ev = CycleEvent::findOrFail($ch->event_id);
                    $raw = $ev->getRawOriginal();
                    $ch->before = array_intersect_key($raw, array_flip(['start_at', 'end_at', 'extended_end_at', 'date_precision', 'manual_status', 'source_url', 'last_verified_at']));
                    if (!empty($p['start'])) $ev->start_at = $this->withTime($p['start'], $local($raw['start_at'] ?? null), '00:00');
                    if (!empty($p['end'])) {
                        $ev->end_at = $this->withTime($p['end'], $local($raw['end_at'] ?? null), '23:50');
                        // an extension stays unless the new last date is later than it
                        if (!empty($raw['extended_end_at']) && Carbon::parse($raw['extended_end_at'], 'UTC')->lte(Carbon::parse($ev->getAttributes()['end_at'], 'UTC'))) $ev->extended_end_at = null;
                    }
                    if (!empty($p['start']) || !empty($p['end'])) $ev->date_precision = $p['precision'] ?? 'exact';
                    if (!empty($p['status'])) $ev->manual_status = $p['status'];
                } else {
                    $ev = new CycleEvent(['cycle_id' => $p['cycle_id'], 'event_type_id' => $p['event_type_id'], 'label' => $p['label'] ?? null, 'applies_to_all_stages' => true,
                        'sort_order' => (int) DB::table('exm_cycle_events')->where('cycle_id', $p['cycle_id'])->max('sort_order') + 1]);
                    $ev->start_at = $this->withTime($p['start'], null, '00:00');
                    if (!empty($p['end'])) $ev->end_at = $this->withTime($p['end'], null, '23:50');
                    $ev->date_precision = $p['precision'] ?? 'exact';
                }
                if ($ch->evidence_url && preg_match('~^https?://~i', $ch->evidence_url)) $ev->source_url = $ch->evidence_url;
                $ev->last_verified_at = now();
                $ev->save();
                $ch->event_id = $ev->id;
            });
        } catch (\Throwable $e) {
            $ch->update(['status' => 'failed', 'status_note' => mb_substr('could not apply: ' . $e->getMessage(), 0, 190)]);
            return false;
        }
        $ch->status = $auto ? 'auto_applied' : 'applied';
        $ch->decided_by = $userId;
        $ch->decided_at = now();
        $ch->save();
        if (!$auto && $ch->source) $this->ping($ch->source);
        return true;
    }

    /** puts the old values back (date change) or removes the date the watcher added */
    public function undo(WatchChange $ch, ?int $userId = null): bool
    {
        if (!in_array($ch->status, ['applied', 'auto_applied'], true) || !$ch->event_id) return false;
        if ($ch->kind === 'date_change' && is_array($ch->before)) {
            DB::table('exm_cycle_events')->where('id', $ch->event_id)->update($ch->before + ['updated_at' => now()]);
        } elseif ($ch->kind === 'new_date') {
            CycleEvent::where('id', $ch->event_id)->first()?->delete();
        } else {
            return false;
        }
        $ch->update(['status' => 'undone', 'decided_by' => $userId, 'decided_at' => now()]);
        return true;
    }

    private function withTime(string $date, ?Carbon $old, string $default): string
    {
        if (preg_match('/^\d{4}-\d{2}-\d{2} \d{2}:\d{2}$/', $date)) return $date;
        return substr($date, 0, 10) . ' ' . ($old ? $old->format('H:i') : $default);
    }

    private function date(?string $v): ?string
    {
        $v = trim((string) $v);
        if (preg_match('/^(\d{4}-\d{2}-\d{2})(?:[ T](\d{2}:\d{2}))?/', $v, $m) && strtotime($m[1])) return $m[1] . (isset($m[2]) ? ' ' . $m[2] : '');
        return null;
    }

    /** a date within a sensible window (not years old, not years ahead) */
    private function sane(?string $d): bool
    {
        if ($d === null) return true;
        $t = strtotime(substr($d, 0, 10));
        return $t && $t > strtotime('-200 days') && $t < strtotime('+600 days');
    }

    public function regDomain(?string $url): ?string
    {
        $h = preg_replace('/^www\./', '', strtolower((string) parse_url((string) $url, PHP_URL_HOST)));
        if (!$h) return null;
        $p = explode('.', $h); $n = count($p);
        if ($n < 2) return $h;
        $sld = $p[$n - 2] . '.' . $p[$n - 1];
        return in_array($sld, ['ac.in', 'edu.in', 'co.in', 'org.in', 'gov.in', 'nic.in', 'res.in', 'net.in'], true) && $n >= 3 ? $p[$n - 3] . '.' . $sld : $sld;
    }

    /** the same site as the watched page / the entity's official website, or a government / academic site */
    private function official(string $url, WatchSource $src): bool
    {
        $d = $this->regDomain($url);
        if (!$d) return false;
        $own = array_filter([$this->regDomain($src->url)]);
        return in_array($d, $own, true) || (bool) preg_match('/\.(gov\.in|nic\.in|ac\.in|edu\.in|res\.in)$/', (string) parse_url($url, PHP_URL_HOST));
    }

    /** tells Bing / Yandex the exam / counselling page changed (Google reads the sitemap dates) */
    private function ping(WatchSource $src): void
    {
        rescue(function () use ($src) {
            $base = \App\Services\Seo\IndexNow::base();
            $slug = DB::table($src->entity_type === 'exam' ? 'exm_exams' : 'cns_counsellings')->where('id', $src->entity_id)->value('slug');
            if ($base && $slug) \App\Services\Seo\IndexNow::submit(["$base/" . ($src->entity_type === 'exam' ? 'exam' : 'counselling') . '/' . rawurlencode($slug)]);
        }, null, false);
    }
}
