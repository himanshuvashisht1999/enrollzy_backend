<?php

namespace App\Support\Online;

use Illuminate\Http\Request;

/**
 * 3 Dec 2026 (owner): the structured content of an online programme page (organisation_courses.online_details, JSON).
 * The CRM edits it as simple text boxes, one item per line; lines with parts use " | " (and "; " between subjects):
 *   syllabus      "Semester 1 | 18 | Managerial Economics; Business Statistics"
 *   specialisations "Finance | Corporate Finance; Investment Analysis"
 *   faculty       "Prof. A. Sharma | Professor, Finance"
 *   faqs          "Question? | Answer"
 *   related       "MBA in Business & Law | 12 months | ₹2,00,000 | upGrad | https://..."
 * The website reads the same JSON (OnlineController::course).
 */
class OnlineDetails
{
    /** plain one-per-line lists */
    public const LISTS = [
        'highlights' => 'Highlights (one per line)',
        'approvals' => 'Approvals and rankings (as stated officially, one per line)',
        'skills' => 'Skills students build (one per line)',
        'tools' => 'Tools and software used (one per line)',
        'career_roles' => 'Career roles (one per line)',
        'recruiters' => 'Recruiters (only if the university names them, one per line)',
        'services' => 'Learner and career services (one per line)',
        'admission_steps' => 'Admission steps (one per line, in order)',
        'sources' => 'Official source links (one URL per line)',
    ];

    /** single values */
    public const TEXTS = [
        'credits' => 'Total credits',
        'live_hours' => 'Live classes (e.g. weekend live sessions, 2 hours a week)',
        'learning_mode' => 'Learning mode (e.g. live + recorded)',
        'exam_mode' => 'Exams (e.g. online proctored)',
        'next_batch' => 'Next batch / admission deadline',
        'certificate' => 'Degree / certificate awarded',
        'refund_policy' => 'Refund and deferral policy (short)',
        'delivery_note' => 'Delivery note (who runs and teaches it)',
        'checked' => 'Checked on (date)',
    ];

    /** lines with parts: key => [label, field names] */
    public const ROWS = [
        'terms' => ['Syllabus by semester / term: "Semester 1 | credits | Subject; Subject"', ['name', 'credits', 'subjects']],
        'specialisations' => ['Specialisations: "Name | Subject; Subject"', ['name', 'subjects']],
        'faculty' => ['Faculty: "Name | Title"', ['name', 'title']],
        'faqs' => ['Programme FAQs: "Question | Answer"', ['q', 'a']],
        'related' => ['Related programmes: "Name | Duration | Fee | Delivered with | URL"', ['name', 'duration', 'fee', 'delivered_with', 'url']],
    ];

    public static function decode($json): array
    {
        $d = is_array($json) ? $json : (json_decode((string) $json, true) ?: []);
        return is_array($d) ? $d : [];
    }

    /** the CRM text-box value for one key */
    public static function toText(array $d, string $key): string
    {
        if (isset(self::LISTS[$key])) return implode("\n", array_map('strval', (array) ($d[$key] ?? [])));
        if (isset(self::TEXTS[$key])) return (string) ($d[$key] ?? '');
        if (isset(self::ROWS[$key])) {
            $fields = self::ROWS[$key][1];
            return implode("\n", array_map(function ($row) use ($fields) {
                return implode(' | ', array_map(fn ($f) => $f === 'subjects' ? implode('; ', (array) ($row[$f] ?? [])) : (string) ($row[$f] ?? ''), $fields));
            }, (array) ($d[$key] ?? [])));
        }
        return '';
    }

    /** the JSON to store, from the CRM form (fields named online_details[key]) */
    public static function fromRequest(Request $request): ?string
    {
        $in = (array) $request->input('online_details', []);
        $lines = fn ($s) => array_values(array_filter(array_map(fn ($l) => trim(strip_tags($l)), preg_split('/\r\n|\r|\n/', (string) $s)), fn ($l) => $l !== ''));
        $out = [];
        foreach (array_keys(self::LISTS) as $k) if ($v = $lines($in[$k] ?? '')) $out[$k] = array_slice($v, 0, 40);
        foreach (array_keys(self::TEXTS) as $k) {
            $v = trim(strip_tags((string) ($in[$k] ?? '')));
            if ($v !== '') $out[$k] = $k === 'credits' && is_numeric($v) ? (float) $v + 0 : mb_substr($v, 0, 2000);
        }
        foreach (self::ROWS as $k => [, $fields]) {
            $rows = [];
            foreach ($lines($in[$k] ?? '') as $line) {
                $parts = array_map('trim', explode('|', $line));
                $row = [];
                foreach ($fields as $i => $f) {
                    $v = $parts[$i] ?? '';
                    if ($f === 'subjects') $v = array_values(array_filter(array_map('trim', preg_split('/;\s*/', $v))));
                    if ($f === 'credits') $v = is_numeric($v) ? (float) $v + 0 : null;
                    $row[$f] = $v;
                }
                if (($row[$fields[0]] ?? '') !== '') $rows[] = $row;
            }
            if ($rows) $out[$k] = array_slice($rows, 0, 40);
        }
        return $out ? json_encode($out, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES) : null;
    }
}
