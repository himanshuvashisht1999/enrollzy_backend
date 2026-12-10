<?php

namespace App\Support\Calling;

use App\Models\Admin;
use App\Support\CallingApp\CallingApp;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * 2 Dec 2026 (owner): the daily calls report. Each caller SUBMITS today's report with one click (CRM dashboard or the
 * Calling App); the submissions show on the CRM dashboard of the accounts with the report e-mails (owner's list:
 * vinay.singh@enrollzy.com, manpreet.enrollzy@gmail.com; setting calling_app_report_emails). Nothing is e-mailed.
 * 3 Dec 2026 (owner): only five cards: Total calls (numbers dialled) · Talked calls (talk happened, students) · Incoming calls (students
 * who called back) · Do not answer (dialled, not answered) · Total call duration.
 * - Student calls: phone_calls. Other numbers (not students): calling_unknown_calls (a count, no numbers); they count in Total calls,
 *   Do not answer and Total call duration (everything this phone dialled / talked), not in Talked calls or Incoming calls.
 * - Reports submitted before 3 Dec (old eight lines) are shown as: Total = Outgoing, Do not answer = Not picked, Incoming = –.
 * - A submission keeps the numbers as they were when submitted (calling_report_submissions); submitting again updates them.
 */
class DailyCallReport
{
    public const DEFAULT_TO = ['vinay.singh@enrollzy.com', 'manpreet.enrollzy@gmail.com'];
    public const COLS = ['total' => 'Total calls', 'talked' => 'Talked calls', 'incoming' => 'Incoming calls', 'dna' => 'Do not answer',
        'talk_sec' => 'Total call duration'];
    /** one-line meaning of each card (CRM + app) */
    public const HELP = [
        'total' => 'numbers dialled (all outgoing calls, students and other numbers)',
        'talked' => 'calls with students where talk happened (in or out, more than 0 seconds)',
        'incoming' => 'students who called back (each student once, answered or missed)',
        'dna' => 'dialled calls that were not answered',
        'talk_sec' => 'total talking time of all calls (h:mm:ss)',
    ];

    /** the calls side (unknown-call counts) */
    public static function ready(): bool
    {
        return Schema::hasTable('calling_unknown_calls');
    }

    /** submissions (the CRM inbox) */
    public static function submitReady(): bool
    {
        return Schema::hasTable('calling_report_submissions');
    }

    public static function recipientEmails(): array
    {
        $set = CallingApp::ready() ? (string) DB::table('lead_hub_settings')->where('key', 'calling_app_report_emails')->value('value') : '';
        $list = array_values(array_filter(array_map('trim', preg_split('/[\s,;]+/', $set) ?: []), fn ($e) => filter_var($e, FILTER_VALIDATE_EMAIL)));
        return array_map('strtolower', $list ?: self::DEFAULT_TO);
    }

    /** the CRM accounts that receive the reports (by e-mail) */
    public static function recipients()
    {
        return Admin::whereIn(DB::raw('LOWER(email)'), self::recipientEmails())->where('status', 'active')->orderBy('name')->get(['id', 'name', 'email']);
    }

    public static function isRecipient($u): bool
    {
        return $u && in_array(strtolower(trim((string) $u->email)), self::recipientEmails(), true);
    }

    private static function blank(): array
    {
        return array_fill_keys(array_keys(self::COLS), 0);
    }

    /** live numbers per caller for a day (only callers with a call), optionally for some people only */
    public static function build(Carbon $day, ?array $adminIds = null): array
    {
        $from = $day->copy()->startOfDay(); $to = $day->copy()->endOfDay();
        $blank = self::blank();
        $rows = [];
        $sum = "admin_id, SUM(direction = 'outgoing') AS total, SUM(direction = 'outgoing' AND duration_sec = 0) AS dna, SUM(duration_sec) AS talk_sec";
        foreach (['phone_calls' => true, 'calling_unknown_calls' => false] as $table => $students) {
            if (!Schema::hasTable($table)) continue;
            $extra = $students ? ", SUM(duration_sec > 0) AS talked, COUNT(DISTINCT CASE WHEN direction IN ('incoming','missed','rejected') THEN customer_id END) AS incoming" : '';
            $q = DB::table($table)->whereBetween('started_at', [$from, $to])->when($adminIds !== null, fn ($q) => $q->whereIn('admin_id', $adminIds ?: [0]))
                ->groupBy('admin_id')->selectRaw($sum . $extra)->get();
            foreach ($q as $k) {
                $r = $rows[$k->admin_id] ?? $blank;
                $r['total'] += (int) $k->total; $r['dna'] += (int) $k->dna; $r['talk_sec'] += (int) $k->talk_sec;
                if ($students) { $r['talked'] += (int) $k->talked; $r['incoming'] += (int) $k->incoming; }
                $rows[$k->admin_id] = $r;
            }
        }
        $names = DB::table('admin')->whereIn('id', array_keys($rows) ?: [0])->pluck('name', 'id');
        $out = [];
        foreach ($rows as $id => $r) $out[] = ['id' => (int) $id, 'name' => (string) ($names[$id] ?? 'Staff #' . $id)] + $r;
        usort($out, fn ($a, $b) => [$b['total'], $a['name']] <=> [$a['total'], $b['name']]);
        return ['day' => $day->copy()->startOfDay(), 'rows' => $out, 'total' => self::total($out)];
    }

    private static function total(array $rows): array
    {
        $t = self::blank();
        foreach ($rows as $r) foreach ($t as $k => $v) $t[$k] += (int) ($r[$k] ?? 0);
        return $t;
    }

    /** my numbers today (zeros when no calls yet) */
    public static function mine(Admin $u): array
    {
        $r = self::build(Carbon::today(), [$u->id]);
        return ($r['rows'][0] ?? ['id' => (int) $u->id, 'name' => (string) $u->name] + self::blank());
    }

    public static function submission(int $adminId, ?Carbon $day = null): ?object
    {
        if (!self::submitReady()) return null;
        return DB::table('calling_report_submissions')->where('admin_id', $adminId)->where('report_date', ($day ?? Carbon::today())->toDateString())->first();
    }

    /** one click: keep today's numbers as submitted (again = update); returns [ok, message] */
    public static function submit(Admin $u): array
    {
        if (!self::submitReady()) return [false, 'Reports are not set up yet.'];
        $row = self::mine($u);
        $data = json_encode(array_intersect_key($row, self::blank()));
        $today = Carbon::today()->toDateString();
        $exists = DB::table('calling_report_submissions')->where('admin_id', $u->id)->where('report_date', $today)->exists();
        DB::table('calling_report_submissions')->updateOrInsert(['admin_id' => $u->id, 'report_date' => $today],
            ['data' => $data, 'submitted_at' => now(), 'updated_at' => now()] + ($exists ? [] : ['created_at' => now()]));
        $to = self::recipients()->pluck('name')->implode(' and ') ?: 'the report accounts';
        return [true, ($exists ? 'Report updated' : 'Report submitted') . ' to ' . $to . ': ' . $row['total'] . ' calls, ' . self::duration($row['talk_sec']) . ' talk time.'];
    }

    /**
     * the inbox for a day: every submitted report (as submitted) + total, and the calling team members who have not
     * submitted (those who made calls that day come first, with their live numbers)
     */
    public static function inbox(Carbon $day): array
    {
        $subs = self::submitReady() ? DB::table('calling_report_submissions as s')->join('admin as a', 'a.id', '=', 's.admin_id')
            ->where('s.report_date', $day->toDateString())->orderBy('a.name')->get(['s.*', 'a.name']) : collect();
        $rows = [];
        foreach ($subs as $s) {
            $d = self::upgrade(json_decode((string) $s->data, true) ?: []);
            $rows[] = ['id' => (int) $s->admin_id, 'name' => (string) $s->name, 'submitted_at' => Carbon::parse($s->submitted_at)] + array_merge(self::blank(), array_intersect_key($d, self::blank()));
        }
        $done = array_column($rows, 'id');
        $live = collect(self::build($day)['rows'])->keyBy('id');
        $team = app(CommandCenter::class)->callers()->reject(fn ($a) => in_array((int) $a->id, $done, true));
        $missing = $team->map(fn ($a) => ['id' => (int) $a->id, 'name' => (string) $a->name, 'calls' => (int) ($live[$a->id]['total'] ?? 0)])
            ->sortByDesc('calls')->values()->all();
        return ['day' => $day->copy()->startOfDay(), 'rows' => $rows, 'total' => self::total($rows), 'missing' => $missing];
    }

    /** a report submitted before 3 Dec (old eight lines) in the five cards; Incoming was not counted then (shown as –) */
    private static function upgrade(array $d): array
    {
        if (array_key_exists('total', $d) || !array_key_exists('outgoing', $d)) return $d;
        return ['total' => (int) $d['outgoing'], 'talked' => (int) ($d['talked'] ?? 0), 'incoming' => null, 'dna' => (int) ($d['not_picked'] ?? 0), 'talk_sec' => (int) ($d['talk_sec'] ?? 0)];
    }

    public static function duration(int $sec): string
    {
        return sprintf('%d:%02d:%02d', intdiv($sec, 3600), intdiv($sec % 3600, 60), $sec % 60);
    }

    public static function cell(string $key, $value): string
    {
        if ($value === null) return '–';
        return $key === 'talk_sec' ? self::duration((int) $value) : (string) (int) $value;
    }
}
