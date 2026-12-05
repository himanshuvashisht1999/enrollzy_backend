<?php

namespace App\Support\ListingInvites;

use App\Services\GeminiOrganisationScraperService;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;

/**
 * The AI helper for listing emails (5 Dec 2026, owner's choice: Gemini, staff approve before anything is sent):
 *  - personalise(): rewrites the email for one listing from its own data in the CRM (never invents facts, keeps both links)
 *  - pickEmails():  ranks the addresses EmailFinder read on the official website (which one is the admissions / main contact)
 *  - draftReply():  a reply to an email in the staff mailbox (CRM > Mail), with the listing's details when the sender's
 *                   domain is one of our listings
 * Gemini first, Claude if Gemini fails (same as the exam watcher). Nothing here sends anything: staff read, edit and send.
 */
class Ai
{
    /** [data, engine] from the first engine that answers */
    public static function ask(string $prompt, array $keys): array
    {
        $last = null;
        foreach (['gemini', 'claude'] as $engine) {
            try {
                $svc = app(GeminiOrganisationScraperService::class)->useEngine($engine);
                if ($engine === 'claude') config(['services.anthropic.model' => 'claude-sonnet-5-5', 'services.anthropic.effort' => 'low']);
                return [$svc->runJsonCommand($prompt, $keys, false), $engine];
            } catch (\Throwable $e) {
                $last = $e;
                Log::info("Listing emails AI: {$engine} failed, trying the other engine", ['error' => $e->getMessage()]);
            }
        }
        throw new \RuntimeException('The AI could not answer just now: ' . ($last?->getMessage() ?? 'no AI key is set.'));
    }

    /** facts from our own database about the listing, one per line (only what we really have) */
    public static function facts(array $t): string
    {
        $o = $t['org'];
        $lines = ['Name: ' . $t['label'], 'Type: ' . $t['type_title'] . ($t['campus'] ? ' (one campus / branch)' : '')];
        if ($t['city']) $lines[] = 'Location: ' . $t['city'];
        if ($o->established_year) $lines[] = 'Established: ' . $o->established_year;
        $courses = DB::table('organisation_courses')->where('organisation_id', $o->id)->where('status', 1)
            ->when($t['campus'], fn ($q) => $q->where('campus_id', $t['campus']->id))->count();
        if ($courses) $lines[] = "Programmes listed on our page: $courses";
        if (!$t['campus']) {
            $campuses = DB::table('campuses')->where('organisation_id', $o->id)->whereNull('deleted_at')->where('status', 1)->count();
            if ($campuses > 1) $lines[] = "Campuses listed: $campuses";
        }
        if ($t['website']) $lines[] = 'Official website: ' . $t['website'];
        return implode("\n", $lines);
    }

    /** the email rewritten for this listing: [subject, body, engine]; both links are always kept */
    public static function personalise(array $t, string $subject, string $body): array
    {
        $facts = self::facts($t);
        $prompt = <<<TXT
You write a short, polite business email for Enrollzy (enrollzy.com), an Indian education platform where students and parents explore institutions and send admission enquiries.
The email tells an institution that its page is listed on Enrollzy, asks them to check all the details, and explains that details can be edited only after they claim the listing (free).

FACTS FROM OUR DATABASE (use only these, never add any other fact, number, ranking or promise):
{$facts}

CURRENT EMAIL (keep its meaning, structure and both links exactly as written):
Subject: {$subject}
<<<
{$body}
>>>

Rewrite it so it feels written for this institution: mention one or two of the facts naturally (e.g. the number of programmes we list, the city), keep it under 220 words, simple Indian business English, warm but not pushy, no emojis, no marketing hype, no "I hope this email finds you well".
Rules: keep the page link and the claim link EXACTLY as they are, each on its own line; keep the bullet list of details to check; sign off as "Team Enrollzy"; do not promise leads, rankings or results.
Reply with ONLY this JSON: {"subject":"","body":""}
TXT;
        [$d, $engine] = self::ask($prompt, ['subject', 'body']);
        $s = trim((string) ($d['subject'] ?? '')) ?: $subject;
        $b = trim((string) ($d['body'] ?? '')) ?: $body;
        // the links must survive whatever the AI did
        if ($t['page'] && !str_contains($b, $t['page'])) $b .= "\n\nYour page: " . $t['page'];
        if (!str_contains($b, $t['claim'])) $b .= "\n\nClaim your listing: " . $t['claim'];
        return [mb_substr($s, 0, 250), $b, $engine];
    }

    /**
     * Rank the addresses found on the website: [['email', 'role', 'reason', 'best', 'pages'], ...] best first, plus the engine
     * ('rules' when the AI could not answer: then a simple ranking is used).
     */
    public static function pickEmails(array $t, array $found): array
    {
        $hosts = $found['hosts'] ?? [];
        $list = [];
        foreach ($found['emails'] as $e => $info) $list[$e] = ['email' => $e, 'role' => '', 'reason' => '', 'best' => false, 'pages' => $info['pages'], 'score' => EmailFinder::score($e, $hosts)];
        if (!$list) return [[], null];
        $lines = implode("\n", array_map(fn ($e, $i) => "- $e | found on: " . ($i['pages'][0] ?? '') . ' | text around it: "' . $i['context'] . '"', array_keys($found['emails']), $found['emails']));
        $where = $t['campus'] ? ' (the ' . (trim((string) $t['campus']->campus_name) ?: $t['campus']->city) . ' campus if it has its own address)' : '';
        $prompt = <<<TXT
These email addresses were found on the official website of "{$t['label']}" ({$t['type_title']}). We want to email the institution's main office or admissions office to tell them their Enrollzy listing exists and can be claimed.
{$lines}

For each address say what it is for (role, max 6 words, from the text around it) and mark the single best one to contact (admissions office or main official contact of THIS institution{$where}; not HR, jobs, tenders, exams, alumni, grievance or a person's private address unless nothing else exists).
Reply with ONLY this JSON: {"emails":[{"email":"","role":"","best":false,"reason":""}]}
TXT;
        $engine = 'rules';
        try {
            [$d, $engine] = self::ask($prompt, ['emails']);
            foreach ((array) ($d['emails'] ?? []) as $r) {
                $e = mb_strtolower(trim((string) ($r['email'] ?? '')));
                if (!isset($list[$e])) continue;                          // only addresses really found on the website
                $list[$e]['role'] = mb_substr(trim((string) ($r['role'] ?? '')), 0, 60);
                $list[$e]['reason'] = mb_substr(trim((string) ($r['reason'] ?? '')), 0, 200);
                if (!empty($r['best'])) $list[$e]['best'] = true;
            }
        } catch (\Throwable $e) {
            Log::info('Listing emails: AI ranking failed, simple ranking used', ['error' => $e->getMessage()]);
        }
        $list = array_values($list);
        if (!array_filter(array_column($list, 'best'))) {
            usort($list, fn ($a, $b) => $b['score'] <=> $a['score']);
            $list[0]['best'] = true;
        }
        usort($list, fn ($a, $b) => [$b['best'], $b['score']] <=> [$a['best'], $a['score']]);
        return [$list, $engine];
    }

    /** a listing whose website domain matches the sender's address, else null */
    public static function listingForEmail(string $email): ?array
    {
        $domain = mb_strtolower((string) substr(strrchr($email, '@') ?: '', 1));
        if ($domain === '' || in_array($domain, ['gmail.com', 'yahoo.com', 'yahoo.co.in', 'outlook.com', 'hotmail.com', 'rediffmail.com', 'icloud.com'], true)) {
            $inv = DB::table('listing_invites')->where('email', mb_strtolower($email))->orderByDesc('id')->first();
            return $inv ? Invites::target((int) $inv->organisation_id, $inv->campus_id) : null;
        }
        $inv = DB::table('listing_invites')->where('email', 'like', '%@' . $domain)->orderByDesc('id')->first();
        if ($inv) return Invites::target((int) $inv->organisation_id, $inv->campus_id);
        $org = DB::table('organisations')->where(fn ($q) => $q->where('official_website', 'like', '%' . $domain . '%')->orWhere('helpdesk_email', 'like', '%@' . $domain))->first(['id']);
        if ($org) return Invites::target((int) $org->id);
        $c = DB::table('campuses')->whereNull('deleted_at')->where(fn ($q) => $q->where('campus_website', 'like', '%' . $domain . '%')->orWhere('campus_email', 'like', '%@' . $domain))->first(['id', 'organisation_id']);
        return $c ? Invites::target((int) $c->organisation_id, $c->id) : null;
    }

    /** a reply to an email in the staff mailbox: [reply text, engine, listing label|null] */
    public static function draftReply(string $subject, string $thread, string $fromEmail, string $staffName): array
    {
        $t = rescue(fn () => self::listingForEmail($fromEmail), null, false);
        $context = "Enrollzy (enrollzy.com) is an Indian education platform: students and parents explore universities, colleges, coaching institutes and schools and send admission enquiries; Enrollzy also helps students with online degree admissions and counselling. Institutions can claim their free listing at enrollzy.com/claim-your-listing (sign in, verify an official email shown on their website, our team approves), then send corrections (fees, courses, contacts, addresses and more), add photos and reply to reviews; every change is checked by our team before it goes live. Contact: info@enrollzy.com.";
        if ($t) {
            $context .= "\n\nTHE SENDER LOOKS LIKE THIS LISTING ON ENROLLZY:\n" . self::facts($t) . "\nTheir page: {$t['page']}\nClaim link: {$t['claim']}\nClaim status: "
                . ($t['claim_state'] === 'approved' ? 'already claimed' : ($t['claim_state'] === 'pending' ? 'claim waiting for our review' : 'not claimed yet'));
        }
        $thread = mb_substr(trim($thread), 0, 12000);
        $prompt = <<<TXT
You draft an email reply for {$staffName} at Enrollzy. A staff member will read and edit it before sending.

WHAT YOU MAY SAY ABOUT ENROLLZY (use only this, never invent prices, partnerships, rankings, dates or promises):
{$context}

EMAIL RECEIVED (subject: {$subject}), with any earlier messages quoted below it:
<<<
{$thread}
>>>

Write the reply: answer what they asked using only the information above; if they ask something we do not know (fees we don't have, a meeting time, a price), say a team member will confirm and leave a clear [placeholder] for the staff member to fill. Simple, polite Indian business English, short paragraphs, under 180 words, no subject line, start with a greeting, end with "Regards," and "{$staffName}" and "Team Enrollzy".
Reply with ONLY this JSON: {"reply":""}
TXT;
        [$d, $engine] = self::ask($prompt, ['reply']);
        $reply = trim((string) ($d['reply'] ?? ''));
        if ($reply === '') throw new \RuntimeException('The AI did not write a reply. Please try again.');
        return [$reply, $engine, $t['label'] ?? null];
    }
}
