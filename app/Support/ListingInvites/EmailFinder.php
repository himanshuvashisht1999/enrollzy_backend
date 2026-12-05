<?php

namespace App\Support\ListingInvites;

use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;

/**
 * Finds the email addresses a listing shows on its OWN official website (home page, contact / about / admission pages and the
 * contact-type links of the home page; at most 15 pages in about 25 seconds, pages kept 6 hours). Only the institution's
 * own website is read, never other sites, and a page that refuses us is simply skipped. An address found here is also one
 * the institution could use to claim its listing (the claim rule: the claim email must be shown on its website).
 * Page reading is the same as the website's Claims::emailOnWebsite / emailsIn (enrollzy_frontend): keep them in step.
 */
class EmailFinder
{
    private const CONTACT_WORDS = '/contact|about|admission|enquir|inquir|reach|support|office|directory|administration|helpdesk|grievance|principal|director|registrar|disclosure|mandatory/i';

    private const SHARED_HOSTS = ['wixsite.com', 'blogspot.com', 'wordpress.com', 'sites.google.com', 'business.site', 'weebly.com', 'github.io',
        'webs.com', 'godaddysites.com', 'mystrikingly.com', 'jimdosite.com', 'facebook.com', 'instagram.com', 'linkedin.com'];

    /** addresses that are never an institution's contact */
    private const JUNK = '/(example\.(com|org)|sentry|wixpress|domain\.com|email\.com|yourname|yoursite|test@|noreply|no-reply|donotreply|\.(png|jpe?g|gif|svg|webp|css|js)$)/i';

    /** the listing's own website hosts ("cuchd.in", "admissions.cuchd.in") */
    public static function hosts(array $t): array
    {
        $out = [];
        // not the admission portal: it is often a shared exam site (e.g. exams.nta.nic.in for NIFT), not the institution's own
        $vals = [$t['campus']->campus_website ?? null, $t['org']->official_website ?? null];
        foreach (rescue(fn () => DB::table('organisation_domains')->where('organisation_id', $t['org']->id)->pluck('domain_name')->all(), [], false) as $d) $vals[] = $d;
        foreach ($vals as $v) {
            $v = trim((string) $v);
            if ($v === '') continue;
            $host = preg_replace('/^www\d?\./', '', mb_strtolower((string) parse_url(preg_match('~^https?://~i', $v) ? $v : 'https://' . $v, PHP_URL_HOST)));
            if (!$host || !str_contains($host, '.')) continue;
            foreach (self::SHARED_HOSTS as $s) if ($host === $s || str_ends_with($host, '.' . $s)) continue 2;
            $out[$host] = true;
        }
        return array_keys($out);
    }

    /** a URL on one of the hosts (or a sub-domain), else null */
    private static function ownPage(?string $url, array $hosts): ?string
    {
        $url = trim((string) $url);
        if ($url === '') return null;
        if (!preg_match('~^https?://~i', $url)) $url = 'https://' . $url;
        $h = preg_replace('/^www\d?\./', '', mb_strtolower((string) parse_url($url, PHP_URL_HOST)));
        foreach ($hosts as $d) if ($h === $d || str_ends_with($h, '.' . $d) || str_ends_with($d, '.' . $h)) return $url;
        return null;
    }

    /** every email address written on a page: plain, mailto:, "name [at] site [dot] in", HTML entities, Cloudflare-protected */
    public static function emailsIn(string $html): array
    {
        $html = preg_replace_callback('/data-cfemail="([0-9a-f]+)"/i', function ($m) {
            $hex = $m[1]; $k = hexdec(substr($hex, 0, 2)); $out = '';
            for ($i = 2; $i < strlen($hex); $i += 2) $out .= chr(hexdec(substr($hex, $i, 2)) ^ $k);
            return '> ' . $out . ' <';
        }, $html);
        $text = html_entity_decode(strip_tags(str_replace(['<', 'mailto:'], [' <', ' '], $html)), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $text .= ' ' . html_entity_decode(implode(' ', preg_match_all('/mailto:([^"\'?\s>]+)/i', $html, $mm) ? array_map('rawurldecode', $mm[1]) : []), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $text = preg_replace(['/\s*[\[\(\{]\s*at\s*[\]\)\}]\s*/i', '/\s*[\[\(\{]\s*dot\s*[\]\)\}]\s*/i', '/\s+at\s+(?=[a-z0-9-]+(\s*[\[\(]?\s*dot|\.))/i', '/\s+dot\s+(?=[a-z]{2,})/i'], ['@', '.', '@', '.'], $text);
        preg_match_all('/[a-z0-9._%+\-]+@[a-z0-9.\-]+\.[a-z]{2,}/i', $text, $m);
        return array_values(array_unique(array_map(fn ($e) => rtrim(mb_strtolower($e), '.'), $m[0])));
    }

    /** the words around an address on a page ("Admissions Office: admissions@x.ac.in, +91 ...") to judge what it is for */
    private static function context(string $html, string $email): string
    {
        $text = preg_replace('/\s+/', ' ', html_entity_decode(strip_tags(str_replace('<', ' <', $html)), ENT_QUOTES | ENT_HTML5, 'UTF-8'));
        $p = mb_stripos($text, $email);
        if ($p === false) return '';
        return trim(mb_substr($text, max(0, $p - 90), 90 + mb_strlen($email) + 40));
    }

    /**
     * Read the website: ['emails' => [email => ['pages' => [url...], 'context' => '...']], 'read' => pages read, 'hosts' => [...],
     * 'error' => why nothing could be read|null].
     */
    public static function find(array $t, ?callable $fetch = null): array
    {
        $hosts = self::hosts($t);
        if (!$hosts) return ['emails' => [], 'read' => 0, 'hosts' => [], 'error' => 'No official website is saved for this listing, so there is nothing to read. Add the website on the organisation / campus page first.'];
        $started = microtime(true);
        $read = 0;
        $fetch ??= function (string $url) use ($started): ?string {
            if (microtime(true) - $started > 25) return null;
            $key = 'listing-invite-page:' . md5($url);
            $hit = Cache::get($key);
            if (is_string($hit)) return $hit;
            try {
                $r = Http::timeout(8)->connectTimeout(5)->withOptions(['allow_redirects' => ['max' => 4]])
                    ->withHeaders(['User-Agent' => 'Mozilla/5.0 (compatible; EnrollzyBot/1.0; +https://enrollzy.com/claim-your-listing)', 'Accept' => 'text/html,application/xhtml+xml'])
                    ->get($url);
            } catch (\Throwable $e) {
                return null;
            }
            if (!$r->successful() || !str_contains(strtolower((string) $r->header('Content-Type')), 'html')) return null;
            $body = substr($r->body(), 0, 3000000);
            Cache::put($key, $body, now()->addHours(6));
            return $body;
        };
        $queue = []; $seen = [];
        $push = function (?string $u) use (&$queue, &$seen, $hosts) {
            $u = self::ownPage($u, $hosts);
            if (!$u) return;
            $k = rtrim(preg_replace('~#.*$~', '', $u), '/');
            if (isset($seen[$k]) || count($seen) >= 15) return;
            $seen[$k] = true; $queue[] = $u;
        };
        foreach ($hosts as $h) {
            $push('https://' . $h . '/');
            foreach (['contact-us', 'contact', 'contactus', 'admissions', 'admission', 'about-us'] as $p) $push('https://' . $h . '/' . $p);
        }
        $found = [];
        $homeLinksAdded = false;
        while ($queue) {
            $url = array_shift($queue);
            $html = $fetch($url);
            if ($html === null) continue;
            $read++;
            foreach (self::emailsIn($html) as $e) {
                if (preg_match(self::JUNK, $e) || !filter_var($e, FILTER_VALIDATE_EMAIL)) continue;
                $found[$e] ??= ['pages' => [], 'context' => self::context($html, $e)];
                if (count($found[$e]['pages']) < 3) $found[$e]['pages'][] = $url;
            }
            if (!$homeLinksAdded && preg_match('~^https?://[^/]+/?$~', $url)) {
                $homeLinksAdded = true;
                if (preg_match_all('~<a\b[^>]*href=["\']([^"\'#]+)["\'][^>]*>(.*?)</a>~is', $html, $m, PREG_SET_ORDER)) {
                    foreach ($m as $a) {
                        if (!preg_match(self::CONTACT_WORDS, $a[1] . ' ' . strip_tags($a[2]))) continue;
                        $href = html_entity_decode($a[1]);
                        if (str_starts_with($href, '//')) $href = 'https:' . $href;
                        elseif (str_starts_with($href, '/')) $href = rtrim($url, '/') . $href;
                        elseif (!preg_match('~^https?://~i', $href)) $href = rtrim($url, '/') . '/' . $href;
                        $push($href);
                    }
                }
            }
            if (count($found) >= 25) break;
        }
        return ['emails' => $found, 'read' => $read, 'hosts' => $hosts,
            'error' => $read ? null : 'The official website (' . implode(', ', $hosts) . ') could not be opened just now (it may be down or blocking automatic visits).'];
    }

    /** simple ranking without AI: admissions / info / contact on the institution's own domain first */
    public static function score(string $email, array $hosts): int
    {
        [$local, $domain] = explode('@', $email) + [1 => ''];
        $s = 0;
        foreach ($hosts as $h) if ($domain === $h || str_ends_with($domain, '.' . $h) || str_ends_with($h, '.' . $domain)) { $s += 50; break; }
        if (preg_match('/admission|enquir|inquir/', $local)) $s += 30;
        elseif (preg_match('/^(info|contact|office|registrar|principal|director|helpdesk)/', $local)) $s += 20;
        if (preg_match('/hr|career|job|placement|tender|alumni|exam|accounts|fee|webmaster|grievance|ragging/', $local)) $s -= 15;
        return $s;
    }
}
