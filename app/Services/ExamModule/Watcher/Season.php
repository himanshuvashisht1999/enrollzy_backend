<?php

namespace App\Services\ExamModule\Watcher;

use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * 27 Nov 2026: when the watcher should look at an official page again, from the exam's / counselling's own dates, so the AI
 * is used only while something can change:
 *  - exam: daily while a step (registration, admit card, exam, answer key, result...) is open or within 3 weeks; every 3 days
 *    when the next step is 3-8 weeks away; weekly when it is further or no dates are known; every 14 days once the cycle is over
 *    (watching for the next cycle's notification);
 *  - counselling: asleep until its exam's result is a week away (checked monthly, or on that day); daily while rounds run and
 *    for 30 days after the result while the schedule is awaited; every 2 days for 30 days after the last round (cut-off lists);
 *    then monthly.
 * Returns [next check (Carbon), reason shown in the CRM].
 */
class Season
{
    public function plan(string $type, int $id, ?Carbon $now = null): array
    {
        $now ??= now();
        return $type === 'counselling' ? $this->counselling($id, $now) : $this->exam($id, $now);
    }

    private function exam(int $examId, Carbon $now): array
    {
        $ev = $this->events('cycle_id', $this->examCycle($examId));
        if (!collect($ev)->contains(fn ($e) => $e['s'])) return [$now->copy()->addDays(7), 'no dates yet: weekly'];
        if ($open = $this->openOrSoon($ev, $now, 21)) return [$now->copy()->addDay(), "{$open} open or near: daily"];
        $next = $this->next($ev, $now);
        if ($next) {
            $days = (int) $now->diffInDays($next['s']);
            return $days <= 60 ? [$now->copy()->addDays(3), "next: {$next['n']} in {$days} days: every 3 days"]
                : [$now->copy()->addDays(7), "next: {$next['n']} in {$days} days: weekly"];
        }
        $last = $this->lastEnd($ev);
        if ($last && $last->lt($now->copy()->subDays(14))) return [$now->copy()->addDays(14), 'cycle over: every 14 days (watching for the next cycle)'];
        // dates are past but some steps (answer key, result) have no date yet: the result may come any day (for 45 days)
        if ($last && $last->gte($now->copy()->subDays(45)) && collect($ev)->contains(fn ($e) => !$e['s'])) return [$now->copy()->addDay(), 'waiting for the result / answer key date: daily'];
        if ($last && $last->lt($now->copy()->subDays(45))) return [$now->copy()->addDays(14), 'cycle over: every 14 days (watching for the next cycle)'];
        return [$now->copy()->addDays(3), 'recently finished: every 3 days'];
    }

    private function counselling(int $cId, Carbon $now): array
    {
        $ev = $this->events('counselling_cycle_id', $this->counsellingCycle($cId));
        if ($ev) {
            if ($open = $this->openOrSoon($ev, $now, 21)) return [$now->copy()->addDay(), "{$open} open or near: daily"];
            $last = $this->lastEnd($ev);
            $next = $this->next($ev, $now);
            if ($next) {
                $days = (int) $now->diffInDays($next['s']);
                if ($days <= 60) return [$now->copy()->addDays(3), "next: {$next['n']} in {$days} days: every 3 days"];
            } elseif ($last && $last->gte($now->copy()->subDays(30))) {
                return [$now->copy()->addDays(2), 'rounds over: every 2 days for 30 days (cut-off lists)'];
            }
            // older rounds belong to last year: fall through to the next exam result
        }
        // no counselling dates soon: follow the exam result(s) the counselling is based on
        $result = $this->resultDate($cId);
        if ($result) {
            $wake = $result->copy()->subDays(7);
            if ($now->lt($wake)) {
                return [$wake->lt($now->copy()->addDays(30)) ? $wake : $now->copy()->addDays(30), 'waiting for the exam result (' . $result->format('j M Y') . '): asleep'];
            }
            if ($now->lt($result->copy()->addDays(30))) return [$now->copy()->addDay(), 'exam result out or due: daily until the schedule is out'];
        }
        return [$now->copy()->addDays($ev ? 30 : 14), $ev ? 'season over: monthly' : 'no dates yet: every 14 days'];
    }

    /** [['n' => name, 's' => ?Carbon start, 'e' => ?Carbon end], ...] (stored in UTC) */
    private function events(string $col, ?int $cycleId): array
    {
        if (!$cycleId) return [];
        return DB::table('exm_cycle_events as ce')->leftJoin('exm_event_types as t', 't.id', '=', 'ce.event_type_id')->where("ce.$col", $cycleId)
            ->get(['t.name', 'ce.label', 'ce.start_at', 'ce.end_at', 'ce.extended_end_at'])
            ->map(fn ($r) => ['n' => trim(($r->name ?: 'Step') . ($r->label ? ' (' . $r->label . ')' : '')),
                's' => $r->start_at ? Carbon::parse($r->start_at, 'UTC') : null,
                'e' => ($r->extended_end_at ?: $r->end_at) ? Carbon::parse($r->extended_end_at ?: $r->end_at, 'UTC') : null])->all();
    }

    private function openOrSoon(array $ev, Carbon $now, int $days): ?string
    {
        foreach ($ev as $e) {
            if (!$e['s']) continue;
            $end = $e['e'] ?? $e['s'];
            if ($e['s']->lte($now->copy()->addDays($days)) && $end->gte($now->copy()->subDays(3))) return $e['n'];
        }
        return null;
    }

    private function next(array $ev, Carbon $now): ?array
    {
        return collect($ev)->filter(fn ($e) => $e['s'] && $e['s']->gt($now))->sortBy(fn ($e) => $e['s']->timestamp)->first();
    }

    private function lastEnd(array $ev): ?Carbon
    {
        return collect($ev)->map(fn ($e) => $e['e'] ?? $e['s'])->filter()->sortByDesc(fn ($d) => $d->timestamp)->first();
    }

    public function examCycle(int $examId): ?int
    {
        return DB::table('exm_cycles')->where('exam_id', $examId)->whereNull('deleted_at')->orderByDesc('is_current')->orderByDesc('year')->value('id');
    }

    public function counsellingCycle(int $cId): ?int
    {
        return DB::table('cns_cycles')->where('counselling_id', $cId)->whereNull('deleted_at')->orderByDesc('is_current')->orderByDesc('year')->value('id');
    }

    /** the earliest result date of the exams the counselling uses (primary exams first) */
    private function resultDate(int $cId): ?Carbon
    {
        $exams = DB::table('cns_counselling_exams')->where('counselling_id', $cId)->orderByRaw("role = 'primary' DESC")->pluck('exam_id');
        $dates = [];
        foreach ($exams as $examId) {
            $cycle = $this->examCycle((int) $examId);
            if (!$cycle) continue;
            $d = DB::table('exm_cycle_events as ce')->join('exm_event_types as t', 't.id', '=', 'ce.event_type_id')->where('ce.cycle_id', $cycle)
                ->whereIn('t.slug', ['result', 'scorecard', 'merit-list'])->whereNotNull('ce.start_at')->min('ce.start_at');
            if ($d) { $dates[] = Carbon::parse($d, 'UTC'); continue; }
            // no result date announced yet: about 4 weeks after the last exam day (estimate, only used to decide when to wake up)
            $exam = DB::table('exm_cycle_events as ce')->join('exm_event_types as t', 't.id', '=', 'ce.event_type_id')->where('ce.cycle_id', $cycle)->where('t.slug', 'exam-date')
                ->selectRaw('MAX(COALESCE(ce.end_at, ce.start_at)) d')->value('d');
            if ($exam) $dates[] = Carbon::parse($exam, 'UTC')->addDays(28);
        }
        return $dates ? collect($dates)->sortBy(fn ($d) => $d->timestamp)->first() : null;
    }
}
