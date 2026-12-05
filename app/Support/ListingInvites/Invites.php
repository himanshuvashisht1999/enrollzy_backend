<?php

namespace App\Support\ListingInvites;

use App\Support\Listings\OwnerFields;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Facades\URL;

/**
 * Listing emails (5 Dec 2026, owner's request): "we have listed your organisation / campus on Enrollzy, please check all the
 * details; they can be edited only after the listing is claimed" with a link to the public page and to Claim your listing.
 *
 *  - Sent one at a time from the CRM (envelope button on Organisations and on each organisation's Campuses page), after a preview.
 *  - The text depends on the organisation type (University / College / Institute / School) and level (organisation / campus);
 *    staff can change each text on Listing Emails > Email texts (listing_invite_templates), else the built-in text below is used.
 *  - Never sent to: a listing that is already claimed or has a claim waiting, a hidden page, an address that unsubscribed,
 *    or an address / listing that got one in the last 15 days. Every email carries an unsubscribe link.
 *  - Every send is logged in listing_invites (who, when, to which address, the exact text, sent / failed, AI used).
 * Goes out through the CRM's normal mailer (Brevo SMTP). Bulk sending can call send() for each listing later.
 */
class Invites
{
    public const LEVELS = ['organisation' => 'Organisation', 'campus' => 'Campus / branch'];
    public const GAP_DAYS = 15;

    /** what to call it in the email, per organisation type: [singular, plural] */
    private const WORDS = [1 => ['university', 'universities'], 2 => ['college', 'colleges'], 3 => ['institute', 'coaching institutes'], 4 => ['school', 'schools']];

    /** the details worth checking, per organisation type and level */
    private const CHECKS = [
        1 => ['organisation' => ['Programmes, fees and duration', 'Admission process and entrance exams', 'Campuses and their addresses', 'Approvals, accreditation and rankings (UGC, NAAC, NIRF...)', 'Scholarships', 'Official website and contact details'],
              'campus' => ['Programmes offered at this campus and their fees', 'Campus address and map location', 'Facilities and hostel', 'Admission contact for this campus']],
        2 => ['organisation' => ['Courses, fees and duration', 'Affiliating university and approvals (AICTE, NAAC...)', 'Admission process and eligibility', 'Placements and facilities', 'Official website and contact details'],
              'campus' => ['Courses offered at this campus and their fees', 'Campus address and map location', 'Facilities', 'Admission contact for this campus']],
        3 => ['organisation' => ['Courses and batches offered', 'Fees and course duration', 'Branches and their addresses', 'Results and toppers', 'Faculty', 'Contact details'],
              'campus' => ['Batches and timings at this branch', 'Fees at this branch', 'Branch address and map location', 'Branch contact number']],
        4 => ['organisation' => ['Board and classes offered', 'Fee structure', 'Admission process and age criteria', 'Facilities and transport', 'Official website and contact details'],
              'campus' => ['Classes and board at this campus', 'Fee structure at this campus', 'Campus address and map location', 'Admission contact for this campus']],
    ];

    // ------------------------------------------------------------------ the listing

    /**
     * Everything about one listing that the email needs, or null if it does not exist:
     * org, campus, label, type, level, page (public URL), claim (claim URL), emails (address => where it is on file), blockers.
     */
    public static function target(int $orgId, ?string $campusId = null): ?array
    {
        $org = DB::table('organisations')->where('id', $orgId)
            ->first(['id', 'name', 'slug', 'short_name', 'organisation_type_id', 'status', 'official_website', 'admission_portal_url', 'helpdesk_email',
                'head_office_location', 'established_year']);
        if (!$org) return null;
        $campus = null;
        if ($campusId) {
            $campus = DB::table('campuses')->where('id', $campusId)->where('organisation_id', $org->id)->whereNull('deleted_at')
                ->first(['id', 'campus_name', 'slug', 'city', 'state', 'status', 'campus_email', 'campus_website']);
            if (!$campus) return null;
        }
        $type = (int) $org->organisation_type_id;
        $t = [
            'org' => $org, 'campus' => $campus, 'type' => $type, 'level' => $campus ? 'campus' : 'organisation',
            'type_title' => OwnerFields::TYPES[$type] ?? (string) DB::table('organisation_types')->where('id', $type)->value('title'),
            'label' => self::label($org, $campus),
            'page' => self::pageUrl($org, $campus),
            'claim' => self::site('/claim-your-listing/claim?' . http_build_query(array_filter(['o' => $org->id, 'c' => $campus?->id]))),
            'city' => $campus ? trim(($campus->city ?? '') . ($campus->state ? ', ' . $campus->state : ''), ', ') : (string) $org->head_office_location,
            'website' => trim((string) ($campus?->campus_website ?: $org->official_website)),
        ];
        $t['emails'] = self::emailsOnFile($t);
        $t['claim_state'] = self::claimState($org->id, $campus?->id);
        $t['last'] = DB::table('listing_invites')->where('organisation_id', $org->id)->where('campus_id', $campus?->id)->orderByDesc('id')->first();
        return $t;
    }

    /** "Chandigarh University" or "Chandigarh University, Mohali campus" (same as the website's Claims::label) */
    public static function label(object $org, ?object $campus = null): string
    {
        if (!$campus) return trim($org->name);
        $c = trim((string) $campus->campus_name) ?: trim((string) $campus->city);
        return trim($org->name) . ($c && mb_stripos($c, trim($org->name)) === false ? ', ' . $c : ($c ? ' (' . $c . ')' : ''));
    }

    /** the public page on enrollzy.com (same addresses as the website's Claims::pageUrl) */
    public static function pageUrl(object $org, ?object $campus = null): ?string
    {
        if (!$org->slug) return null;
        $s = rawurlencode($org->slug);
        $path = match ((int) $org->organisation_type_id) {
            1 => '/university-detail/' . $s . ($campus && $campus->slug ? '/campuses/' . rawurlencode($campus->slug) : ''),
            2 => '/college-detail/' . $s,
            3 => '/coaching-detail/' . $s . ($campus && $campus->slug ? '?branch=' . rawurlencode($campus->slug) : ''),
            4 => '/school-detail/' . $s . ($campus && $campus->slug ? '?campus=' . rawurlencode($campus->slug) : ''),
            default => null,
        };
        return $path ? self::site($path) : null;
    }

    public static function site(string $path): string
    {
        return rtrim((string) config('cns.frontend_url', 'https://enrollzy.com'), '/') . $path;
    }

    /** addresses already in the CRM for this listing: address => "Admission email" / "Campus email (Mohali)" */
    public static function emailsOnFile(array $t): array
    {
        $out = [];
        $add = function ($e, string $where) use (&$out) {
            $e = mb_strtolower(trim((string) $e));
            if (filter_var($e, FILTER_VALIDATE_EMAIL) && !isset($out[$e])) $out[$e] = $where;
        };
        if ($t['campus']) {
            $add($t['campus']->campus_email, 'Campus email');
            $add($t['org']->helpdesk_email, 'Admission email (organisation)');
        } else {
            $add($t['org']->helpdesk_email, 'Admission email');
            DB::table('campuses')->where('organisation_id', $t['org']->id)->whereNull('deleted_at')->whereNotNull('campus_email')->where('campus_email', '<>', '')
                ->orderBy('campus_name')->limit(8)->get(['campus_name', 'city', 'campus_email'])
                ->each(fn ($c) => $add($c->campus_email, 'Campus email (' . (trim((string) $c->campus_name) ?: $c->city) . ')'));
        }
        return $out;
    }

    /** null (free to claim), 'approved' or 'pending' */
    public static function claimState(int $orgId, ?string $campusId = null): ?string
    {
        $rows = DB::table('listing_claims')->where('organisation_id', $orgId)->whereIn('status', ['approved', 'pending'])
            ->where(fn ($q) => $q->whereNull('campus_id')->when($campusId, fn ($q) => $q->orWhere('campus_id', $campusId)))->pluck('status');
        return $rows->contains('approved') ? 'approved' : ($rows->contains('pending') ? 'pending' : null);
    }

    // ------------------------------------------------------------------ rules

    /** why this listing can't get the email at all (empty = fine) */
    public static function listingBlockers(array $t): array
    {
        $why = [];
        if (!isset(OwnerFields::TYPES[$t['type']])) $why[] = 'Only universities, colleges, coaching institutes and schools can be claimed, so this listing gets no email.';
        if ((int) $t['org']->status !== 1 || ($t['campus'] && (int) $t['campus']->status !== 1)) $why[] = 'This page is hidden on the website (not published), so there is nothing for them to check yet.';
        if (!$t['page']) $why[] = 'This listing has no web address (slug) yet.';
        if ($t['claim_state'] === 'approved') $why[] = 'This listing is already claimed by its owner.';
        if ($t['claim_state'] === 'pending') $why[] = 'A claim of this listing is waiting for review (Listing Claims).';
        if ($t['last'] && $t['last']->status === 'sent' && now()->diffInDays($t['last']->created_at, true) < self::GAP_DAYS) {
            $why[] = 'This listing already got the email on ' . date('d M Y', strtotime($t['last']->created_at)) . ' (one every ' . self::GAP_DAYS . ' days).';
        }
        return $why;
    }

    /** why this address can't get it (empty = fine) */
    public static function addressBlockers(string $email): array
    {
        $email = mb_strtolower(trim($email));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) return ['Please enter a valid email address.'];
        $why = [];
        if (DB::table('listing_invite_optouts')->where('email', $email)->exists()) $why[] = "$email asked for no more emails from us (unsubscribed).";
        $recent = DB::table('listing_invites')->where('email', $email)->where('status', 'sent')->where('created_at', '>=', now()->subDays(self::GAP_DAYS))->orderByDesc('id')->first();
        if ($recent) $why[] = "$email already got a listing email on " . date('d M Y', strtotime($recent->created_at)) . ' (one per address every ' . self::GAP_DAYS . ' days).';
        return $why;
    }

    // ------------------------------------------------------------------ the text

    /** placeholders staff can use in the texts */
    public const PLACEHOLDERS = [
        '{name}' => 'listing name (with the campus, if a campus)', '{organisation}' => 'organisation name', '{campus}' => 'campus / branch name',
        '{city}' => 'city', '{type}' => 'university / college / institute / school', '{types}' => 'universities / colleges ...',
        '{page_link}' => 'their page on enrollzy.com', '{claim_link}' => 'the Claim your listing page', '{check_list}' => 'the details to check (bullet list)',
    ];

    /** the built-in text for an organisation type + level: [subject, body] */
    public static function defaults(int $type, string $level): array
    {
        $campus = $level === 'campus';
        $subject = $campus ? '{name} is listed on Enrollzy: please check your campus details'
            : '{name} is listed on Enrollzy: please check your details';
        $intro = $campus
            ? "We are happy to let you know that your {campus} campus of {organisation} is listed on Enrollzy (enrollzy.com), where students and parents explore {types} and send admission enquiries."
            : "We are happy to let you know that {name} is listed on Enrollzy (enrollzy.com), where students and parents explore {types} and send admission enquiries.";
        $body = "Dear Sir / Madam,\n\n$intro\n\nYour page: {page_link}\n\n"
            . "Please take a moment to check all the details we show, especially:\n{check_list}\n\n"
            . "The details can be edited only after the {type} " . ($campus ? 'campus ' : '') . "is claimed. Claiming is free and takes about two minutes: sign in, verify an official email address that is shown on your website, and our team approves the claim. After that you can send corrections, add photos and reply to reviews, and every change is checked by our team before it goes live.\n\n"
            . "Claim your listing: {claim_link}\n\n"
            . "If you notice anything wrong and would rather tell us by email, simply reply to this message.\n\n"
            . "Warm regards,\nTeam Enrollzy\ninfo@enrollzy.com | enrollzy.com";
        return [$subject, $body];
    }

    /** the text staff saved for this type + level, else the built-in one: [subject, body, custom?] */
    public static function template(int $type, string $level): array
    {
        $row = DB::table('listing_invite_templates')->where('organisation_type_id', $type)->where('level', $level)->first();
        if ($row) return [$row->subject, $row->body, true];
        return [...self::defaults($type, $level), false];
    }

    /** the template filled in for this listing: [subject, body] */
    public static function render(array $t, ?string $subject = null, ?string $body = null): array
    {
        if ($subject === null || $body === null) [$subject, $body] = self::template($t['type'], $t['level']);
        $words = self::WORDS[$t['type']] ?? ['institution', 'institutions'];
        $checks = self::CHECKS[$t['type']][$t['level']] ?? self::CHECKS[1][$t['level']];
        $map = [
            '{name}' => $t['label'], '{organisation}' => trim($t['org']->name),
            '{campus}' => $t['campus'] ? (trim((string) $t['campus']->campus_name) ?: (string) $t['campus']->city) : trim($t['org']->name),
            '{city}' => $t['city'] ?: 'your city', '{type}' => $words[0], '{types}' => $words[1],
            '{page_link}' => (string) $t['page'], '{claim_link}' => $t['claim'],
            '{check_list}' => implode("\n", array_map(fn ($c) => '- ' . $c, $checks)),
        ];
        return [trim(strtr($subject, $map)), trim(strtr($body, $map))];
    }

    // ------------------------------------------------------------------ sending

    public static function unsubscribeUrl(string $email): string
    {
        return URL::signedRoute('listing-invites.unsubscribe', ['e' => mb_strtolower(trim($email))]);
    }

    /** the email as HTML: the plain text with links, plus the unsubscribe line */
    public static function html(string $body, string $email): string
    {
        $h = e($body);
        $h = preg_replace('~(https?://[^\s<]+)~', '<a href="$1" style="color:#1d4ed8">$1</a>', $h);
        $h = nl2br($h);
        $u = e(self::unsubscribeUrl($email));
        return '<!DOCTYPE html><html><body style="font-family:Arial,sans-serif;font-size:14px;line-height:1.55;color:#1f2937;max-width:640px">'
            . $h . '<p style="margin-top:28px;font-size:12px;color:#6b7280">You got this email because your institution is listed on enrollzy.com. '
            . '<a href="' . $u . '" style="color:#6b7280">Do not send me these emails</a>.</p></body></html>';
    }

    /**
     * Send one listing email now and log it. Refuses (exception with the reasons) when a rule says no.
     * Returns the listing_invites row id.
     */
    public static function send(array $t, string $email, string $subject, string $body, ?int $adminId, bool $aiUsed = false): int
    {
        $email = mb_strtolower(trim($email));
        $why = array_merge(self::listingBlockers($t), self::addressBlockers($email));
        if ($why) throw new \RuntimeException(implode(' ', $why));
        $subject = mb_substr(trim($subject), 0, 250);
        $body = trim($body);
        if ($subject === '' || $body === '') throw new \RuntimeException('Subject and message cannot be empty.');
        if (!str_contains($body, $t['claim'])) throw new \RuntimeException('The message must keep the Claim your listing link: ' . $t['claim']);

        $id = DB::table('listing_invites')->insertGetId([
            'organisation_id' => $t['org']->id, 'campus_id' => $t['campus']?->id, 'email' => $email, 'subject' => $subject, 'body' => $body,
            'ai_used' => $aiUsed ? 1 : 0, 'status' => 'sending', 'sent_by' => $adminId, 'created_at' => now(), 'updated_at' => now(),
        ]);
        $unsub = self::unsubscribeUrl($email);
        try {
            Mail::send([], [], function ($m) use ($email, $subject, $body, $unsub) {
                $m->to($email)->subject($subject)
                    ->replyTo((string) env('LISTING_INVITE_REPLY_TO', 'info@enrollzy.com'), 'Team Enrollzy')
                    ->html(self::html($body, $email))
                    ->text($body . "\n\n--\nYou got this email because your institution is listed on enrollzy.com. No more emails: $unsub");
                $m->getHeaders()->addTextHeader('List-Unsubscribe', '<' . $unsub . '>');
            });
            DB::table('listing_invites')->where('id', $id)->update(['status' => 'sent', 'updated_at' => now()]);
        } catch (\Throwable $e) {
            DB::table('listing_invites')->where('id', $id)->update(['status' => 'failed', 'error' => mb_substr($e->getMessage(), 0, 490), 'updated_at' => now()]);
            throw new \RuntimeException('The email could not be sent: ' . $e->getMessage());
        }
        return $id;
    }

    public static function optOut(string $email): void
    {
        $email = mb_strtolower(trim($email));
        if (!filter_var($email, FILTER_VALIDATE_EMAIL)) return;
        DB::table('listing_invite_optouts')->insertOrIgnore(['email' => $email, 'created_at' => now(), 'updated_at' => now()]);
    }
}
