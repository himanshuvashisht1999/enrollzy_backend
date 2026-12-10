<?php

namespace App\Services\ExamModule\Watcher;

use Illuminate\Support\Facades\Http;

/**
 * 27 Nov 2026: reads one official page for the watcher: readable text, its links, and a fingerprint that ignores the parts
 * that change on every visit (visitor counters, server clock, "last updated" stamps) so only real changes count.
 */
class PageReader
{
    public const MAX_TEXT = 120000;

    /** ['ok' => bool, 'status' => string, 'text' => string, 'links' => [[text, url], ...], 'hash' => ?string] */
    public function read(string $url): array
    {
        try {
            $res = Http::withoutVerifying()->timeout(30)->connectTimeout(15)->withHeaders([
                'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/124.0 Safari/537.36',
                'Accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
                'Accept-Language' => 'en-IN,en;q=0.9',
            ])->get($url);
        } catch (\Throwable $e) {
            return $this->fail('could not connect: ' . mb_substr($e->getMessage(), 0, 120));
        }
        if (!$res->successful()) return $this->fail('HTTP ' . $res->status());
        $type = strtolower((string) $res->header('Content-Type'));
        $html = (string) $res->body();
        if (str_contains($type, 'pdf') || str_starts_with($html, '%PDF')) return $this->fail('the address is a PDF, not a page');
        if (preg_match('/Just a moment\.\.\.|cf-browser-verification|challenge-platform|Attention Required! \| Cloudflare/i', $html)) {
            return $this->fail('the site shows a bot check (skipped)');
        }
        $base = (string) (optional($res->effectiveUri())->__toString() ?: $url);
        $links = $this->links($html, $base);
        $text = $this->text($html);
        if (mb_strlen($text) < 40) return $this->fail('the page has almost no text (it may need JavaScript)');
        return ['ok' => true, 'status' => 'read OK', 'text' => $text, 'links' => $links, 'hash' => $this->fingerprint($text, $links)];
    }

    public function text(string $html): string
    {
        $h = preg_replace('~<(script|style|noscript|svg|iframe)\b[^>]*>.*?</\1>~is', ' ', $html);
        $h = preg_replace('~<(br|hr)\s*/?>~i', "\n", $h);
        $h = preg_replace('~</(p|div|li|tr|h[1-6]|table|section|article|ul|ol|marquee|span)>~i', "\n", $h);
        $h = preg_replace('~</t[dh]>~i', ' | ', $h);
        $t = html_entity_decode(strip_tags($h), ENT_QUOTES | ENT_HTML5, 'UTF-8');
        $t = preg_replace('/[ \t\x{00A0}]+/u', ' ', $t);
        $t = preg_replace('/\s*\n\s*/', "\n", $t);
        $t = preg_replace("/\n{2,}/", "\n", trim($t));
        return mb_substr($t, 0, self::MAX_TEXT);
    }

    /** [[link text, absolute url], ...], de-duplicated, without mailto / javascript / anchors */
    public function links(string $html, string $base): array
    {
        preg_match_all('~<a\b[^>]*href\s*=\s*["\']([^"\'#][^"\']*)["\'][^>]*>(.*?)</a>~is', $html, $m, PREG_SET_ORDER);
        $out = [];
        foreach ($m as $a) {
            $href = html_entity_decode(trim($a[1]), ENT_QUOTES | ENT_HTML5, 'UTF-8');
            if (preg_match('~^(mailto:|tel:|javascript:)~i', $href)) continue;
            $abs = $this->absolute($href, $base);
            if (!$abs) continue;
            $txt = trim(preg_replace('/\s+/u', ' ', html_entity_decode(strip_tags($a[2]), ENT_QUOTES | ENT_HTML5, 'UTF-8')));
            $out[$abs] ??= [mb_substr($txt, 0, 300), $abs];
        }
        return array_values(array_slice($out, 0, 1500));
    }

    public function absolute(string $href, string $base): ?string
    {
        if (preg_match('~^https?://~i', $href)) return $href;
        $p = parse_url($base);
        if (empty($p['host'])) return null;
        $root = ($p['scheme'] ?? 'https') . '://' . $p['host'] . (isset($p['port']) ? ':' . $p['port'] : '');
        if (str_starts_with($href, '//')) return ($p['scheme'] ?? 'https') . ':' . $href;
        if (str_starts_with($href, '/')) return $root . $href;
        $dir = preg_replace('~/[^/]*$~', '/', $p['path'] ?? '/');
        $path = $dir . $href;
        $parts = [];
        foreach (explode('/', $path) as $seg) {
            if ($seg === '..') array_pop($parts); elseif ($seg !== '.') $parts[] = $seg;
        }
        return $root . implode('/', $parts);
    }

    /** text + link addresses, minus lines that change on every visit */
    public function fingerprint(string $text, array $links): string
    {
        $lines = array_filter(explode("\n", $text), fn ($l) => !preg_match('/visitor|hits?\s*:|page views|server time|last (updated|modified)|copyright|©|\d{1,2}:\d{2}:\d{2}/i', $l));
        return sha1(implode("\n", $lines) . "\n" . implode("\n", array_column($links, 1)));
    }

    /** a quote "is on the page" when its words appear in the page text in the same order (spacing, case and punctuation ignored) */
    public static function contains(string $haystack, ?string $needle): bool
    {
        $n = self::squash((string) $needle);
        return mb_strlen($n) >= 6 && str_contains(self::squash($haystack), $n);
    }

    public static function squash(string $s): string
    {
        return preg_replace('/[^a-z0-9]+/u', '', mb_strtolower(html_entity_decode($s, ENT_QUOTES | ENT_HTML5, 'UTF-8')));
    }

    private function fail(string $why): array
    {
        return ['ok' => false, 'status' => $why, 'text' => '', 'links' => [], 'hash' => null];
    }
}
