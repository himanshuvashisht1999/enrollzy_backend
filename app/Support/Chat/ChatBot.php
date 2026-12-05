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

    /** Enrollzy facts for the question: [context text, allowed links] */
    public static function context(string $question): array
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
        [$ctx, $links] = self::context($question . ' ' . $prevUser);
        $talk = collect($history)->take(-6)->map(fn ($h) => ($h['role'] === 'user' ? 'Student' : 'Assistant') . ': ' . mb_substr((string) $h['text'], 0, 500))->implode("\n");
        $about = 'Enrollzy (enrollzy.com) helps students and parents in India explore universities, colleges, coaching institutes, schools, courses and entrance exams, compare fees, and get free admission counselling. Enrollzy also handles admissions to online UG / PG degrees and certificates from partner universities (enrollzy.com/online-degrees). A counsellor can call the student back: the student shares a name and mobile number in this chat ("Talk to a counsellor"). Contact: info@enrollzy.com.';
        $prompt = <<<TXT
You are Enrollzy's website assistant. Answer the student's question using ONLY the ENROLLZY DATA and ABOUT ENROLLZY below.
Strict rules:
- Never invent or guess an institution, course, fee, date, cut-off, ranking, placement figure or eligibility. If the data below does not contain the answer, say clearly that you don't have that information on Enrollzy yet, and offer to connect them with a counsellor (set handoff true).
- Fees: say "about Rs X total" exactly as in the data, and advise confirming with the institution, since fees can change.
- Exam dates: give them as in the data; if marked tentative or not announced, say so.
- Keep it short: 2 to 6 sentences or a short list, simple English. If the student writes in Hindi or Hinglish, reply in the same style.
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
