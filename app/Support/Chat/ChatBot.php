<?php

namespace App\Support\Chat;

use App\Support\ListingInvites\Ai;
use App\Support\ListingInvites\Invites;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

/**
 * The website chatbot's brain (5 Dec 2026, owner: "AI bot on our data"). The website (enrollzy_frontend ChatController) sends
 * the visitor's question over the signed /api/v1/chat bridge; this class looks up Enrollzy's OWN data for it (published
 * universities / colleges / coaching institutes / schools with their programmes and fees, courses, exams and their dates),
 * and asks the AI (Gemini, Claude if Gemini fails) to answer ONLY from that data. When the data has no answer, the bot says
 * so and offers a counsellor (handoff): it never invents a college, a fee, a date or a ranking. Links are only ever
 * Enrollzy pages found in the data. Every question + answer is kept in chatbot_logs (no names or numbers).
 */
class ChatBot
{
    private const STOP = ['the', 'and', 'for', 'with', 'what', 'which', 'when', 'where', 'how', 'who', 'are', 'is', 'was', 'can', 'you', 'your',
        'tell', 'about', 'give', 'show', 'list', 'best', 'top', 'good', 'please', 'want', 'need', 'any', 'all', 'from', 'into', 'this', 'that',
        'there', 'have', 'has', 'does', 'did', 'will', 'would', 'should', 'could', 'fee', 'fees', 'cost', 'price', 'course', 'courses', 'college',
        'colleges', 'university', 'universities', 'school', 'schools', 'institute', 'coaching', 'admission', 'admissions', 'exam', 'exams',
        'date', 'dates', 'kya', 'hai', 'hain', 'kab', 'kaise', 'kitni', 'kitna', 'mein', 'me', 'ka', 'ki', 'ke', 'ko', 'se', 'aur', 'bhi',
        'mujhe', 'muje', 'batao', 'bataye', 'chahiye', 'near', 'india', 'indian', 'year', 'years', 'detail', 'details', 'info', 'information',
        'hello', 'hii', 'hey', 'thanks', 'thank', 'okay', 'ok', 'yes', 'no', 'not', 'also', 'more', 'than', 'then', 'its', 'my', 'get'];

    private const TYPES = [1 => 'University', 2 => 'College', 3 => 'Coaching institute', 4 => 'School'];

    /** degree short forms as the question has them ("btech") => as course names write them ("B.Tech") */
    private const DEGREES = ['btech' => 'B.Tech', 'mtech' => 'M.Tech', 'bsc' => 'B.Sc', 'msc' => 'M.Sc', 'bcom' => 'B.Com', 'mcom' => 'M.Com',
        'bed' => 'B.Ed', 'bdes' => 'B.Des', 'mdes' => 'M.Des', 'bpharm' => 'B.Pharm', 'llb' => 'LL.B', 'llm' => 'LL.M', 'barch' => 'B.Arch'];

    /** short course names => the full name some programmes use */
    private const FULL = ['mba' => 'Master of Business Administration', 'bba' => 'Bachelor of Business Administration', 'bca' => 'Bachelor of Computer Applications',
        'mca' => 'Master of Computer Applications', 'btech' => 'Bachelor of Technology', 'mtech' => 'Master of Technology', 'bcom' => 'Bachelor of Commerce',
        'mcom' => 'Master of Commerce', 'bsc' => 'Bachelor of Science', 'msc' => 'Master of Science', 'bdes' => 'Bachelor of Design', 'mdes' => 'Master of Design',
        'cse' => 'Computer Science', 'ece' => 'Electronics', 'ai' => 'Artificial Intelligence', 'ml' => 'Machine Learning', 'hr' => 'Human Resource'];

    /** Rs 12,96,000 (Indian grouping) */
    public static function rupees(float $v): string
    {
        $n = (string) (int) round($v);
        if (strlen($n) <= 3) return $n;
        $last = substr($n, -3); $rest = substr($n, 0, -3);
        return preg_replace('/\B(?=(\d{2})+(?!\d))/', ',', $rest) . ',' . $last;
    }

    /** a word as it may be written in names: btech -> [btech, B.Tech] */
    private static function forms(string $w): array
    {
        return array_values(array_unique(array_filter([$w, self::DEGREES[$w] ?? null])));
    }

    /** the question's useful words: "fees of BTech at Chandigarh University" -> ['btech', 'chandigarh'] */
    public static function words(string $q): array
    {
        $q = mb_strtolower(preg_replace('/[^\p{L}\p{N}\s.&-]+/u', ' ', $q));
        $q = str_replace(['b.tech', 'm.tech', 'b.sc', 'm.sc', 'b.com', 'm.com', 'b.a.', 'm.a.', 'b.ed', 'mba.', 'bba.'], ['btech', 'mtech', 'bsc', 'msc', 'bcom', 'mcom', 'ba ', 'ma ', 'bed', 'mba', 'bba'], $q);
        $w = array_filter(preg_split('/\s+/', $q), fn ($x) => mb_strlen($x) >= 3 && !in_array($x, self::STOP, true) && !is_numeric($x));
        return array_slice(array_values(array_unique($w)), 0, 8);
    }

    /**
     * AI step 1: the question as clean search terms. Short forms expanded (CU -> Chandigarh University), Hindi / Hinglish and
     * spelling mistakes turned into English names, follow-ups ("uski fees") resolved from the earlier chat. null if the AI fails.
     */
    public static function understand(string $question, array $history = []): ?array
    {
        $talk = collect($history)->take(-4)->map(fn ($h) => ($h['role'] === 'user' ? 'Student' : 'Assistant') . ': ' . mb_substr((string) $h['text'], 0, 300))->implode("\n") ?: '(none)';
        $prompt = <<<TXT
You turn a student's question for an Indian education website into search terms. The question may be in English, Hinglish or Hindi script, with spelling mistakes and short forms. Use the earlier chat to resolve words like "uski", "its", "wahan", "same college".
EARLIER CHAT:
{$talk}
QUESTION: {$question}
Rules:
- institutions: names as officially written, short forms expanded (CU -> Chandigarh University, NIFT -> National Institute of Fashion Technology, LPU -> Lovely Professional University, DU -> University of Delhi, IIT Bombay -> Indian Institute of Technology Bombay, Allen -> Allen Career Institute). A city that is only a campus goes in cities ("NIFT Delhi" -> institution "National Institute of Fashion Technology", city "Delhi").
- courses: standard course names ("btech cse" -> "B.Tech Computer Science", "MBA", "BCA", "B.Des", "MBBS").
- exams: short official names (JEE Main, NEET UG, CAT, CUET UG, CLAT, NIFT).
- cities: Indian city or state names in English.
- online: true only if they ask about online / distance degrees.
Use [] when there is none.
Reply with ONLY this JSON: {"institutions":[],"courses":[],"exams":[],"cities":[],"online":false,"topic":"fees|dates|admission|courses|eligibility|facilities|general|other"}
TXT;
        try {
            [$d] = Ai::ask($prompt, ['institutions', 'courses', 'exams', 'cities', 'online', 'topic']);
        } catch (\Throwable $e) {
            return null;
        }
        $clean = fn ($a, int $n) => array_slice(array_values(array_unique(array_filter(array_map(fn ($x) => trim(mb_substr((string) $x, 0, 80)), (array) $a), fn ($x) => mb_strlen($x) >= 2))), 0, $n);
        return ['institutions' => $clean($d['institutions'] ?? [], 3), 'courses' => $clean($d['courses'] ?? [], 3), 'exams' => $clean($d['exams'] ?? [], 3),
            'cities' => $clean($d['cities'] ?? [], 2), 'online' => !empty($d['online']), 'topic' => (string) ($d['topic'] ?? '')];
    }

    private const ORG_COLS = ['id', 'name', 'short_name', 'slug', 'organisation_type_id', 'head_office_location', 'established_year', 'ownership_type', 'university_type'];

    /** published institutions matching one name (best first) */
    private static function findOrgs(string $name, int $limit = 2)
    {
        $lname = mb_strtolower(trim($name));
        $words = array_values(array_filter(preg_split('/[\s,().\-\/]+/', $lname), fn ($w) => mb_strlen($w) >= 2 && !in_array($w, ['of', 'the', 'and', 'for', 'in', 'at', 'university', 'college', 'institute', 'school', 'india'], true)));
        $rows = DB::table('organisations')->where('status', 1)->whereIn('organisation_type_id', array_keys(self::TYPES))
            ->where(function ($q) use ($lname, $words) {
                $q->where('name', 'like', "%$lname%")->orWhere('short_name', $lname)->orWhere('brand_name', 'like', "%$lname%");
                if ($words) $q->orWhere(function ($q) use ($words) { foreach ($words as $w) $q->where('name', 'like', "%$w%"); });
            })->limit(30)->get(self::ORG_COLS);
        return $rows->sortByDesc(function ($o) use ($lname) {
            $n = mb_strtolower($o->name);
            return ($n === $lname ? 100 : 0) + (mb_strtolower((string) $o->short_name) === $lname ? 90 : 0) + (str_starts_with($n, $lname) ? 70 : 0)
                + (str_contains($n, $lname) ? 60 : 0) - mb_strlen($n) / 100;
        })->values()->take($limit);
    }

    /** a course name as SQL word groups: "B.Tech Computer Science" -> [['b.tech', 'btech'...], ['computer'], ['science']] */
    private static function courseWords(string $course): array
    {
        $out = [];
        foreach (preg_split('/[\s,()\/]+/', mb_strtolower($course)) as $w) {
            $w = trim($w, '.-');
            if (mb_strlen($w) < 2 || in_array($w, ['in', 'of', 'and', 'with', 'hons', 'honours', 'course', 'degree', 'programme', 'program', 'online', 'distance', 'regular', 'full', 'time', 'part'], true)) continue;
            $plain = str_replace('.', '', $w);
            $out[] = array_values(array_unique(array_filter([$w, $plain, self::DEGREES[$plain] ?? null, self::FULL[$plain] ?? null])));
        }
        return array_slice($out, 0, 4);
    }

    /** SQL "(c.name LIKE ? ...)" for one course: every word group must match: [sql, bindings] */
    private static function courseSql(array $groups, string $col = 'c.name'): array
    {
        $parts = []; $b = [];
        foreach ($groups as $forms) {
            $parts[] = '(' . implode(' OR ', array_fill(0, count($forms), "$col LIKE ?")) . ')';
            foreach ($forms as $f) $b[] = "%$f%";
        }
        return [$parts ? '(' . implode(' AND ', $parts) . ')' : '1=0', $b];
    }

    /** Enrollzy facts for the question: [context text, allowed links]. Uses the AI's search terms, else the question's words. */
    public static function context(string $question, ?array $terms = null): array
    {
        if ($terms === null || !array_filter([$terms['institutions'], $terms['courses'], $terms['exams'], $terms['cities'], $terms['online']])) {
            return self::contextFromWords($question);
        }
        $lines = []; $links = [];
        $link = function (string $title, ?string $url) use (&$links) { if ($url) $links[$url] = $title; return $url; };
        $courseGroups = array_values(array_filter(array_map(fn ($c) => self::courseWords($c), $terms['courses'])));
        $courseSqls = array_map(fn ($g) => self::courseSql($g), $courseGroups);
        $anyCourse = function ($q) use ($courseSqls) {                  // programme name matches any asked course
            $q->where(function ($q) use ($courseSqls) { foreach ($courseSqls as [$s, $b]) $q->orWhereRaw($s, $b); });
        };

        // institutions: named ones; else the city (+ course) ones; else online partners (+ course)
        $orgs = collect();
        foreach ($terms['institutions'] as $n) $orgs = $orgs->merge(self::findOrgs($n));
        $cityFilter = function ($q) use ($terms) {
            $q->whereIn('id', DB::table('campuses')->whereNull('deleted_at')->where('status', 1)
                ->where(function ($q) use ($terms) { foreach ($terms['cities'] as $c) $q->orWhere('city', 'like', "%$c%")->orWhere('state', 'like', "%$c%"); })
                ->select('organisation_id'));
        };
        if ($orgs->isEmpty() && ($terms['cities'] || $terms['online'] || ($courseSqls && !$terms['exams']))) {
            $orgs = DB::table('organisations')->where('status', 1)->whereIn('organisation_type_id', array_keys(self::TYPES))
                ->when($terms['cities'] && !$terms['online'], $cityFilter)
                ->when($terms['online'], fn ($q) => $q->where('is_online_partner', 1))
                ->when($courseSqls, fn ($q) => $q->whereExists(function ($x) use ($anyCourse, $terms) {
                    $x->from('organisation_courses as oc')->join('courses as c', 'c.id', '=', 'oc.course_id')->whereColumn('oc.organisation_id', 'organisations.id')
                        ->where('oc.status', 1)->when($terms['online'], fn ($q) => $q->whereNull('oc.campus_id'));
                    $anyCourse($x);
                }))
                ->orderByDesc('is_top')->orderBy('sort_order')->limit($terms['online'] ? 8 : 6)->get(self::ORG_COLS);
        }
        $orgs = $orgs->unique('id')->take(8);

        foreach ($orgs as $o) {
            $page = Invites::pageUrl($o);
            $l = ($terms['online'] ? 'ONLINE DEGREE PARTNER (Enrollzy handles admissions; the programmes below are ONLINE programmes): ' : 'INSTITUTION: ')
                . $o->name . ($o->short_name ? " ({$o->short_name})" : '') . ' | ' . (self::TYPES[(int) $o->organisation_type_id] ?? 'Institution');
            if ($o->head_office_location) $l .= " | {$o->head_office_location}";
            if ($o->established_year) $l .= " | established {$o->established_year}";
            if ($o->university_type || $o->ownership_type) $l .= ' | ' . trim(($o->university_type ?: '') . ' ' . ($o->ownership_type ?: ''));
            if ($page) $l .= ' | Enrollzy page: ' . $link($o->name, $page);
            $cities = DB::table('campuses')->where('organisation_id', $o->id)->whereNull('deleted_at')->where('status', 1)->distinct()->limit(8)->pluck('city')->filter()->implode(', ');
            if ($cities) $l .= " | campuses in: $cities";
            $q = DB::table('organisation_courses as oc')->join('courses as c', 'c.id', '=', 'oc.course_id')->where('oc.organisation_id', $o->id)->where('oc.status', 1)
                ->when($terms['online'], fn ($q) => $q->whereNull('oc.campus_id'));
            $asked = $courseSqls ? (clone $q)->where(fn ($w) => $anyCourse($w))->limit(12)->get(['c.name', 'oc.total_fees', 'oc.fees', 'oc.fee_min', 'oc.duration']) : collect();
            $progs = $asked->isNotEmpty() ? $asked : $q->limit($courseSqls ? 6 : 10)->get(['c.name', 'oc.total_fees', 'oc.fees', 'oc.fee_min', 'oc.duration']);
            if ($courseSqls && $asked->isEmpty()) $l .= "\n  (no programme matching " . implode(' / ', $terms['courses']) . ' is listed here; other programmes:)';
            foreach ($progs as $p) {
                $fee = $p->total_fees ?: ($p->fees ?: $p->fee_min);
                $l .= "\n  - " . ($terms['online'] ? 'online programme' : 'programme') . ": {$p->name}" . ($p->duration ? " | {$p->duration}" : '') . ($fee ? ' | total fee about Rs ' . self::rupees((float) $fee) : ' | fee not listed');
            }
            $total = DB::table('organisation_courses')->where('organisation_id', $o->id)->where('status', 1)->count();
            if ($total > count($progs)) $l .= "\n  ($total programmes in total on the Enrollzy page)";
            $lines[] = $l;
        }
        if ($terms['cities'] && $orgs->isEmpty()) $lines[] = 'NO INSTITUTION found in ' . implode(', ', $terms['cities']) . ($terms['courses'] ? ' for ' . implode(', ', $terms['courses']) : '') . ' on Enrollzy.';

        // the asked courses themselves (course pages)
        foreach ($courseSqls as [$s, $b]) {
            $c = DB::table('courses as c')->where('c.status', 1)->whereRaw($s, $b)->orderByRaw('LENGTH(c.name)')->first(['c.name', 'c.slug', 'c.duration']);
            if ($c) $lines[] = "COURSE: {$c->name}" . ($c->duration ? " | {$c->duration}" : '') . ' | Enrollzy page: ' . $link($c->name, Invites::site('/course/' . rawurlencode($c->slug)));
        }

        // exams: the record that has current dates first (some exams have duplicate rows)
        foreach ($terms['exams'] as $x) {
            $e = DB::table('exm_exams as e')->where('e.status', 1)
                ->where(fn ($q) => $q->where('e.short_name', $x)->orWhere('e.short_name', 'like', "$x%")->orWhere('e.name', 'like', "%$x%"))
                ->orderByRaw('EXISTS (SELECT 1 FROM exm_cycles cy JOIN exm_cycle_events ev ON ev.cycle_id = cy.id WHERE cy.exam_id = e.id AND cy.is_current = 1 AND cy.deleted_at IS NULL) DESC')
                ->orderByRaw('e.short_name = ? DESC', [$x])->orderByRaw('LENGTH(e.name)')->first(['e.id', 'e.name', 'e.short_name', 'e.slug']);
            if ($e) $lines[] = self::examLine($e, $link);
        }
        return [implode("\n", $lines), $links];
    }

    /** one exam with its current dates (stored in UTC, shown in India time) */
    private static function examLine(object $e, callable $link): string
    {
        $l = "EXAM: {$e->name}" . ($e->short_name ? " ({$e->short_name})" : '') . ' | Enrollzy page: ' . $link($e->short_name ?: $e->name, Invites::site('/exam/' . rawurlencode($e->slug)));
        $events = DB::table('exm_cycle_events as ev')->join('exm_cycles as cy', 'cy.id', '=', 'ev.cycle_id')
            ->leftJoin('exm_event_types as ty', 'ty.id', '=', 'ev.event_type_id')
            ->where('cy.exam_id', $e->id)->whereNull('cy.deleted_at')->where('cy.is_current', 1)
            ->orderBy('ev.sort_order')->orderBy('ev.start_at')->limit(12)
            ->get(['cy.year', 'ev.label', 'ty.name as type', 'ev.start_at', 'ev.end_at', 'ev.extended_end_at', 'ev.date_precision', 'ev.manual_status']);
        if ($events->isEmpty()) return $l . "\n  (no dates on Enrollzy yet)";
        foreach ($events as $ev) {
            $d = fn ($v) => $v ? Carbon::parse($v, 'UTC')->setTimezone('Asia/Kolkata')->format('d M Y') : null;
            $start = $d($ev->start_at); $end = $d($ev->extended_end_at ?: $ev->end_at);
            $l .= "\n  - " . ($ev->label ?: $ev->type) . ' (' . $ev->year . '): ' . ($start ? $start . ($end && $end !== $start ? " to $end" : '') : 'not announced yet')
                . ($ev->date_precision && $ev->date_precision !== 'exact' ? " ({$ev->date_precision})" : '') . ($ev->manual_status ? " [{$ev->manual_status}]" : '');
        }
        return $l;
    }

    /** the fallback when the AI step fails: facts found from the question's own words */
    public static function contextFromWords(string $question): array
    {
        $words = self::words($question);
        $lines = []; $links = [];
        $link = function (string $title, ?string $url) use (&$links) { if ($url) $links[$url] = $title; return $url; };

        // institutions: name / short name matches, then city matches
        $orgs = collect();
        if ($words) {
            $orgs = DB::table('organisations')->where('status', 1)->whereIn('organisation_type_id', array_keys(self::TYPES))
                ->where(function ($q) use ($words) {
                    foreach ($words as $w) $q->orWhere('name', 'like', "%$w%")->orWhere('short_name', $w);
                })
                ->limit(40)->get(['id', 'name', 'short_name', 'slug', 'organisation_type_id', 'head_office_location', 'established_year', 'ownership_type', 'university_type']);
            // best match first: most question words in the name
            $orgs = $orgs->sortByDesc(fn ($o) => collect($words)->filter(fn ($w) => str_contains(mb_strtolower($o->name . ' ' . $o->short_name), $w))->count() * 10 - mb_strlen($o->name) / 100)->values();
            $topScore = $orgs->isEmpty() ? 0 : collect($words)->filter(fn ($w) => str_contains(mb_strtolower($orgs[0]->name . ' ' . $orgs[0]->short_name), $w))->count();
            $orgs = $orgs->filter(fn ($o) => collect($words)->filter(fn ($w) => str_contains(mb_strtolower($o->name . ' ' . $o->short_name), $w))->count() >= max(1, $topScore - 0))->take(4);
            if ($orgs->isEmpty()) {
                $cityIds = DB::table('campuses')->whereNull('deleted_at')->where('status', 1)
                    ->where(function ($q) use ($words) { foreach ($words as $w) $q->orWhere('city', $w)->orWhere('state', $w); })
                    ->distinct()->limit(200)->pluck('organisation_id');
                if ($cityIds->isNotEmpty()) {
                    $orgs = DB::table('organisations')->where('status', 1)->whereIn('id', $cityIds)->whereIn('organisation_type_id', array_keys(self::TYPES))
                        ->orderByDesc('is_top')->orderBy('sort_order')->limit(6)
                        ->get(['id', 'name', 'short_name', 'slug', 'organisation_type_id', 'head_office_location', 'established_year', 'ownership_type', 'university_type']);
                }
            }
        }

        // courses (programme names) mentioned in the question
        $courses = $words ? DB::table('courses')->where('status', 1)
            ->where(function ($q) use ($words) { foreach ($words as $w) foreach (self::forms($w) as $f) $q->orWhere('name', 'like', "%$f%"); })
            ->limit(30)->get(['id', 'name', 'slug', 'duration']) : collect();
        $courses = $courses->sortByDesc(fn ($c) => collect($words)->filter(fn ($w) => collect(self::forms($w))->contains(fn ($f) => str_contains(mb_strtolower($c->name), mb_strtolower($f))))->count() * 10 - mb_strlen($c->name) / 100)->values()->take(4);

        // the course words of the question ("btech", "mba"): those programmes of each institution come first
        $courseForms = [];
        foreach ($words as $w) if ($courses->contains(fn ($c) => collect(self::forms($w))->contains(fn ($f) => str_contains(mb_strtolower($c->name), mb_strtolower($f))))) array_push($courseForms, ...self::forms($w));
        $courseForms = array_values(array_unique($courseForms));
        foreach ($orgs as $o) {
            $page = Invites::pageUrl($o);
            $type = self::TYPES[(int) $o->organisation_type_id] ?? 'Institution';
            $l = "INSTITUTION: {$o->name}" . ($o->short_name ? " ({$o->short_name})" : '') . " | $type";
            if ($o->head_office_location) $l .= " | {$o->head_office_location}";
            if ($o->established_year) $l .= " | established {$o->established_year}";
            if ($o->university_type || $o->ownership_type) $l .= ' | ' . trim(($o->university_type ?: '') . ' ' . ($o->ownership_type ?: ''));
            if ($page) $l .= " | Enrollzy page: " . $link($o->name, $page);
            $cities = DB::table('campuses')->where('organisation_id', $o->id)->whereNull('deleted_at')->where('status', 1)->distinct()->limit(6)->pluck('city')->filter()->implode(', ');
            if ($cities) $l .= " | campuses in: $cities";
            $progs = DB::table('organisation_courses as oc')->join('courses as c', 'c.id', '=', 'oc.course_id')
                ->where('oc.organisation_id', $o->id)->where('oc.status', 1)
                ->when($courseForms, fn ($q) => $q->orderByRaw('CASE WHEN ' . implode(' OR ', array_fill(0, count($courseForms), 'c.name LIKE ?')) . ' THEN 0 ELSE 1 END', array_map(fn ($f) => "%$f%", $courseForms)))
                ->limit(10)->get(['c.name', 'oc.total_fees', 'oc.fees', 'oc.fee_min', 'oc.duration']);
            foreach ($progs as $p) {
                $fee = $p->total_fees ?: ($p->fees ?: $p->fee_min);
                $l .= "\n  - programme: {$p->name}" . ($p->duration ? " | {$p->duration}" : '') . ($fee ? ' | total fee about Rs ' . self::rupees((float) $fee) : ' | fee not listed');
            }
            $lines[] = $l;
        }
        foreach ($courses as $c) {
            $lines[] = "COURSE: {$c->name}" . ($c->duration ? " | {$c->duration}" : '') . ' | Enrollzy page: ' . $link($c->name, Invites::site('/course/' . rawurlencode($c->slug)));
        }

        // exams and their current dates (stored in UTC, shown in India time)
        if ($words) {
            $exams = DB::table('exm_exams')->where('status', 1)
                ->where(function ($q) use ($words) { foreach ($words as $w) $q->orWhere('short_name', $w)->orWhere('short_name', 'like', "$w%")->orWhere('name', 'like', "%$w%"); })
                ->orderByRaw('short_name IS NULL')->limit(6)->get(['id', 'name', 'short_name', 'slug']);
            $seen = [];
            foreach ($exams as $e) {
                $key = mb_strtolower($e->short_name ?: $e->name);
                if (isset($seen[$key]) || count($seen) >= 3) continue;
                $seen[$key] = true;
                $l = "EXAM: {$e->name}" . ($e->short_name ? " ({$e->short_name})" : '') . ' | Enrollzy page: ' . $link($e->short_name ?: $e->name, Invites::site('/exam/' . rawurlencode($e->slug)));
                $events = DB::table('exm_cycle_events as ev')->join('exm_cycles as cy', 'cy.id', '=', 'ev.cycle_id')
                    ->leftJoin('exm_event_types as ty', 'ty.id', '=', 'ev.event_type_id')
                    ->where('cy.exam_id', $e->id)->whereNull('cy.deleted_at')->where('cy.is_current', 1)
                    ->orderBy('ev.sort_order')->orderBy('ev.start_at')->limit(10)
                    ->get(['cy.year', 'ev.label', 'ty.name as type', 'ev.start_at', 'ev.end_at', 'ev.extended_end_at', 'ev.date_precision', 'ev.manual_status']);
                foreach ($events as $ev) {
                    $d = fn ($v) => $v ? Carbon::parse($v, 'UTC')->setTimezone('Asia/Kolkata')->format('d M Y') : null;
                    $start = $d($ev->start_at); $end = $d($ev->extended_end_at ?: $ev->end_at);
                    $l .= "\n  - " . ($ev->label ?: $ev->type) . ' (' . $ev->year . '): ' . ($start ? $start . ($end && $end !== $start ? " to $end" : '') : 'not announced yet')
                        . ($ev->date_precision && $ev->date_precision !== 'exact' ? " ({$ev->date_precision})" : '') . ($ev->manual_status ? " [{$ev->manual_status}]" : '');
                }
                $lines[] = $l;
            }
        }
        return [implode("\n", $lines), $links];
    }

    /**
     * Answer one question. $history: earlier turns [['role' => 'user'|'bot', 'text' => '...'], ...] (last few only).
     * Returns ['answer' => text, 'links' => [['title', 'url']], 'handoff' => bool, 'engine' => ...].
     */
    public static function answer(string $question, array $history = [], ?string $page = null): array
    {
        $started = microtime(true);
        $question = trim(mb_substr($question, 0, 600));
        // earlier user turns help with follow-ups ("and its fees?")
        $prevUser = collect($history)->where('role', 'user')->pluck('text')->take(-2)->implode(' ');
        $terms = self::understand($question, $history);       // AI step 1: what they mean, as search terms
        [$ctx, $links] = $terms ? self::context($question, $terms) : self::contextFromWords($question . ' ' . $prevUser);
        $talk = collect($history)->take(-6)->map(fn ($h) => ($h['role'] === 'user' ? 'Student' : 'Assistant') . ': ' . mb_substr((string) $h['text'], 0, 500))->implode("\n");
        $about = 'Enrollzy (enrollzy.com) helps students and parents in India explore universities, colleges, coaching institutes, schools, courses and entrance exams, compare fees, and get free admission counselling. Enrollzy also handles admissions to online UG / PG degrees and certificates from partner universities (enrollzy.com/online-degrees). A counsellor can call the student back: the student shares a name and mobile number in this chat ("Talk to a counsellor"). Contact: info@enrollzy.com.';
        $prompt = <<<TXT
You are Enrollzy's website assistant. Answer the student's question using ONLY the ENROLLZY DATA and ABOUT ENROLLZY below.
Strict rules:
- Never invent or guess an institution, course, fee, date, cut-off, ranking, placement figure or eligibility. If the data below does not contain the answer, say clearly that you don't have that information on Enrollzy yet, and offer to connect them with a counsellor (set handoff true).
- Fees: say "about Rs X total" exactly as in the data, and advise confirming with the institution, since fees can change.
- Exam dates: give them as in the data; if marked tentative or not announced, say so.
- Keep it short: 2 to 6 sentences or a short list.
- Language (owner, 5 Dec 2026: English and Hinglish only): if the student writes in Hinglish (Hindi words in English letters, e.g. "fees kitni hai") or in Hindi script, reply in simple Hinglish written in English letters only (never Hindi script). If the question has no Hindi words (only English words, names, short forms or typos like "nift delhi fess"), reply in simple English. Keep names, course names and numbers exactly as in the data.
- Understand Indian ways of asking: short forms (CU = Chandigarh University, fee = fees, btech = B.Tech, clg = college), spelling mistakes and mixed Hindi-English; answer what they mean.
- links: up to 3 Enrollzy pages from the data that help most (copy the exact URL). No other websites.
- Set handoff true when the student wants admission help, a call back, personal guidance (which college is best for me, my marks / rank), or when you could not answer.
- Do not ask for their phone number in the text: the chat window shows a "Talk to a counsellor" form.

ABOUT ENROLLZY:
{$about}

ENROLLZY DATA FOR THIS QUESTION:
<<<
{$ctx}
>>>

EARLIER IN THIS CHAT:
{$talk}

STUDENT: {$question}

Reply with ONLY this JSON: {"answer":"","links":[{"title":"","url":""}],"handoff":false}
TXT;
        try {
            [$d, $engine] = Ai::ask($prompt, ['answer', 'links', 'handoff']);
            $answer = trim((string) ($d['answer'] ?? ''));
            $outLinks = [];
            foreach ((array) ($d['links'] ?? []) as $l) {
                $u = trim((string) ($l['url'] ?? ''));
                if (isset($links[$u]) && count($outLinks) < 3) $outLinks[] = ['title' => mb_substr(trim((string) ($l['title'] ?? '')) ?: $links[$u], 0, 80), 'url' => $u];
            }
            $handoff = (bool) ($d['handoff'] ?? false) || $answer === '';
            if ($answer === '') $answer = "Sorry, I couldn't find that on Enrollzy. A counsellor can help you: tap \"Talk to a counsellor\".";
        } catch (\Throwable $e) {
            $engine = 'none';
            $answer = "Sorry, I can't answer right now. Please tap \"Talk to a counsellor\" and our team will call you back.";
            $outLinks = []; $handoff = true;
        }
        // the log keeps no phone numbers or email addresses a student may have typed
        $mask = fn (string $s) => preg_replace(['/[\w.%+-]+@[\w.-]+\.[a-z]{2,}/i', '/(?:\+?91[\s-]?)?[6-9]\d{4}[\s-]?\d{5}/'], ['[email]', '[number]'], $s);
        rescue(fn () => DB::table('chatbot_logs')->insert([
            'question' => mb_substr($mask($question), 0, 990), 'answer' => mb_substr($answer, 0, 5000), 'engine' => $engine, 'handoff' => $handoff ? 1 : 0,
            'page' => $page ? mb_substr($page, 0, 390) : null, 'ms' => (int) ((microtime(true) - $started) * 1000), 'created_at' => now(), 'updated_at' => now(),
        ]), null, false);
        return ['answer' => mb_substr($answer, 0, 2000), 'links' => $outLinks, 'handoff' => $handoff, 'engine' => $engine];
    }
}
