<?php

namespace App\Support\Listings;

/**
 * What the owner of a claimed listing sees and can ask to change (Claim your institution, App\Support\Listings\Claims):
 *  - the organisation's own details (university, college, coaching institute or school, by organisation type),
 *  - one campus / branch's details,
 *  - programme rows (organisation_courses): fee, fee after scholarship, duration, eligibility, official page, discontinued.
 * Nothing changes on the site until staff approve the request in the CRM (Organisations > Owner change requests).
 *
 * The website has the same lists (enrollzy_frontend App\Support\Listings\OwnerFields): keep the two in step.
 * Here they are also used to apply approved changes (App\Support\Listings\Approvals).
 */
class OwnerFields
{
    /** the organisation types that can be claimed */
    public const TYPES = [1 => 'University', 2 => 'College', 3 => 'Coaching institute', 4 => 'School'];

    /** organisations column => [label, kind, types (null = all), max length]. Kinds: text, long, int, money, year, url, email, phone, bool, time, select:a|b */
    public const ORG = [
        'name' => ['Official name', 'text', null, 255],
        'short_name' => ['Short name / abbreviation', 'text', null, 100],
        'established_year' => ['Year established', 'year', null, 4],
        'ownership_type' => ['Ownership (government, private, deemed...)', 'text', null, 100],
        'about_university' => ['About the university', 'long', [1], 20000],
        'about_organisation' => ['About', 'long', [2, 3, 4], 20000],
        'vision_mission' => ['Vision and mission', 'long', [1, 2, 4], 5000],
        'chancellor_name' => ['Chancellor', 'text', [1], 150],
        'vice_chancellor_name' => ['Vice-chancellor', 'text', [1], 150],
        'founder_name' => ['Founder', 'text', [3], 150],
        'director_name' => ['Director', 'text', [3], 150],
        'head_office_location' => ['Head office address', 'text', null, 255],
        'official_website' => ['Official website', 'url', null, 255],
        'admission_portal_url' => ['Admission / apply page', 'url', [1, 2, 4], 255],
        'helpdesk_contact_number' => ['Admission helpline number', 'phone', null, 50],
        'helpdesk_email' => ['Admission email', 'email', null, 255],
        'whatsapp_number' => ['WhatsApp number', 'phone', null, 30],
        'facebook_url' => ['Facebook page', 'url', null, 255],
        'instagram_url' => ['Instagram', 'url', null, 255],
        'youtube_url' => ['YouTube channel', 'url', null, 255],
        'telegram_url' => ['Telegram', 'url', [3], 255],
        'play_store_url' => ['App on Google Play', 'url', [3], 255],
        'app_store_url' => ['App on the App Store', 'url', [3], 255],
        'scholarship_test_name' => ['Scholarship test name', 'text', [3], 255],
        'scholarship_test_dates' => ['Scholarship test dates', 'text', [3], 255],
        'scholarship_test_url' => ['Scholarship test page', 'url', [3], 255],
    ];

    /** campuses column => [label, kind, types, max] */
    public const CAMPUS = [
        'campus_name' => ['Campus / branch name', 'text', null, 255],
        'full_address' => ['Full address', 'long', null, 1000],
        'locality' => ['Locality / area', 'text', null, 255],
        'city' => ['City', 'text', null, 255],
        'state' => ['State', 'text', null, 255],
        'pincode' => ['PIN code', 'text', null, 10],
        'nearest_landmark' => ['Nearest landmark', 'text', null, 255],
        'google_map_url' => ['Google Maps link', 'url', null, 255],
        'campus_contact_numbers' => ['Phone numbers', 'phone', null, 255],
        'campus_email' => ['Email', 'email', null, 255],
        'campus_website' => ['Campus website', 'url', null, 255],
        'whatsapp_number' => ['WhatsApp number', 'phone', null, 30],
        'established_year' => ['Year established', 'year', null, 4],
        'campus_area_acres' => ['Campus area (acres)', 'money', [1, 2, 4], 10],
        'about_institute' => ['About this campus', 'long', null, 20000],
        'headmaster_principal' => ['Principal / headmaster', 'text', [2, 4], 255],
        'branch_head_name' => ['Branch head', 'text', [3], 255],
        'opening_time' => ['Opens at', 'time', [3, 4], 5],
        'closing_time' => ['Closes at', 'time', [3, 4], 5],
        'total_enrolled_students' => ['Students enrolled', 'int', [4], 7],
        'total_appointed_teachers' => ['Teachers', 'int', [4], 6],
        'admission_procedure' => ['Admission procedure', 'long', [4], 5000],
        'hostel_available' => ['Hostel', 'bool', [1, 2, 3, 4], 1],
        'hostel_type' => ['Hostel for', 'select:Boys|Girls|Both|None', [1, 2, 3, 4], 5],
        'hostel_capacity' => ['Hostel capacity (beds)', 'int', [1, 2, 3, 4], 6],
        'library_available' => ['Library', 'bool', null, 1],
        'transport_available' => ['Transport / buses', 'bool', null, 1],
        'medical_facility_available' => ['Medical room / facility', 'bool', null, 1],
        'parking_available' => ['Parking', 'bool', null, 1],
        'cctv_coverage' => ['CCTV', 'bool', null, 1],
        'facebook_url' => ['Facebook page', 'url', null, 255],
        'instagram_url' => ['Instagram', 'url', null, 255],
        'linkedin_url' => ['LinkedIn', 'url', null, 255],
        'youtube_url' => ['YouTube channel', 'url', null, 255],
    ];

    /** organisation_courses column => [label, kind, types, max]; "discontinued" = the row is switched off (status 0) */
    public const PROGRAMME = [
        'total_fees' => ['Total fee (₹, full programme)', 'money', null, 10],
        'fee_after_scholarship' => ['Fee after scholarship (₹)', 'money', null, 10],
        'duration' => ['Duration', 'text', null, 100],
        'eligibility' => ['Eligibility', 'long', null, 3000],
        'program_url' => ['Official programme page', 'url', null, 255],
        'discontinued' => ['No longer offered', 'bool', null, 1],
    ];

    /** the fields of a list for an organisation type */
    public static function for(array $list, int $type): array
    {
        return array_filter($list, fn ($f) => $f[2] === null || in_array($type, $f[2], true));
    }

    public static function org(int $type): array
    {
        return self::for(self::ORG, $type);
    }

    public static function campus(int $type): array
    {
        return self::for(self::CAMPUS, $type);
    }

    /** a value in its plain form for comparing and saving (null = empty) */
    public static function norm($v, string $kind)
    {
        if ($v === null) return null;
        if (is_string($v)) $v = trim($v);
        if ($v === '') return null;
        return match (true) {
            $kind === 'int', $kind === 'year' => is_numeric($v) ? (int) $v : null,
            $kind === 'money' => is_numeric($v) ? round((float) $v, 2) + 0 : null,
            $kind === 'bool' => in_array($v, [1, '1', true, 'yes', 'on'], true) ? 1 : (in_array($v, [0, '0', false, 'no'], true) ? 0 : null),
            $kind === 'time' => preg_match('/^(\d{1,2}):(\d{2})/', (string) $v, $m) ? sprintf('%02d:%s', $m[1], $m[2]) : null,
            $kind === 'url' => preg_match('~^https?://~i', (string) $v) ? (string) $v : 'https://' . $v,
            $kind === 'email' => mb_strtolower((string) $v),
            default => (string) $v,
        };
    }

    /** the row's current values, normalised */
    public static function current(?object $row, array $fields): array
    {
        $out = [];
        foreach ($fields as $k => [, $kind]) {
            $v = $k === 'discontinued' ? ($row && isset($row->status) ? ((int) $row->status === 1 ? 0 : 1) : null) : ($row->{$k} ?? null);
            $out[$k] = self::norm($kind === 'long' ? self::text($v) : $v, $kind);
        }
        return $out;
    }

    /** long texts are kept as HTML (the CRM editor): the owner sees and edits them as plain text with blank lines between paragraphs */
    public static function text($html): ?string
    {
        if ($html === null) return null;
        $t = preg_replace(['~<\s*br\s*/?>~i', '~</\s*(p|div|h[1-6]|tr|ul|ol)\s*>~i', '~</\s*li\s*>~i', '~<\s*li[^>]*>~i'], ["\n", "\n\n", "\n", '- '], (string) $html);
        $t = html_entity_decode(strip_tags($t), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $t = preg_replace(["/[ \t\x{00A0}]+/u", "/ *\n */", "/\n{3,}/"], [' ', "\n", "\n\n"], $t);
        return trim($t);
    }

    /** validation rules for the fields under an input prefix ("f" -> f.name, f.city...) */
    public static function rules(array $fields, string $prefix): array
    {
        $r = [];
        foreach ($fields as $k => [, $kind, , $max]) {
            $r["$prefix.$k"] = match (true) {
                $kind === 'int' => 'nullable|integer|min:0|max:9999999',
                $kind === 'year' => 'nullable|integer|min:1800|max:' . (date('Y') + 1),
                $kind === 'money' => 'nullable|numeric|min:0|max:99999999',
                $kind === 'url' => 'nullable|string|max:' . $max . '|regex:~^(https?://)?[^\s/$.?#]+\.[^\s]+$~i',
                $kind === 'email' => 'nullable|email|max:' . $max,
                $kind === 'bool' => 'nullable|in:0,1',
                $kind === 'time' => ['nullable', 'regex:/^\d{1,2}:\d{2}(:\d{2})?$/'],
                str_starts_with($kind, 'select:') => 'nullable|in:' . str_replace('|', ',', substr($kind, 7)),
                default => 'nullable|string|max:' . $max,
            };
        }
        return $r;
    }

    /** field => [old, new] where the request differs from the live values */
    public static function diff(array $current, array $input, array $fields): array
    {
        $out = [];
        foreach ($fields as $k => [, $kind]) {
            if (!array_key_exists($k, $input)) continue;
            $new = self::norm($input[$k], $kind);
            $old = $current[$k] ?? null;
            if ($kind === 'long' || $kind === 'text') {
                $same = preg_replace('/\s+/u', ' ', (string) $old) === preg_replace('/\s+/u', ' ', (string) $new);
            } else {
                $same = $old == $new && ($old === null) === ($new === null);
            }
            if (!$same) $out[$k] = [$old, $new];
        }
        return $out;
    }

    /** a value as text */
    public static function show($v, string $kind): string
    {
        if ($v === null || $v === '') return '—';
        if ($kind === 'bool') return $v ? 'Yes' : 'No';
        if ($kind === 'money') return '₹' . preg_replace('/(\d)(?=(\d\d)+\d$)/', '$1,', (string) (int) round($v));
        return (string) $v;
    }
}
