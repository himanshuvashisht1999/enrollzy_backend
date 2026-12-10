<?php

namespace App\Services\Seo;

use App\Models\SeoSiteSetting;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Schema;

/**
 * IndexNow (25 Nov 2026): tells Bing, Yandex, Seznam and Naver straight away when a website page is added, changed or
 * removed. Switch + key: CRM > SEO > Robots & Sitemap (seo_site_settings). The website serves the key at
 * https://<preferred host>/<key>.txt (SeoController::indexNowKey on the website).
 *
 * - watch(): after a CRM save / delete of a university, college, school, coaching institute, course, blog, exam,
 *   scholarship, counselling or content page, its website address is sent once the CRM response has gone out.
 * - submit(): sends a list of addresses (max 10,000 per request, as IndexNow allows).
 * - sitemapUrls(): every address in the website's sitemap (for "Send all sitemap pages now").
 */
class IndexNow
{
    public const ENDPOINT = 'https://api.indexnow.org/indexnow';
    private static array $pending = [];
    private static bool $hooked = false;
    private static ?array $cfg = null;

    /** [host, key] when IndexNow is switched on and set up, else null. */
    public static function config(): ?array
    {
        if (self::$cfg !== null) return self::$cfg ?: null;
        self::$cfg = [];
        if (!rescue(fn () => Schema::hasColumn('seo_site_settings', 'indexnow_enabled'), false, false)) return null;
        $s = SeoSiteSetting::first();
        if (!$s || !$s->indexnow_enabled || !$s->indexnow_key || !$s->preferred_host) return null;
        return self::$cfg = ['host' => $s->preferred_host, 'key' => $s->indexnow_key];
    }

    public static function base(): ?string
    {
        $c = self::config();
        return $c ? 'https://' . $c['host'] : null;
    }

    /** Registers the save / delete hooks (called from AppServiceProvider::boot). */
    public static function watch(): void
    {
        $models = [\App\Models\Organisation::class, \App\Models\OrganisationCourse::class, \App\Models\Course::class, \App\Models\Blog::class,
            \App\Models\Scholarship::class, \App\Models\Page::class, \App\Models\ExamModule\Exam::class, \App\Models\Counselling\Counselling::class];
        foreach ($models as $class) {
            if (!class_exists($class)) continue;
            $class::saved(fn (Model $m) => self::queueFor($m));
            $class::deleted(fn (Model $m) => self::queueFor($m));
        }
    }

    /** Website address(es) of a saved / deleted record. */
    public static function urlsFor(Model $m): array
    {
        $base = self::base(); if (!$base) return [];
        $slug = fn ($v) => $v !== null && $v !== '' ? rawurlencode((string) $v) : null;
        $table = $m->getTable();
        if ($table === 'organisation_courses') {
            $org = DB::table('organisations')->where('id', $m->organisation_id)->first(['organisation_type_id', 'slug']);
            return $org ? self::orgUrl($base, (int) $org->organisation_type_id, $org->slug) : [];
        }
        return match ($table) {
            'organisations' => self::orgUrl($base, (int) $m->organisation_type_id, $m->slug),
            'courses' => $slug($m->slug) ? ["$base/course/" . $slug($m->slug)] : [],
            'blogs' => $slug($m->slug) ? ["$base/blog/" . $slug($m->slug)] : [],
            'scholarships' => ["$base/scholarship-detail/" . ($slug($m->slug) ?? (int) $m->id)],
            'pages' => $slug($m->slug) ? ["$base/page/" . $slug($m->slug)] : [],
            'exm_exams' => $slug($m->slug) ? ["$base/exam/" . $slug($m->slug)] : [],
            'cns_counsellings' => $slug($m->slug) ? ["$base/counselling/" . $slug($m->slug)] : [],
            default => [],
        };
    }

    private static function orgUrl(string $base, int $type, ?string $slug): array
    {
        if (!$slug) return [];
        $path = [1 => 'university-detail', 2 => 'college-detail', 3 => 'coaching-detail', 4 => 'school-detail', 9 => 'learning-platforms'][$type] ?? null;
        return $path ? ["$base/$path/" . rawurlencode($slug)] : [];
    }

    /** Collects the record's addresses; they are sent together once this CRM request has finished. */
    public static function queueFor(Model $m): void
    {
        if (app()->runningInConsole()) return;   // bulk imports / artisan commands: use "Send all sitemap pages now" instead
        rescue(function () use ($m) {
            foreach (self::urlsFor($m) as $u) self::$pending[$u] = true;
            if (self::$pending && !self::$hooked) {
                self::$hooked = true;
                app()->terminating(function () {
                    $urls = array_slice(array_keys(self::$pending), 0, 500);
                    self::$pending = [];
                    if ($urls) self::submit($urls);
                });
            }
        }, null, false);
    }

    /** Sends addresses to IndexNow. Returns [ok, message]; the result is also saved on the settings row. */
    public static function submit(array $urls): array
    {
        $c = self::config();
        if (!$c) return [false, 'IndexNow is switched off or has no key.'];
        $urls = array_values(array_unique(array_filter($urls, fn ($u) => str_starts_with($u, 'https://' . $c['host'] . '/'))));
        if (!$urls) return [false, 'No addresses on ' . $c['host'] . ' to send.'];
        $sent = 0; $codes = [];
        foreach (array_chunk($urls, 10000) as $chunk) {
            $res = rescue(fn () => Http::timeout(30)->acceptJson()->post(self::ENDPOINT, [
                'host' => $c['host'], 'key' => $c['key'], 'keyLocation' => 'https://' . $c['host'] . '/' . $c['key'] . '.txt', 'urlList' => $chunk,
            ]), null, false);
            $code = $res ? $res->status() : 0;
            $codes[] = $code;
            if (in_array($code, [200, 202], true)) $sent += count($chunk);
        }
        // 200 = received, 202 = received (key check still pending); 403 = key file not found / wrong; 422 = address not on host; 429 = too many
        $meaning = [200 => 'received', 202 => 'received, key check pending', 400 => 'bad request', 403 => 'key not valid (key file not found)', 422 => 'addresses do not match the host', 429 => 'too many requests', 0 => 'no answer'];
        $msg = "$sent of " . count($urls) . ' addresses sent (' . implode(', ', array_map(fn ($k) => $k . ' ' . ($meaning[$k] ?? ''), array_unique($codes))) . ')';
        rescue(fn () => SeoSiteSetting::query()->limit(1)->update(['indexnow_last_at' => now(), 'indexnow_last_result' => mb_substr($msg, 0, 500)]), null, false);
        if ($sent < count($urls)) Log::warning('IndexNow: ' . $msg);
        return [$sent === count($urls), $msg];
    }

    /** Every address listed in the website's sitemap (sitemap index + parts). */
    public static function sitemapUrls(): array
    {
        $base = self::base(); if (!$base) return [];
        $get = fn ($u) => rescue(fn () => Http::timeout(120)->get($u)->body(), '', false);
        preg_match_all('#<loc>([^<]+)</loc>#', $get("$base/sitemap.xml"), $parts);
        $urls = [];
        foreach ($parts[1] as $p) {
            preg_match_all('#<loc>([^<]+)</loc>#', $get(html_entity_decode($p)), $m);
            foreach ($m[1] as $u) $urls[html_entity_decode($u)] = true;
        }
        return array_keys($urls);
    }
}
