<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class GeminiOrganisationScraperService
{
    protected ?string $apiKey;
    protected string $model;
    /** which AI runs the master commands: 'gemini' (Create by Bot) or 'claude' (Create by Claude) */
    protected string $engine = 'gemini';

    public function __construct()
    {
        $this->apiKey = config('services.gemini.api_key');
        $this->model = config('services.gemini.model', 'gemini-3.6-flash');
    }

    /** Run the same master commands on Claude instead of Gemini ('claude'), or back on Gemini ('gemini'). */
    public function useEngine(?string $engine): static
    {
        $this->engine = $engine === 'claude' ? 'claude' : 'gemini';
        return $this;
    }

    public function engine(): string
    {
        return $this->engine;
    }

    /** The chosen engine's API key is set (Gemini's, or Claude's). */
    protected function assertConfigured(): void
    {
        if ($this->engine === 'claude') {
            if (!app(ClaudeExtractionService::class)->isConfigured()) {
                throw new \Exception('Claude API key is not configured. Please set ANTHROPIC_API_KEY in your .env file.');
            }
        } elseif (empty($this->apiKey)) {
            throw new \Exception('Gemini API key is not configured. Please set GEMINI_API_KEY in your .env file.');
        }
    }

    /**
     * Extract organisation, campus, department, or course details from a given URL using Gemini + Search Grounding
     */
    public function extractFromUrl(
        string $url,
        string $orgTypeTitle = 'University',
        int $orgTypeId = 1,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        ?string $customPrompt = null,
        string $mode = 'organisation',
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): array
    {
        $this->assertConfigured();

        if (!empty($customPrompt)) {
            $prompt = $this->sanitizeUtf8($customPrompt);
        } else {
            // 1. Fetch initial content from the main URL (with smart automatic linked sub-page discovery)
            $websiteContent = $this->fetchUrlContent($url, $mode, true, $targetCampus, $targetDepartment, $targetNames);

            // 2. Fetch and combine content from any additional reference URLs
            $combinedContent = "=== PRIMARY OFFICIAL WEBSITE URL: {$url} ===\n" . $websiteContent;
            if (!empty($referenceUrls)) {
                $combinedContent .= "\n\n=== ADDITIONAL REFERENCE SOURCES PROVIDED BY ADMIN ===";
                foreach ($referenceUrls as $idx => $refUrl) {
                    $refNum = $idx + 1;
                    $refContent = $this->fetchUrlContent($refUrl, $mode, false, null, null, $targetNames);
                    $combinedContent .= "\n\n--- REFERENCE SOURCE #{$refNum}: {$refUrl} ---\n" . mb_substr($refContent, 0, 10000, 'UTF-8');
                }
            }

            // 3. Build structured extraction prompt tailored to the selected Entity Mode
            $prompt = $this->buildPrompt($url, $combinedContent, $orgTypeTitle, $orgTypeId, $referenceUrls, $targetOrg, $mode, $targetCampus, $targetDepartment, $searchGoogle, $targetNames);
        }

        // Candidate fallback models in order of speed and stability
        $modelsToTry = array_values(array_filter(array_unique([
            $this->model,
            'gemini-3.6-flash',
            'gemini-3.7-flash',
            'gemini-3.1-flash-lite',
        ]), fn($m) => !empty($m) && !in_array($m, ['gemini-1.5-flash', 'gemini-2.0-flash', 'gemini-2.5-flash'])));

        $searchGoogleForApi = $searchGoogle;

        // the AI may open pages of the official website (and the admin's reference sites) to read what the pre-read content
        // misses: department pages, HOD message, faculty lists, the "data file" addresses of JavaScript sites. No other website.
        $domains = self::officialFetchDomains(array_merge([$url], $referenceUrls));

        return $this->executePrompt($this->sanitizeUtf8($prompt), $modelsToTry, $searchGoogleForApi, $domains);
    }

    /** The domains the AI may open pages on for these addresses: each host and its registered domain (departments.nitj.ac.in, nitj.ac.in). */
    public static function officialFetchDomains(array $urls): array
    {
        $out = [];
        foreach ($urls as $u) {
            $h = preg_replace('/^www\./', '', strtolower((string) parse_url((string) $u, PHP_URL_HOST)));
            if ($h === '' || !str_contains($h, '.')) continue;
            $out[$h] = true;
            $out[self::rootDomain($h)] = true;
        }
        return array_keys($out);
    }

    /**
     * Public method to build the prompt for preview / customization
     */
    public function buildExtractionPrompt(
        string $url,
        string $orgTypeTitle = 'University',
        int $orgTypeId = 1,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        string $content = '',
        string $mode = 'organisation',
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): string {
        if (empty($content) && !empty($url) && filter_var($url, FILTER_VALIDATE_URL) && !str_contains($url, 'example.edu')) {
            $websiteContent = $this->fetchUrlContent($url, $mode, true, $targetCampus, $targetDepartment, $targetNames);
            $content = "=== PRIMARY OFFICIAL WEBSITE URL: {$url} ===\n" . $websiteContent;
            if (!empty($referenceUrls)) {
                $content .= "\n\n=== ADDITIONAL REFERENCE SOURCES PROVIDED BY ADMIN ===";
                foreach ($referenceUrls as $idx => $refUrl) {
                    $refNum = $idx + 1;
                    $refContent = $this->fetchUrlContent($refUrl, $mode, false, null, null, $targetNames);
                    $content .= "\n\n--- REFERENCE SOURCE #{$refNum}: {$refUrl} ---\n" . mb_substr($refContent, 0, 10000, 'UTF-8');
                }
            }
        }
        return $this->sanitizeUtf8($this->buildPrompt($url, $content, $orgTypeTitle, $orgTypeId, $referenceUrls, $targetOrg, $mode, $targetCampus, $targetDepartment, $searchGoogle, $targetNames));
    }

    /**
     * Extract scoped updates for an existing organisation strictly for enabled/selected fields
     */
    public function extractScopedUpdates(
        string $url,
        string $orgTypeTitle,
        int $orgTypeId,
        array $allowedFields,
        array $currentData
    ): array {
        $this->assertConfigured();

        $websiteContent = $this->fetchUrlContent($url);
        $prompt = $this->buildScopedUpdatePrompt($url, $websiteContent, $orgTypeTitle, $allowedFields, $currentData);

        $modelsToTry = array_values(array_filter(array_unique([
            $this->model,
            'gemini-3.6-flash',
            'gemini-3.7-flash',
            'gemini-3.1-flash-lite',
        ]), fn($m) => !empty($m) && !in_array($m, ['gemini-1.5-flash', 'gemini-2.0-flash', 'gemini-2.5-flash'])));

        return $this->executePrompt($prompt, $modelsToTry, true);
    }

    /**
     * Execute a prompt against Gemini models with fallback
     */
    protected function executePrompt(string $prompt, array $modelsToTry, bool $searchGoogle = true, array $fetchDomains = []): array
    {
        $lastError = null;
        $prompt = $this->sanitizeUtf8($prompt);
        if ($fetchDomains) {
            $prompt .= "\n\nOFFICIAL WEBSITE ACCESS: you may open pages of the official website (" . implode(', ', $fetchDomains) . ") to read what the"
                . " content above does not give: department / course pages, the Message of HOD, Faculty, Labs and Programmes pages, and the"
                . " \"data file\" addresses listed above. Open no other website. \"No Google search\" means no search engine; reading these"
                . " official pages is allowed. Still reply with the JSON only.";
        }

        // Create by Claude: the same command, run on Claude (with web search when search grounding is on; official pages always)
        if ($this->engine === 'claude') {
            $text = $this->sanitizeUtf8(app(ClaudeExtractionService::class)->run($prompt, $searchGoogle, null, $fetchDomains ?: null));
            $data = $this->decodeExtractionJson($text);
            if ($data === null) {
                throw new \Exception('Claude replied, but not with the expected JSON. Please try again (or shorten the command).');
            }
            return $this->normalizeExtractedPayload($data);
        }

        foreach ($modelsToTry as $modelName) {
            $endpoint = "https://generativelanguage.googleapis.com/v1beta/models/{$modelName}:generateContent?key={$this->apiKey}";

            $payload = [
                'contents' => [
                    [
                        'role' => 'user',
                        'parts' => [
                            ['text' => $prompt]
                        ]
                    ]
                ],
                'generationConfig' => [
                    'temperature' => 0.1,
                    'maxOutputTokens' => 32768,
                    'thinkingConfig' => [
                        'thinkingBudget' => 0,
                    ],
                ]
            ];

            // Google Search only when search is on; URL context opens the official pages named in the command
            $tools = array_values(array_filter([
                $searchGoogle ? ['google_search' => (object)[]] : null,
                $fetchDomains ? ['url_context' => (object)[]] : null,
            ]));
            if ($tools) {
                $payload['tools'] = $tools;
            }

            try {
                $response = Http::withoutVerifying()->timeout(120)->post($endpoint, $payload);

                if (!empty($payload['tools']) && !$response->successful()) {
                    // Fallback tool naming if needed
                    if ($response->status() === 400 && str_contains($response->body(), 'tools')) {
                        $payload['tools'] = array_values(array_filter([
                            $searchGoogle ? ['googleSearch' => (object)[]] : null,
                            $fetchDomains ? ['urlContext' => (object)[]] : null,
                        ]));
                        $response = Http::withoutVerifying()->timeout(120)->post($endpoint, $payload);
                    }

                    if (!$response->successful() && $response->status() !== 404) {
                        // Try without tool if tools conflict
                        unset($payload['tools']);
                        $response = Http::withoutVerifying()->timeout(120)->post($endpoint, $payload);
                    }
                }

                if (!$response->successful()) {
                    $errMsg = $response->json('error.message', $response->body());
                    $lastError = $errMsg;
                    Log::warning("Gemini model {$modelName} failed: {$errMsg}, trying next fallback model...");
                    continue;
                }

                $parts = $response->json('candidates.0.content.parts', []);
                if (empty($parts)) {
                    continue;
                }

                $data = null;
                foreach ($parts as $part) {
                    $text = $part['text'] ?? '';
                    if (empty($text)) {
                        continue;
                    }
                    $text = $this->sanitizeUtf8($text);

                    // 1. Try direct JSON decode
                    $clean = preg_replace('/^```(?:json)?\s*|\s*```$/m', '', trim($text));
                    $decoded = json_decode($clean, true);
                    if (is_array($decoded) && (isset($decoded['organisation']) || isset($decoded['campuses']) || isset($decoded['courses']) || isset($decoded['departments']))) {
                        $data = $decoded;
                        break;
                    }

                    // 2. Substring between first { and last }
                    $firstBrace = mb_strpos($text, '{', 0, 'UTF-8');
                    $lastBrace = mb_strrpos($text, '}', 0, 'UTF-8');
                    if ($firstBrace !== false && $lastBrace !== false && $lastBrace > $firstBrace) {
                        $candidate = mb_substr($text, $firstBrace, $lastBrace - $firstBrace + 1, 'UTF-8');
                        $decoded = json_decode($candidate, true);
                        if (is_array($decoded) && (isset($decoded['organisation']) || isset($decoded['campuses']) || isset($decoded['courses']) || isset($decoded['departments']))) {
                            $data = $decoded;
                            break;
                        }
                    }
                }

                if (is_array($data) && (isset($data['organisation']) || isset($data['campuses']) || isset($data['courses']) || isset($data['departments']))) {
                    return $this->normalizeExtractedPayload($data);
                }

            } catch (\Exception $e) {
                $lastError = $e->getMessage();
                Log::warning("Gemini model {$modelName} exception: {$lastError}, trying next fallback model...");
            }
        }

        throw new \Exception('Gemini API extraction failed: ' . ($lastError ?? 'Could not parse response from available AI models.'));
    }

    /** The website's readable text (with the JavaScript-site reader), for commands built outside this service. */
    public function readWebsite(string $url, string $mode = 'organisation'): string
    {
        return $this->fetchUrlContent($url, $mode, true);
    }

    /**
     * Runs any command whose answer is a JSON object holding at least one of $keys (e.g. Quality records by AI), on the chosen
     * engine: Claude (web search when $searchGoogle) or Gemini with its fallback models (Google Search grounding).
     */
    public function runJsonCommand(string $prompt, array $keys, bool $searchGoogle = true, ?int $maxSearches = null, ?array $fetchDomains = null): array
    {
        $this->assertConfigured();
        $prompt = $this->sanitizeUtf8($prompt);

        if ($this->engine === 'claude') {
            $data = $this->decodeExtractionJson($this->sanitizeUtf8(app(ClaudeExtractionService::class)->run($prompt, $searchGoogle, $maxSearches, $fetchDomains)), $keys);
            if ($data === null) throw new \Exception('Claude replied, but not with the expected JSON. Please try again.');
            return $data;
        }

        $lastError = null;
        $models = array_values(array_filter(array_unique([$this->model, 'gemini-3.6-flash', 'gemini-3.7-flash', 'gemini-3.1-flash-lite'])));
        foreach ($models as $modelName) {
            $payload = [
                'contents' => [['role' => 'user', 'parts' => [['text' => $prompt]]]],
                'generationConfig' => ['temperature' => 0.1, 'maxOutputTokens' => 32768, 'thinkingConfig' => ['thinkingBudget' => 0]],
            ];
            // Google Search only when search is on; URL context opens the official pages named in the command (no searching)
            $payload['tools'] = array_values(array_filter([
                $searchGoogle ? ['google_search' => (object) []] : null,
                $fetchDomains ? ['url_context' => (object) []] : null,
            ]));
            if (!$payload['tools']) unset($payload['tools']);
            try {
                $response = Http::withoutVerifying()->timeout(120)->post("https://generativelanguage.googleapis.com/v1beta/models/{$modelName}:generateContent?key={$this->apiKey}", $payload);
                if (!$response->successful()) {
                    $lastError = $response->json('error.message', $response->body());
                    Log::warning("Gemini model {$modelName} failed: {$lastError}, trying next fallback model...");
                    continue;
                }
                $text = implode("\n", array_map(fn ($p) => $p['text'] ?? '', $response->json('candidates.0.content.parts', [])));
                $data = $this->decodeExtractionJson($this->sanitizeUtf8($text), $keys);
                if ($data !== null) return $data;
                $lastError = 'The reply was not the expected JSON.';
            } catch (\Exception $e) {
                $lastError = $e->getMessage();
            }
        }
        throw new \Exception('Gemini API failed: ' . ($lastError ?? 'no usable reply.'));
    }

    /**
     * The JSON object in an AI reply (fenced or not, or between its first { and last }), when it has organisation /
     * campuses / courses / departments (or one of $keys when given); null otherwise.
     */
    protected function decodeExtractionJson(string $text, ?array $keys = null): ?array
    {
        $keys ??= ['organisation', 'campuses', 'courses', 'departments'];
        $ok = fn ($d) => is_array($d) && (bool) array_intersect($keys, array_keys($d));
        $clean = preg_replace('/^```(?:json)?\s*|\s*```$/m', '', trim($text));
        $decoded = json_decode($clean, true);
        if ($ok($decoded)) return $decoded;
        $first = mb_strpos($text, '{', 0, 'UTF-8');
        $last = mb_strrpos($text, '}', 0, 'UTF-8');
        if ($first !== false && $last !== false && $last > $first) {
            $decoded = json_decode(mb_substr($text, $first, $last - $first + 1, 'UTF-8'), true);
            if ($ok($decoded)) return $decoded;
        }
        return null;
    }

    /**
     * Sanitize string to guarantee valid UTF-8 encoding without malformed byte sequences
     */
    public function sanitizeUtf8(?string $text): string
    {
        if ($text === null || $text === '') {
            return '';
        }

        // 1. Check and convert encoding if needed
        if (!mb_check_encoding($text, 'UTF-8')) {
            $encoding = mb_detect_encoding($text, ['UTF-8', 'ISO-8859-1', 'Windows-1252', 'ASCII', 'UTF-16', 'UTF-32'], true) ?: 'ISO-8859-1';
            $text = mb_convert_encoding($text, 'UTF-8', $encoding);
        }

        // 2. Remove/replace any broken multi-byte sequences using iconv
        if (function_exists('iconv')) {
            $cleaned = @iconv('UTF-8', 'UTF-8//IGNORE', $text);
            if ($cleaned !== false) {
                $text = $cleaned;
            }
        }

        // 3. Clean invalid control chars while preserving valid UTF-8
        $sanitized = preg_replace('/[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]/u', '', $text);
        return $sanitized !== null ? $sanitized : mb_convert_encoding($text, 'UTF-8', 'UTF-8');
    }

    /**
     * Recursively sanitize all strings in an array to valid UTF-8
     */
    public function sanitizeUtf8Recursive($data)
    {
        if (is_string($data)) {
            return $this->sanitizeUtf8($data);
        }
        if (is_array($data)) {
            $cleaned = [];
            foreach ($data as $key => $val) {
                $cleanKey = is_string($key) ? $this->sanitizeUtf8($key) : $key;
                $cleaned[$cleanKey] = $this->sanitizeUtf8Recursive($val);
            }
            return $cleaned;
        }
        return $data;
    }

    /**
     * Normalize and sanitize extracted payload keys
     */
    /**
     * Cleans the AI's year-wise NIRF list ({year, category, rank, band}) and fills the two single-number NIRF fields from it
     * when the AI left them empty or wrote text such as "101-150" (those columns hold whole numbers only).
     */
    /** Old organisation columns replaced by the Rankings & Accreditation records: never asked for or saved any more. */
    public const RETIRED_QUALITY_COLUMNS = ['ugc_recognized', 'ugc_approval_number', 'aicte_approved', 'naac_accredited', 'naac_grade',
        'nirf_rank_overall', 'nirf_rank_category', 'international_accreditations', 'statutory_approvals'];

    protected function normalizeNirfRankings(array &$org): void
    {
        $rows = [];
        foreach ((array) ($org['nirf_rankings'] ?? []) as $r) {
            if (!is_array($r)) continue;
            $year = (int) preg_replace('/\D/', '', substr((string) ($r['year'] ?? ''), 0, 4));
            $category = trim((string) ($r['category'] ?? ''));
            if ($year < 2016 || $year > (int) date('Y') + 1 || $category === '') continue;   // NIRF started in 2016
            $rank = is_numeric($r['rank'] ?? null) && (int) $r['rank'] > 0 ? (int) $r['rank'] : null;
            $band = null;
            if (preg_match('/(\d+)\s*[-–]\s*(\d+)/', (string) ($r['band'] ?? ($rank ? '' : ($r['rank'] ?? ''))), $m) && (int) $m[2] >= (int) $m[1]) {
                $band = $m[1] . '-' . $m[2];
            }
            if (!$rank && !$band) continue;
            $rows[$year . '|' . strtolower($category)] = ['year' => $year, 'category' => $category, 'rank' => $rank, 'band' => $rank ? null : $band];
        }
        $rows = array_values($rows);
        usort($rows, fn ($a, $b) => [$b['year'], $a['category'] === 'Overall' ? 0 : 1, $a['category']] <=> [$a['year'], $b['category'] === 'Overall' ? 0 : 1, $b['category']]);
        $org['nirf_rankings'] = $rows;

        // the old single-value columns are no longer filled: rankings, NAAC and approvals live in the Rankings & Accreditation records
        foreach (self::RETIRED_QUALITY_COLUMNS as $old) unset($org[$old]);
    }

    protected function normalizeExtractedPayload(array $data): array
    {
        $data = $this->sanitizeUtf8Recursive($data);

        if (!isset($data['organisation']) || !is_array($data['organisation'])) {
            $data['organisation'] = [];
        }
        if (!isset($data['campuses']) || !is_array($data['campuses'])) {
            $data['campuses'] = [];
        }
        if (!isset($data['departments']) || !is_array($data['departments'])) {
            $data['departments'] = [];
        }
        if (!isset($data['courses']) || !is_array($data['courses'])) {
            $data['courses'] = [];
        }

        // Normalize Organisation
        if (!empty($data['organisation'])) {
            $org = &$data['organisation'];

            // Normalize university_type
            $rawUniType = strtolower((string)($org['university_type'] ?? ''));
            if (str_contains($rawUniType, 'national importance')) {
                $org['university_type'] = 'Institution of National Importance (Autonomous)';
            } elseif (str_contains($rawUniType, 'deemed')) {
                $org['university_type'] = 'Deemed';
            } elseif (str_contains($rawUniType, 'central')) {
                $org['university_type'] = 'Central';
            } elseif (str_contains($rawUniType, 'state')) {
                $org['university_type'] = 'State';
            } elseif (str_contains($rawUniType, 'international')) {
                $org['university_type'] = 'International';
            } elseif (str_contains($rawUniType, 'privat')) {
                $org['university_type'] = 'Private';
            }

            // "Is Top Institution" is set by the team, never by the AI
            if (array_key_exists('is_top', $org)) {
                $org['is_top'] = false;
            }

            $this->normalizeNirfRankings($org);

            // Normalize ownership_type
            $rawOwnership = strtolower((string)($org['ownership_type'] ?? ''));
            if (str_contains($rawOwnership, 'gov') || str_contains($rawOwnership, 'public') || str_contains($rawOwnership, 'state')) {
                $org['ownership_type'] = 'Government';
            } elseif (str_contains($rawOwnership, 'trust') || str_contains($rawOwnership, 'society')) {
                $org['ownership_type'] = 'Trust';
            } elseif (str_contains($rawOwnership, 'minority')) {
                $org['ownership_type'] = 'Minority';
            } elseif (str_contains($rawOwnership, 'privat')) {
                $org['ownership_type'] = 'Private';
            }

            // Normalize university_category
            $rawCat = strtolower((string)($org['university_category'] ?? ''));
            if ((str_contains($rawCat, 'teach') && str_contains($rawCat, 'research')) || str_contains($rawCat, '+') || str_contains($rawCat, '&') || str_contains($rawCat, 'both')) {
                $org['university_category'] = 'Teaching + Research';
            } elseif (str_contains($rawCat, 'research')) {
                $org['university_category'] = 'Research';
            } elseif (str_contains($rawCat, 'teach')) {
                $org['university_category'] = 'Teaching';
            } else {
                if (!empty($org['nirf_rankings'])) {
                    $org['university_category'] = 'Teaching + Research';
                }
            }

            // Normalize levels_offered
            if (!empty($org['levels_offered'])) {
                $rawLevels = is_array($org['levels_offered']) ? $org['levels_offered'] : explode(',', (string)$org['levels_offered']);
                $normalizedLevels = [];
                foreach ($rawLevels as $lvl) {
                    $lvlLower = strtolower(trim((string)$lvl));
                    if (str_contains($lvlLower, 'undergrad') || str_contains($lvlLower, 'bachelor') || $lvlLower === 'ug' || (str_contains($lvlLower, 'graduate') && !str_contains($lvlLower, 'post'))) {
                        $normalizedLevels[] = 'UG';
                    } elseif (str_contains($lvlLower, 'postgrad') || str_contains($lvlLower, 'master') || $lvlLower === 'pg') {
                        $normalizedLevels[] = 'PG';
                    } elseif (str_contains($lvlLower, 'phd') || str_contains($lvlLower, 'ph.d') || str_contains($lvlLower, 'doc') || str_contains($lvlLower, 'research')) {
                        $normalizedLevels[] = 'Doctoral';
                    } elseif (str_contains($lvlLower, 'diploma') || str_contains($lvlLower, 'polytechnic') || str_contains($lvlLower, 'cert')) {
                        $normalizedLevels[] = 'Diploma';
                    }
                }
                $org['levels_offered'] = array_values(array_unique($normalizedLevels));
            }

            // Ensure canonical_url is always blank and claimed_by_organization is always unchecked
            $org['canonical_url'] = '';
            $org['claimed_by_organization'] = false;
            if (isset($org['claimed_by_authority'])) {
                $org['claimed_by_authority'] = false;
            }

            // Ensure reviews and ratings are not autofilled by AI, and left blank
            $org['average_rating'] = null;
            $org['total_reviews'] = null;
            $org['public_trust_rating'] = null;
            $org['reviews'] = [];
            unset($org['rating']);
            if (isset($org['third_party_ratings'])) {
                $org['third_party_ratings'] = null;
            }
            if (isset($org['app_details']) && is_array($org['app_details'])) {
                $org['app_details']['android_rating'] = '';
                $org['app_details']['ios_rating'] = '';
            }

            unset($org);
        }

        // 1. Normalize & Deduplicate Campuses
        $dedupedCampuses = [];
        foreach ($data['campuses'] as $c) {
            if (!is_array($c)) continue;
            // Reviews and ratings are not autofilled by AI, leave blank
            $c['reviews'] = [];
            $c['rating'] = null;
            $c['average_rating'] = null;
            $c['total_reviews'] = null;
            // Practically every campus today has CCTV: always on (the admin can still untick it before saving)
            $c['cctv_coverage'] = true;
            if (empty($c['campus_name']) && !empty($c['name'])) {
                $c['campus_name'] = $c['name'];
            }
            if (empty($c['full_address']) && !empty($c['address'])) {
                $c['full_address'] = $c['address'];
            }
            $rawCampus = strtolower($c['campus_name']);
            $isMain = str_contains($rawCampus, 'main') || strtolower($c['campus_type'] ?? '') === 'main';
            if ($isMain) {
                $normName = 'main';
            } else {
                $normName = strtolower(trim(preg_replace('/\b(campus|branch|location|centre|center|the|university|college|school)\b/i', '', $c['campus_name'])));
                $normName = preg_replace('/[^a-z0-9]/', '', $normName);
            }
            $normCity = strtolower(trim($c['city'] ?? ''));
            $key = ($normName !== '' ? $normName : 'campus') . '_' . $normCity;

            if (!isset($dedupedCampuses[$key])) {
                $dedupedCampuses[$key] = $c;
            } else {
                // Merge richer fields
                foreach ($c as $k => $val) {
                    if (!empty($val) && empty($dedupedCampuses[$key][$k])) {
                        $dedupedCampuses[$key][$k] = $val;
                    }
                }
            }
        }
        $masterFacilityNames = $this->getMasterFacilityNames();
        foreach ($dedupedCampuses as &$campusItem) {
            $campusItem['facilities'] = $this->enrichAndNormalizeCampusFacilities($campusItem, $masterFacilityNames);
        }
        unset($campusItem);

        $data['campuses'] = array_values($dedupedCampuses);

        // 2. Normalize & Deduplicate Departments
        $dedupedDepts = [];
        foreach ($data['departments'] as $d) {
            if (!is_array($d)) continue;
            if (empty($d['department_name']) && !empty($d['name'])) {
                $d['department_name'] = $d['name'];
            }
            if (empty($d['about_department'])) {
                $d['about_department'] = $d['description'] ?? $d['overview'] ?? $d['about'] ?? '';
            }
            if (empty($d['department_name'])) continue;

            $rawName = $d['department_name'];
            $normName = strtolower(trim($rawName));
            $normName = preg_replace('/\b(department of|dept of|school of|faculty of|centre for|center for|division of|department|dept|school|faculty|centre|center|division)\b/i', '', $normName);
            $normName = preg_replace('/[^a-z0-9]/', '', $normName);
            if (empty($normName)) {
                $normName = strtolower(preg_replace('/[^a-z0-9]/', '', $rawName));
            }

            if (!isset($dedupedDepts[$normName])) {
                $dedupedDepts[$normName] = $d;
            } else {
                // Merge richer fields into existing
                $existing = &$dedupedDepts[$normName];
                if (strlen($d['department_name']) > strlen($existing['department_name'])) {
                    $existing['department_name'] = $d['department_name'];
                }
                if (empty($existing['about_department']) || (strlen($d['about_department'] ?? '') > strlen($existing['about_department']))) {
                    $existing['about_department'] = $d['about_department'] ?? $existing['about_department'];
                }
                if (empty($existing['faculty_count']) && !empty($d['faculty_count'])) {
                    $existing['faculty_count'] = $d['faculty_count'];
                }
                if (empty($existing['department_code']) && !empty($d['department_code'])) {
                    $existing['department_code'] = $d['department_code'];
                }
                if (empty($existing['discipline_area']) && !empty($d['discipline_area'])) {
                    $existing['discipline_area'] = $d['discipline_area'];
                }
                if (!empty($d['specializations_supported'])) {
                    $existing['specializations_supported'] = array_values(array_unique(array_merge(
                        (array)($existing['specializations_supported'] ?? []),
                        (array)$d['specializations_supported']
                    )));
                }
                if (!empty($d['education_levels_supported'])) {
                    $existing['education_levels_supported'] = array_values(array_unique(array_merge(
                        (array)($existing['education_levels_supported'] ?? []),
                        (array)$d['education_levels_supported']
                    )));
                }
                // any other field (HOD, emails, labs, research counts...) the first copy left empty
                foreach ($d as $k => $v) {
                    if (($existing[$k] ?? null) === null || ($existing[$k] ?? null) === '' || ($existing[$k] ?? null) === []) {
                        if ($v !== null && $v !== '' && $v !== []) $existing[$k] = $v;
                    }
                }
                unset($existing);
            }
        }
        $data['departments'] = array_values($dedupedDepts);

        // 3. Normalize & Deduplicate Courses
        $dedupedCourses = [];
        foreach ($data['courses'] as $cr) {
            if (!is_array($cr)) continue;
            if (empty($cr['course_name'])) {
                $cr['course_name'] = $cr['name'] ?? $cr['academic_unit_name'] ?? $cr['program_name'] ?? $cr['title'] ?? 'Course';
            }
            if (empty($cr['overview'])) {
                $cr['overview'] = $cr['description'] ?? $cr['about_course'] ?? $cr['course_overview'] ?? '';
            }
            if (empty($cr['fees'])) {
                $cr['fees'] = $cr['fee_per_year'] ?? $cr['annual_fee'] ?? $cr['annual_fees'] ?? '';
            }
            if (empty($cr['total_fees'])) {
                $cr['total_fees'] = $cr['total_fee'] ?? $cr['course_fee'] ?? '';
            }
            if (empty($cr['entrance_exams'])) {
                $cr['entrance_exams'] = $cr['exams'] ?? $cr['entrance_exam'] ?? $cr['accepted_exams'] ?? '';
            }
            if (empty($cr['placement_details'])) {
                $cr['placement_details'] = $cr['placements'] ?? $cr['career_prospects'] ?? '';
            }

            $rawName = $cr['course_name'];
            $norm = strtolower(trim($rawName));
            $norm = preg_replace('/\b(b\.?tech|b\.?e\.?|bachelor of engineering)\b/i', 'bachelor of technology', $norm);
            $norm = preg_replace('/\b(m\.?tech|m\.?e\.?|master of engineering)\b/i', 'master of technology', $norm);
            $norm = preg_replace('/\b(b\.?sc|bsc)\b/i', 'bachelor of science', $norm);
            $norm = preg_replace('/\b(m\.?sc|msc)\b/i', 'master of science', $norm);
            $norm = preg_replace('/\b(bba)\b/i', 'bachelor of business administration', $norm);
            $norm = preg_replace('/\b(mba)\b/i', 'master of business administration', $norm);
            $norm = preg_replace('/\b(bca)\b/i', 'bachelor of computer applications', $norm);
            $norm = preg_replace('/\b(mca)\b/i', 'master of computer applications', $norm);
            $norm = preg_replace('/\b(b\.?com|bcom)\b/i', 'bachelor of commerce', $norm);
            $norm = preg_replace('/\b(m\.?com|mcom)\b/i', 'master of commerce', $norm);
            $norm = preg_replace('/\b(b\.?pharm|bpharm)\b/i', 'bachelor of pharmacy', $norm);
            $norm = preg_replace('/\b(m\.?pharm|mpharm)\b/i', 'master of pharmacy', $norm);
            $norm = preg_replace('/\b(b\.?a\.?|ba)\b/i', 'bachelor of arts', $norm);
            $norm = preg_replace('/\b(m\.?a\.?|ma)\b/i', 'master of arts', $norm);
            $norm = preg_replace('/\b(ph\.?d\.?|phd)\b/i', 'doctor of philosophy', $norm);
            $norm = preg_replace('/\b(cse|computer science & engineering|computer science and engineering)\b/i', 'computer science engineering', $norm);
            $norm = preg_replace('/\b(ece|electronics & communication engineering)\b/i', 'electronics communication engineering', $norm);
            $norm = preg_replace('/\b(me|mechanical engineering)\b/i', 'mechanical engineering', $norm);
            $norm = preg_replace('/\b(ce|civil engineering)\b/i', 'civil engineering', $norm);
            $norm = preg_replace('/\b(ai & ml|ai\/ml|artificial intelligence and machine learning)\b/i', 'artificial intelligence machine learning', $norm);
            $norm = preg_replace('/\b(in|of|and|&|the|for|with|a|an|program|course|degree|honors|hons)\b/i', '', $norm);
            $norm = preg_replace('/[^a-z0-9]/', '', $norm);

            $spec = strtolower(trim($cr['specialization'] ?? ''));
            $specNorm = preg_replace('/[^a-z0-9]/', '', $spec);

            $level = strtolower(trim($cr['program_level'] ?? ''));
            $campus = strtolower(trim($cr['campus_name'] ?? ''));
            $dept = strtolower(trim($cr['department_name'] ?? ''));

            $key = ($norm !== '' ? $norm : 'course') . '__' . ($specNorm !== '' ? $specNorm : 'none') . '__' . $level . '__' . $campus . '__' . $dept;

            if (!isset($dedupedCourses[$key])) {
                $dedupedCourses[$key] = $cr;
            } else {
                $existing = &$dedupedCourses[$key];
                if (strlen($cr['course_name']) > strlen($existing['course_name'])) {
                    $existing['course_name'] = $cr['course_name'];
                }
                foreach (['fees', 'total_fees', 'admission_fee', 'annual_fee_range', 'entrance_exams', 'eligibility', 'admission_process', 'placement_details', 'overview', 'roi', 'duration', 'mode', 'stream', 'discipline', 'specialization'] as $field) {
                    if (!empty($cr[$field]) && (empty($existing[$field]) || strlen((string)$cr[$field]) > strlen((string)$existing[$field]))) {
                        $existing[$field] = $cr[$field];
                    }
                }
                unset($existing);
            }
        }
        foreach ($dedupedCourses as &$cItem) {
            $cItem['rating'] = null;
        }
        unset($cItem);
        $data['courses'] = array_values($dedupedCourses);

        return $data;
    }

    public function getBrowserHeaders(): array
    {
        return [
            'User-Agent' => 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/122.0.0.0 Safari/537.36',
            'Accept' => 'text/html,application/xhtml+xml,application/xml;q=0.9,image/avif,image/webp,image/apng,*/*;q=0.8',
            'Accept-Language' => 'en-US,en;q=0.9',
            'Accept-Encoding' => 'gzip, deflate',
            'Cache-Control' => 'no-cache',
            'Pragma' => 'no-cache',
            'Sec-Ch-Ua' => '"Chromium";v="122", "Not(A:Brand";v="24", "Google Chrome";v="122"',
            'Sec-Ch-Ua-Mobile' => '?0',
            'Sec-Ch-Ua-Platform' => '"Windows"',
            'Sec-Fetch-Dest' => 'document',
            'Sec-Fetch-Mode' => 'navigate',
            'Sec-Fetch-Site' => 'none',
            'Sec-Fetch-User' => '?1',
            'Upgrade-Insecure-Requests' => '1',
        ];
    }

    /**
     * Retrieve live database taxonomy knowledge (Disciplines, Streams, Program Levels, Sample Depts & Courses)
     */
    public function getDatabaseTaxonomyKnowledge(): array
    {
        try {
            $disciplines = \App\Models\Discipline::where('status', true)->pluck('title')->toArray();
            $streams = \App\Models\StreamOffered::where('status', true)->pluck('title')->toArray();
            $programLevels = \App\Models\ProgramLevel::where('status', true)->pluck('title')->toArray();
            $sampleDepts = \App\Models\Department::select('department_name')->distinct()->limit(60)->pluck('department_name')->toArray();
            
            return [
                'disciplines' => !empty($disciplines) ? $disciplines : [],
                'streams' => !empty($streams) ? $streams : [],
                'program_levels' => !empty($programLevels) ? $programLevels : [],
                'sample_departments' => !empty($sampleDepts) ? $sampleDepts : [],
            ];
        } catch (\Exception $e) {
            return [
                'disciplines' => [],
                'streams' => [],
                'program_levels' => [],
                'sample_departments' => [],
            ];
        }
    }

    /**
     * Prompt for the AI updater. Only the fields in $allowedFields may be returned; they arrive already filtered by OrganisationFieldPolicy
     * (a real column, on the edit form staff use, ticked for this organisation type).
     * Restored: this method was removed in commit 5f7cda49 while extractScopedUpdates() still called it, which broke "Fetch updates".
     */
    protected function buildScopedUpdatePrompt(
        string $url,
        string $content,
        string $orgTypeTitle,
        array $allowedFields,
        array $currentData
    ): string {
        $allowedJson = json_encode($allowedFields, JSON_PRETTY_PRINT);
        $currentJson = json_encode($currentData, JSON_PRETTY_PRINT);

        return <<<PROMPT
You are an expert institutional research and verification AI agent.
You are tasked with reviewing and fetching UPDATES for an existing educational institution.

INSTITUTION URL: {$url}
ORGANISATION TYPE: {$orgTypeTitle}

RAW WEBSITE / SEARCH CONTENT:
{$content}

CURRENT DATABASE RECORD (OLD DATA):
{$currentJson}

ALLOWED FIELDS FOR UPDATE:
Only the following fields are enabled by the admin for checking and updating:
{$allowedJson}

CRITICAL RULES:
1. ONLY return data for the keys explicitly listed in "ALLOWED FIELDS". Do NOT invent or include other field keys.
2. For every allowed field:
   - Search the website and Google Search Grounding to find the latest and most accurate current values.
   - If a field is already accurate in the database, keep the current value.
   - If there is a newer, updated, or previously missing value (e.g. new HOD, new NAAC grade, contact phone, website, accreditation), provide the NEW accurate value.
3. For departments, campuses, and courses:
   - For existing departments/campuses/courses provided in CURRENT DATABASE RECORD, provide their updated fields matching the allowed keys.
   - You may also include newly detected departments, campuses, or courses if verified on the official website.
4. Output MUST be ONLY valid JSON matching this structure:
{
  "organisation": {
    /* ONLY allowed organisation keys */
  },
  "campuses": [
    {
      "name": "...",
      /* ONLY allowed campus keys */
    }
  ],
  "departments": [
    {
      "name": "...",
      /* ONLY allowed department keys */
    }
  ],
  "courses": [
    {
      "academic_unit_name": "...",
      /* ONLY allowed course keys */
    }
  ]
}
PROMPT;
    }

    /**
     * Fetch and clean text, meta images, structured academic navigation, and deep-crawl relevant linked sub-pages without restrictive limits
     */
    /**
     * Many new college websites are built with JavaScript: the server sends an almost empty page and the browser then loads the
     * real text from the site's own data addresses (e.g. nitj.ac.in loads /api/administration/get/all). A plain download sees
     * none of it. When the page has almost no readable text, this reads the site's scripts, finds the data addresses they
     * call, reads those (same site only) and returns their text, plus a note telling the AI the site is JavaScript-built.
     */
    /** Script files already downloaded during this request (a department site's 2 MB script is read once, not per department). */
    protected static array $siteScriptCache = [];

    /** Department / school / centre links found in a JavaScript site's menu data or script: [name => url]. Filled by readJavaScriptSiteData. */
    public array $jsAcademicLinks = [];

    /** The menu group of each of those links: [name => "Departments" | "Centers" | ...]. */
    public array $jsAcademicGroups = [];

    /**
     * $compact: only this page's own unit's key data files (HOD, faculty with count, description, programmes, labs), short;
     * used to read every department of a JavaScript department site in one go.
     */
    public function readJavaScriptSiteData(string $html, string $pageUrl, bool $compact = false): string
    {
        try {
            $visible = trim(preg_replace('/\s+/', ' ', strip_tags(preg_replace(['/<script\b[^>]*>.*?<\/script>/is', '/<style\b[^>]*>.*?<\/style>/is', '/<noscript\b[^>]*>.*?<\/noscript>/is'], ' ', $html))));
            if (mb_strlen($visible) > 1500 || stripos($html, '<script') === false) return '';

            $p = parse_url($pageUrl);
            if (empty($p['host'])) return '';
            $origin = ($p['scheme'] ?? 'https') . '://' . $p['host'];
            $site = preg_replace('/^www\./i', '', strtolower($p['host']));
            $abs = function (string $u) use ($origin, $pageUrl): ?string {
                $u = trim(html_entity_decode($u));
                if ($u === '' || str_starts_with($u, 'data:') || str_starts_with($u, 'javascript:')) return null;
                if (str_starts_with($u, '//')) return 'https:' . $u;
                if (preg_match('#^https?://#i', $u)) return $u;
                if (str_starts_with($u, '/')) return $origin . $u;
                $dir = preg_replace('#/[^/]*$#', '/', parse_url($pageUrl, PHP_URL_PATH) ?: '/');
                return $origin . $dir . preg_replace('#^\./#', '', $u);
            };
            // the same institution: its own host, or any address under the same registered domain (departments.nitj.ac.in
            // keeps its data on nitj.ac.in and v1.nitj.ac.in)
            $root = self::rootDomain($site);
            $sameSite = function (string $u) use ($site, $root): bool {
                $h = preg_replace('/^www\./', '', strtolower((string) parse_url($u, PHP_URL_HOST)));
                return $h === $site || str_ends_with($h, '.' . $site) || $h === $root || str_ends_with($h, '.' . $root);
            };

            // 1. the site's own scripts: inline ones and same-site script files
            preg_match_all('/<script\b[^>]*>(.*?)<\/script>/is', $html, $inline);
            $code = implode("\n", $inline[1] ?? []);
            preg_match_all('/<script\b[^>]*\bsrc\s*=\s*["\']([^"\']+)["\']/i', $html, $src);
            $files = [];
            foreach ($src[1] ?? [] as $s) {
                $u = $abs($s);
                if ($u && $sameSite($u) && !preg_match('/(jquery|bootstrap|popper|analytics|gtag|recaptcha|\.min\.js)/i', $u)) $files[$u] = true;
            }
            $files = array_slice(array_keys($files), 0, 8);
            $missing = array_values(array_filter($files, fn ($f) => !array_key_exists($f, self::$siteScriptCache)));
            if ($missing) {
                $headers = $this->getBrowserHeaders();
                $res = Http::pool(fn ($pool) => array_map(fn ($f) => $pool->as($f)->withoutVerifying()->timeout(15)->withHeaders($headers)->get($f), $missing));
                foreach ($missing as $f) {
                    $r = $res[$f] ?? null;
                    self::$siteScriptCache[$f] = $r instanceof \Illuminate\Http\Client\Response && $r->successful() ? substr($r->body(), 0, 3000000) : '';
                }
            }
            foreach ($files as $f) $code .= "\n" . (self::$siteScriptCache[$f] ?? '');

            // the site's own list of departments / schools / centres written in its script, e.g. departments:{it:"Information
            // Technology",cse:"Computer Science and Engineering",...}; on a /dept/bt/... page each one's page is /dept/{code}/Home
            $segments0 = array_values(array_filter(explode('/', (string) parse_url($pageUrl, PHP_URL_PATH)), 'strlen'));
            if (preg_match('/\b(departments|depts|schools|centres|centers|faculties)\s*:\s*\{((?:\s*["\']?[\w-]{1,12}["\']?\s*:\s*"[^"]{3,90}"\s*,?){4,80})\}/i', $code, $dm)
                && count($segments0) >= 2) {
                preg_match_all('/["\']?([\w-]{1,12})["\']?\s*:\s*"([^"]{3,90})"/', $dm[2], $pairs, PREG_SET_ORDER);
                foreach ($pairs as [, $codeName, $label]) {
                    $this->jsAcademicLinks[$label] = $origin . '/' . $segments0[0] . '/' . $codeName . '/Home';
                }
            }

            // 2. the data addresses those scripts call: fetch('/api/news'), fetch(`${baseURL}/club/get/all`), axios.get(...), $.getJSON(...)
            preg_match_all('/\b(?:base_?url|api_?url|api_?base|base_?api|server_?url)\s*[:=]\s*["\'`]([^"\'`\s]+)["\'`]/i', $code, $bm);
            $bases = array_values(array_unique($bm[1] ?? []));
            preg_match_all('/(?:\bfetch|\baxios(?:\.get)?|\$\.(?:get|getJSON|ajax))\(\s*["\'`]([^"\'`]+)["\'`]/i', $code, $em);
            $endpoints = [];
            foreach ($em[1] ?? [] as $e) {
                if (preg_match('/^\$\{[^}]+\}/', $e)) {
                    if (!$bases) continue;
                    $e = preg_replace('/^\$\{[^}]+\}/', rtrim($bases[0], '/'), $e);
                }
                if (str_contains($e, '${') || preg_match('/\.(png|jpe?g|gif|svg|webp|css|pdf|mp4|woff2?)(\?|$)/i', $e)) continue;
                $u = $abs($e);
                if ($u && $sameSite($u)) $endpoints[$u] = true;
            }
            // 2b. React / Vue builds call their own helper with a path built from the page address, e.g.
            //     u("/dept/".concat(code, "/messageofHOD")) with SERVER_URL "https://nitj.ac.in/api" on /dept/bt/... pages.
            //     The part after "dept" in the page address ("bt") fills the gap; the path goes after the data base address.
            $segments = array_values(array_filter(explode('/', (string) parse_url($pageUrl, PHP_URL_PATH)), 'strlen'));
            $paths = [];
            $ownUnits = [];
            preg_match_all('/\b[\w$]{1,40}\(\s*(["\'])(\/[\w\-\/]*)\1\.concat\(\s*[\w$.]+\s*,\s*(["\'])([\w\-\/]*)\3\s*\)/', $code, $tm, PREG_SET_ORDER);
            foreach ($tm as $t) {
                $before = array_values(array_filter(explode('/', $t[2]), 'strlen'));
                $i = $before ? array_search(end($before), $segments, true) : false;
                if ($i === false || !isset($segments[$i + 1])) continue;
                $unit = rtrim($t[2], '/') . '/' . $segments[$i + 1];
                $ownUnits[$unit] = true;
                $paths[$unit . $t[4]] = 0;          // the page's own unit first
            }
            preg_match_all('/\b[\w$]{1,40}\(\s*(["\'])(\/[\w\-]+\/[\w\-\/]+)\1\s*\)/', $code, $lm);
            foreach ($lm[2] ?? [] as $p) $paths[$p] ??= 1;
            $httpBases = array_values(array_filter($bases, fn ($b) => preg_match('#^https?://#i', $b) && $sameSite($b)));
            asort($paths);
            foreach (array_keys($paths) as $p) {
                if (preg_match('/(login|logout|forgot|password|signup|register|admin|upload|delete|update)/i', $p)) continue;
                foreach ($httpBases ?: [$origin] as $b) $endpoints[rtrim($b, '/') . $p] = true;
            }
            // most useful first: who runs it, facts and figures, campus; news, events and galleries last
            $endpoints = array_keys($endpoints);
            $ownUnits = array_keys($ownUnits ?? []);
            $isOwn = fn ($u) => (bool) array_filter($ownUnits, fn ($o) => stripos($u, $o . '/') !== false);
            $score = fn ($u) => ($isOwn($u) && !preg_match('/(news|event|gallery|image|photo|activity)/i', $u) ? -1 : 0)
                + (preg_match('/(navbar|menu|admin|director|about|infra|facilit|placement|stat|depart|program|course|hostel|campus|ranking|accredit|contact|fee|hod|head|faculty|description|lab|research|consultanc|programme)/i', $u) ? 0
                : (preg_match('/(news|event|testimonial|gallery|photo|image|tender|notice|blog|video|banner|slider|footer)/i', $u) ? 2 : 1));
            usort($endpoints, fn ($a, $b) => $score($a) <=> $score($b));
            $endpoints = array_slice($endpoints, 0, 16);
            if ($compact) {
                // one department of many: only its own key files (who heads it, its faculty, what it is, its programmes and labs)
                $endpoints = array_slice(array_values(array_filter($endpoints, fn ($u) => $isOwn($u)
                    && preg_match('/(hod|head|faculty|description|about|programme|program|lab|infra|contact)/i', $u))), 0, 6);
                if (!$endpoints) return '';
            }

            $note = "\n\n=== NOTE: THIS OFFICIAL WEBSITE IS BUILT WITH JAVASCRIPT ===\n"
                . "A plain download of {$pageUrl} contains almost no text (the browser loads it afterwards). "
                . ($endpoints ? "The blocks below were read from the website's OWN data files, so treat them as official content. " : "")
                . "For anything not found here, use web search: include searches limited to this site (e.g. \"site:{$site} infrastructure\"), "
                . "its other pages and PDFs, NIRF / NAAC / AISHE data, and reputable education portals.";
            if (!$endpoints) return $note;

            // 3. read them and turn the JSON into plain text
            $headers = ['Accept' => 'application/json, text/plain, */*'] + $this->getBrowserHeaders();
            $res = Http::pool(fn ($pool) => array_map(fn ($e) => $pool->as($e)->withoutVerifying()->timeout(12)->withHeaders($headers)->get($e), $endpoints));
            $out = '';
            $seen = [];
            $more = [];
            foreach ($endpoints as $e) {
                $r = $res[$e] ?? null;
                if (!($r instanceof \Illuminate\Http\Client\Response) || !$r->successful()) continue;
                $body = substr($r->body(), 0, 2000000);
                $json = json_decode($body, true);
                if (!is_array($json) || isset($seen[md5($body)])) continue;     // same file under two spellings (messageofHOD / messageOfHOD)
                $seen[md5($body)] = true;
                // menu data listing the departments / schools / centres with their pages
                if (!$compact) $this->collectAcademicLinks($json);
                if (mb_strlen($out) > ($compact ? 2200 : 14000)) { $more[] = $e; continue; }
                // how many entries the file lists (e.g. the faculty members of a department)
                $list = array_is_list($json) ? $json : (count($json) === 1 && is_array(reset($json)) && array_is_list(reset($json)) ? reset($json) : null);
                $count = $list !== null && count($list) > 1 ? ' (' . count($list) . ' entries)' : '';
                $lines = [];
                $this->flattenSiteJson($json, $lines);
                $isFaculty = (bool) preg_match('/faculty/i', $e);
                $text = mb_substr(implode("\n", array_unique($lines)), 0, $compact ? ($isFaculty ? 250 : 900) : ($isOwn($e) ? 3500 : 1800), 'UTF-8');
                if (mb_strlen($text) < 20) continue;
                $out .= "\n--- data file {$e}{$count} ---\n" . $text;
            }
            if ($compact) return $this->sanitizeUtf8($out);
            if ($more) $out .= "\n--- more data files on this website (open them if a field is still missing) ---\n" . implode("\n", array_slice($more, 0, 10));
            return $note . ($out !== '' ? "\n" . $this->sanitizeUtf8($out) : '');
        } catch (\Throwable $e) {
            Log::info('JavaScript site reader skipped for ' . $pageUrl . ': ' . $e->getMessage());
            return '';
        }
    }

    /**
     * Each department's key official data, read from its own page when that page is JavaScript-built (HOD, faculty with count,
     * description, programmes). $names limits it to the departments the admin picked. Empty when the pages are ordinary HTML
     * (those are read by the normal sub-page crawl).
     */
    protected function readDepartmentPagesData(array $departments, array $names = []): string
    {
        try {
            $pick = array_filter(array_map(fn ($n) => strtolower(preg_replace('/\b(department|dept|of|and|&|the)\b|[^a-z0-9 ]/i', ' ', $n)), $names), fn ($n) => trim($n) !== '');
            $want = [];
            foreach ($departments as $name => $url) {
                if (!is_string($url) || !preg_match('#^https?://#i', $url)) continue;
                if ($pick) {
                    $n = strtolower($name);
                    $hit = false;
                    foreach ($pick as $p) {
                        $words = array_filter(preg_split('/\s+/', trim($p)), fn ($w) => strlen($w) > 2);
                        if ($words && !array_diff($words, preg_split('/[^a-z0-9]+/', $n))) { $hit = true; break; }
                        if (str_contains(str_replace(' ', '', $n), str_replace(' ', '', trim($p)))) { $hit = true; break; }
                    }
                    if (!$hit) continue;
                }
                $want[$name] = $url;
                if (count($want) >= 40) break;
            }
            if (!$want) return '';
            $headers = $this->getBrowserHeaders();
            $out = '';
            foreach (array_chunk($want, 10, true) as $chunk) {
                $res = Http::pool(fn ($pool) => array_map(fn ($u) => $pool->as($u)->withoutVerifying()->timeout(12)->withHeaders($headers)->get($u), array_values($chunk)));
                foreach ($chunk as $name => $url) {
                    $r = $res[$url] ?? null;
                    if (!($r instanceof \Illuminate\Http\Client\Response) || !$r->successful()) continue;
                    $data = $this->readJavaScriptSiteData($r->body(), $url, true);
                    if (trim($data) !== '') $out .= "\n--- {$name} ({$url}) ---" . $data . "\n";
                }
                if (mb_strlen($out) > 60000) break;
            }
            return $out !== '' ? "\n=== OFFICIAL DATA OF EACH DEPARTMENT (read from its own pages; use it for that department's fields) ===\n" . $out : '';
        } catch (\Throwable $e) {
            Log::info('Department pages not read: ' . $e->getMessage());
            return '';
        }
    }

    /**
     * Departments, schools and centres in a site's menu data: groups such as ["Departments", false, {name, link}, ...] or
     * {"title": "Departments", "children": [...]}, and any {name|title, link|url} whose address is a department / school /
     * centre page. Adds them to $this->jsAcademicLinks as [name => absolute url], and the menu group each sits in
     * ("Departments", "Centers"...) to $this->jsAcademicGroups as [name => group title].
     */
    protected function collectAcademicLinks($node, ?string $group = null, int $depth = 0): void
    {
        if (!is_array($node) || $depth > 8 || count($this->jsAcademicLinks) > 150) return;
        $groupWord = '/^\s*(academic\s+)?(departments?|schools?|faculties|centres?|centers?|institutes?|academic units)\s*$/i';
        // a group headed by its title: ["Departments", false, {...}, {...}] or {title: "Departments", items|children|links: [...]}
        $inGroup = $group !== null;
        $isGroup = $group;
        if (array_is_list($node) && isset($node[0]) && is_string($node[0]) && preg_match($groupWord, $node[0])) $isGroup = trim($node[0]);
        foreach (['title', 'name', 'heading', 'label'] as $k) {
            if (isset($node[$k]) && is_string($node[$k]) && preg_match($groupWord, $node[$k])) $isGroup = trim($node[$k]);
        }
        $name = null;
        foreach (['name', 'title', 'label', 'text'] as $k) if (isset($node[$k]) && is_string($node[$k])) { $name = trim($node[$k]); break; }
        $link = null;
        foreach (['link', 'url', 'href', 'path'] as $k) if (isset($node[$k]) && is_string($node[$k])) { $link = trim($node[$k]); break; }
        if ($name && $link && preg_match('#^https?://#i', $link) && !preg_match($groupWord, $name) && mb_strlen($name) <= 90
            && ($inGroup || preg_match('#/(dept|depts|department|departments|school|schools|centre|center|faculty|faculties)/#i', $link))) {
            $this->jsAcademicLinks[$name] ??= $link;
            if ($group !== null) $this->jsAcademicGroups[$name] ??= $group;
        }
        foreach ($node as $child) {
            if (is_array($child)) $this->collectAcademicLinks($child, $isGroup, $depth + 1);
        }
    }

    /** The registered domain of a host: departments.nitj.ac.in -> nitj.ac.in, www.vit.edu -> vit.edu. */
    public static function rootDomain(string $host): string
    {
        $labels = explode('.', preg_replace('/^www\./', '', strtolower(trim($host, '.'))));
        $n = count($labels);
        if ($n <= 2) return implode('.', $labels);
        // two-part endings such as ac.in, edu.in, co.in, gov.in, org.in, ac.uk, com.au
        $two = in_array($labels[$n - 2], ['ac', 'edu', 'co', 'gov', 'org', 'net', 'res', 'nic', 'com', 'gen', 'ind'], true) && strlen($labels[$n - 1]) === 2;
        return implode('.', array_slice($labels, $two ? -3 : -2));
    }

    /** Readable "label: value" lines from a website's JSON, without ids, timestamps, flags, images or links. */
    protected function flattenSiteJson($node, array &$lines, string $key = '', int $depth = 0): void
    {
        if ($depth > 6 || count($lines) > 400) return;
        if (is_array($node)) {
            $isList = array_is_list($node);
            foreach ($node as $k => $v) {
                if (!$isList && preg_match('/^(_id|id|__v|createdAt|updatedAt|created_at|updated_at|show|order|pin|status|slug|updateLogs|image|images|img|photo|icon|logo|thumbnail|file|password|token|email_verified_at)$/i', (string) $k)) continue;
                $this->flattenSiteJson($v, $lines, $isList ? $key : (string) $k, $depth + 1);
            }
            return;
        }
        if (!is_scalar($node) || is_bool($node)) return;
        $v = trim(preg_replace('/\s+/', ' ', strip_tags(html_entity_decode((string) $node))));
        if ($v === '' || mb_strlen($v) < 2 || preg_match('#^(https?://|/|[0-9a-f]{24}$)#i', $v) || preg_match('/^\d{4}-\d\d-\d\dT/', $v)) return;
        $lines[] = ($key !== '' ? $key . ': ' : '') . mb_substr($v, 0, 900, 'UTF-8');
    }

    protected function fetchUrlContent(
        string $url,
        string $mode = 'organisation',
        bool $autoCrawlSubPages = true,
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        array $targetNames = []
    ): string
    {
        @set_time_limit(300);
        @ini_set('max_execution_time', '300');

        try {
            $response = Http::withoutVerifying()
                ->timeout(15)
                ->withHeaders($this->getBrowserHeaders())
                ->get($url);

            if ($response->successful()) {
                $html = $response->body();
                
                // Extract image candidates before stripping tags
                $imgCandidates = $this->extractImageCandidatesFromHtml($html, $url);
                $imgMeta = "";
                if (!empty($imgCandidates['logo'])) {
                    $imgMeta .= "\n- Detected Official Logo Candidate URL: " . $imgCandidates['logo'];
                }
                if (!empty($imgCandidates['cover'])) {
                    $imgMeta .= "\n- Detected Campus Cover Image Candidate URL: " . $imgCandidates['cover'];
                }

                // Extract structured academic navigation (departments, schools, faculties, institutes, courses)
                $navData = $this->extractAcademicNavigationFromHtml($html, $url);

                // Remove scripts and styles for primary page
                $cleanHtml = preg_replace('/<script\b[^>]*>(.*?)<\/script>/is', '', $html);
                $cleanHtml = preg_replace('/<style\b[^>]*>(.*?)<\/style>/is', '', $cleanHtml);
                $cleanHtml = preg_replace('/<\/(div|p|tr|li|h[1-6]|table|section|article|header|footer|nav)>/i', "\n", $cleanHtml);
                $cleanHtml = preg_replace('/<(br|hr)\s*\/?>/i', "\n", $cleanHtml);
                $cleanHtml = preg_replace('/<\/(td|th)>/i', " \t ", $cleanHtml);
                $cleanText = strip_tags($cleanHtml);
                $cleanText = preg_replace('/[ \t]+/', ' ', $cleanText);
                $cleanText = preg_replace('/\n\s*\n+/', "\n", $cleanText);
                $cleanText = $this->sanitizeUtf8($cleanText);
                
                $result = "";
                if (!empty($imgMeta)) {
                    $result .= "PAGE ASSET CANDIDATES:{$imgMeta}\n\n";
                }
                $result .= "=== MAIN BODY TEXT CONTENT ===\n" . mb_substr(trim($cleanText), 0, 70000, 'UTF-8');
                // JavaScript-built sites send an almost empty page: read the data files the page loads instead
                $this->jsAcademicLinks = [];
                $this->jsAcademicGroups = [];
                $result .= $this->readJavaScriptSiteData($html, $url);
                // their menu data (or script) lists the departments / schools / centres: that is the official list
                foreach ($this->jsAcademicLinks as $jName => $jUrl) {
                    $navData['departments'] ??= [];
                    if (!isset($navData['departments'][$jName])) $navData['departments'][$jName] = $jUrl;
                }

                // Smart Automatic Linked Sub-page Crawler (Multi-batch parallel concurrent fetch with extended capacity)
                if ($autoCrawlSubPages) {
                    $subPageCandidates = $this->discoverRelevantInternalPages($html, $url, $mode, $targetCampus, $targetDepartment, $targetNames);
                    
                    if (!empty($subPageCandidates)) {
                        // In course mode, fetch up to 35 catalog and departmental subpages; department mode up to 25
                        $maxSubpages = ($mode === 'course') ? 35 : (($mode === 'department') ? 25 : 8);
                        $subPageCandidates = array_slice($subPageCandidates, 0, $maxSubpages);

                        $headers = $this->getBrowserHeaders();
                        
                        // Process in chunks of 10 to avoid socket exhaustion while maximizing throughput
                        $chunks = array_chunk($subPageCandidates, 10, true);
                        foreach ($chunks as $chunk) {
                            $responses = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($chunk, $headers) {
                                $requests = [];
                                foreach ($chunk as $idx => $candidate) {
                                    $requests[$idx] = $pool->as((string)$idx)
                                        ->withoutVerifying()
                                        ->timeout(12)
                                        ->withHeaders($headers)
                                        ->get($candidate['url']);
                                }
                                return $requests;
                            });

                            foreach ($chunk as $idx => $candidate) {
                                $res = $responses[(string)$idx] ?? null;
                                if ($res instanceof \Illuminate\Http\Client\Response && $res->successful()) {
                                    $subHtml = $res->body();

                                    // Extract academic navigation from each subpage (e.g. from School of Engineering, extract all engineering departments)
                                    $subNav = $this->extractAcademicNavigationFromHtml($subHtml, $candidate['url']);
                                    if (!empty($subNav['departments'])) {
                                        foreach ($subNav['departments'] as $dName => $dUrl) {
                                            if (!isset($navData['departments'][$dName])) {
                                                $navData['departments'][$dName] = $dUrl;
                                            }
                                        }
                                    }
                                    if (!empty($subNav['courses'])) {
                                        foreach ($subNav['courses'] as $cName => $cUrl) {
                                            if (!isset($navData['courses'][$cName])) {
                                                $navData['courses'][$cName] = $cUrl;
                                            }
                                        }
                                    }

                                    $subClean = preg_replace('/<script\b[^>]*>(.*?)<\/script>/is', '', $subHtml);
                                    $subClean = preg_replace('/<style\b[^>]*>(.*?)<\/style>/is', '', $subClean);
                                    $subClean = preg_replace('/<\/(div|p|tr|li|h[1-6]|table|section|article|header|footer|nav)>/i', "\n", $subClean);
                                    $subClean = strip_tags($subClean);
                                    $subClean = preg_replace('/\s+/', ' ', $subClean);
                                    $subClean = $this->sanitizeUtf8(trim($subClean));

                                    if (!empty($subClean)) {
                                        $result .= "\n\n=== AUTO-FETCHED INTERNAL LINKED PAGE: {$candidate['type']} - '{$candidate['title']}' (URL: {$candidate['url']}) ===\n" . mb_substr($subClean, 0, 15000, 'UTF-8');
                                    }
                                }
                            }
                        }
                    }
                }

                // Re-build structureMeta with all merged departments & academic units
                $structureMeta = "";
                if (!empty($navData['departments'])) {
                    $structureMeta .= "\n=== DETECTED OFFICIAL DEPARTMENTS, SCHOOLS & ACADEMIC UNITS ON WEBSITE (" . count($navData['departments']) . ") ===\n";
                    // the website's own menu groups ("Departments", "Centers"...), when its menu data names them
                    $groups = array_intersect_key($this->jsAcademicGroups, $navData['departments']);
                    if ($groups) {
                        $counts = array_count_values($groups);
                        $structureMeta .= "WEBSITE MENU GROUPS: " . implode(', ', array_map(fn ($g, $n) => "\"{$g}\" ({$n})", array_keys($counts), $counts)) . "\n";
                    }
                    $dIdx = 1;
                    foreach ($navData['departments'] as $dName => $dUrl) {
                        $structureMeta .= "{$dIdx}. {$dName} (URL: {$dUrl})" . (isset($groups[$dName]) ? " [menu group: {$groups[$dName]}]" : '') . "\n";
                        $dIdx++;
                    }
                    // department mode: each department's own official data (HOD, faculty count, description, programmes) when
                    // its pages are JavaScript-built, so every department is filled from its own pages, not guessed
                    if ($mode === 'department') {
                        $structureMeta .= $this->readDepartmentPagesData($navData['departments'], $targetNames);
                    }
                }
                if (!empty($navData['courses'])) {
                    $structureMeta .= "\n=== DETECTED OFFICIAL DEGREE COURSES & PROGRAMS ON WEBSITE (" . count($navData['courses']) . ") ===\n";
                    $cIdx = 1;
                    foreach ($navData['courses'] as $cName => $cUrl) {
                        $structureMeta .= "{$cIdx}. {$cName} (URL: {$cUrl})\n";
                        $cIdx++;
                    }
                }

                if (!empty($structureMeta)) {
                    $result = $structureMeta . "\n\n" . $result;
                }

                return $result;
            }
        } catch (\Exception $e) {
            Log::warning('Direct URL scrape failed, relying on Gemini search: ' . $e->getMessage());
        }

        return "Official Website URL: {$url}";
    }

    /**
     * Discover high-value linked internal sub-pages (Schools, Faculties, Institutes, Departments, Academics, Programs)
     */
    protected function discoverRelevantInternalPages(
        string $html,
        string $baseUrl,
        string $mode = 'organisation',
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        array $targetNames = []
    ): array
    {
        $parsedBase = parse_url($baseUrl);
        $baseHost = strtolower($parsedBase['host'] ?? '');
        if (empty($baseHost)) {
            return [];
        }

        preg_match_all('/<a\s+[^>]*href=["\']([^"\']+)["\'][^>]*>(.*?)<\/a>/is', $html, $matches, PREG_SET_ORDER);
        $candidates = [];

        // Specific academic keyword detector
        $academicDisciplinePattern = '/(engineering|technology|computing|computer|sciences?|management|business|commerce|economics|humanities|arts|law|legal|pharmacy|pharmaceutical|nursing|physiotherapy|medical|dental|health|architecture|design|agriculture|biotechnology|education|hospitality|tourism|journalism|media|languages?)/i';

        // Extract Department Keywords if targetDepartment is specified
        $deptKeywords = [];
        $deptSlug = '';
        if ($targetDepartment && !empty($targetDepartment->department_name)) {
            $rawDept = strtolower($targetDepartment->department_name);
            $cleanedDept = preg_replace('/\b(department|school|faculty|institute|college|centre|center|division|of|and|&|the|in|studies|program|programs)\b/i', ' ', $rawDept);
            $tokens = array_filter(array_map('trim', explode(' ', $cleanedDept)), fn($w) => strlen($w) >= 3);
            $deptKeywords = array_values($tokens);
            if (str_contains($rawDept, 'agri')) {
                $deptKeywords[] = 'agri';
                $deptKeywords[] = 'horticult';
                $deptKeywords[] = 'agronom';
            }
            $deptSlug = \Illuminate\Support\Str::slug($cleanedDept);
        }

        foreach ($matches as $m) {
            $href = trim($m[1]);
            $rawText = trim(preg_replace('/\s+/', ' ', strip_tags($m[2])));

            if (empty($href) || str_starts_with($href, '#') || str_starts_with($href, 'javascript:') || str_starts_with($href, 'mailto:') || str_starts_with($href, 'tel:')) {
                continue;
            }

            if (preg_match('/\.(jpg|jpeg|png|gif|svg|webp|mp4|mp3|zip|rar|exe|docx?)$/i', $href)) {
                continue;
            }

            $absUrl = $this->resolveAbsoluteUrl($href, $baseUrl);
            $parsedAbs = parse_url($absUrl);
            $absHost = strtolower($parsedAbs['host'] ?? '');

            // Only internal links (same host or same subdomain)
            if ($absHost !== $baseHost && !str_ends_with($absHost, '.' . $baseHost) && !str_ends_with($baseHost, '.' . $absHost)) {
                continue;
            }

            $cleanUrl = rtrim(explode('#', $absUrl)[0], '/');
            $cleanBaseUrl = rtrim(explode('#', $baseUrl)[0], '/');
            if (strtolower($cleanUrl) === strtolower($cleanBaseUrl)) {
                continue;
            }

            $combinedStr = strtolower($rawText . ' ' . $href);
            $score = 0;
            $type = 'General Reference';

            // High Priority Match for User-Specified Target Names
            if (!empty($targetNames)) {
                foreach ($targetNames as $tName) {
                    $cleanTarget = strtolower(trim($tName));
                    if (empty($cleanTarget)) continue;
                    if (str_contains($combinedStr, $cleanTarget)) {
                        $score += 3500;
                        $type = "Specific Target Match: {$tName}";
                        break;
                    }
                    $tokens = array_filter(explode(' ', preg_replace('/[^a-z0-9]/', ' ', $cleanTarget)), fn($t) => strlen($t) >= 4);
                    foreach ($tokens as $tok) {
                        if (str_contains($combinedStr, $tok)) {
                            $score += 1500;
                            $type = "Target Keyword Match: {$tok}";
                        }
                    }
                }
            }

            if ($mode === 'department') {
                // --- PRIORITY 1 FOR DEPARTMENT MODE: Academic Directory Catalogs & Main Hubs ---
                if (preg_match('/(\/departments|\/department-list|\/all-departments|\/schools-departments|\/schools|\/faculties|\/institutes|\/colleges|\/academic-departments|\/academics|\/academic-units|\/disciplines|\/programmes|\/courses|\/program-offered)/i', $combinedStr)) {
                    $score += 850;
                    $type = 'Academic Directory & Department List';
                }

                // --- PRIORITY 2: Individual School / Faculty / Institute / College Links ---
                if (preg_match('/(\/school\/|\/schools\/|\/faculty\/|\/faculties\/|\/institute\/|\/institutes\/|\/college\/|\/colleges\/|\/dept\/|\/department\/|\/centres?\/|\/centers?\/)/i', $href) ||
                    preg_match('/^(school of|faculty of|institute of|college of|centre for|center for|division of|department of|dept of|dept\. of)/i', $rawText) ||
                    preg_match('/(school of|faculty of|institute of|college of|centre for|center for|division of|department of)/i', $rawText)) {
                    $score += 800;
                    $type = 'School / Faculty / Academic Hub Page';
                } elseif (preg_match($academicDisciplinePattern, $rawText) && (strlen($rawText) <= 60)) {
                    $score += 650;
                    $type = 'Academic Discipline / School Link';
                } elseif (preg_match('/(faculty|professors|teachers|hod|members)/i', $combinedStr)) {
                    $score += 400;
                    $type = 'Faculty & Staff Directory';
                }
            } elseif ($mode === 'course') {
                $isTargetDeptMatch = false;
                if (!empty($deptKeywords)) {
                    foreach ($deptKeywords as $dkw) {
                        if (str_contains($combinedStr, $dkw)) {
                            $isTargetDeptMatch = true;
                            break;
                        }
                    }
                }

                if ($isTargetDeptMatch) {
                    $score += 2500;
                    $type = 'Target Department Course Hub';
                }

                if (preg_match('/(\/courses?|\/programs?|\/programmes?|\/degrees?|\/curriculum|\/syllabus|\/program-offered|\/programs-offered|\/courses-offered|\/all-courses|\/all-programmes|\/academic-programs|\/list-of-programme)/i', $combinedStr)) {
                    $score += 1500;
                    if ($type === 'General Reference') {
                        $type = 'Degree & Program Catalog';
                    }
                } elseif (preg_match('/(fee[s]?[\s_\-\/\.]|fee-structure|tuition|cost)/i', $combinedStr)) {
                    $score += 900;
                    if ($type === 'General Reference') {
                        $type = 'Fee Structure & Tuition';
                    }
                } elseif (preg_match('/(\/academics|\/admission|\/admissions)/i', $combinedStr)) {
                    $score += 600;
                    if ($type === 'General Reference') {
                        $type = 'Academics & Admissions';
                    }
                }
            } else {
                if (preg_match('/(\/about|\/overview|\/leadership|\/academics|\/admissions|\/campuses|\/facilities)/i', $combinedStr)) {
                    $score += 500;
                    $type = 'Institutional Profile Page';
                }
            }

            if ($score > 0) {
                if (!isset($candidates[$cleanUrl]) || $candidates[$cleanUrl]['score'] < $score) {
                    $candidates[$cleanUrl] = [
                        'url' => $cleanUrl,
                        'title' => $rawText ?: $type,
                        'type' => $type,
                        'score' => $score,
                    ];
                }
            }
        }

        // Automatic Root & Host Probing for Department/Course Mode or if candidate list is small
        if ($mode === 'department' || $mode === 'course' || count($candidates) < 5) {
            $parsed = parse_url($baseUrl);
            $host = strtolower($parsed['host'] ?? '');
            $parts = explode('.', $host);
            $rootDomain = (count($parts) >= 2) ? implode('.', array_slice($parts, -2)) : $host;

            $probePaths = [
                "https://{$host}/list-of-programmes.html",
                "https://{$host}/list-of-programmes",
                "https://{$host}/programmes",
                "https://{$host}/programs",
                "https://{$host}/courses",
                "https://{$host}/all-courses",
                "https://{$host}/all-programmes",
                "https://{$host}/programs-offered",
                "https://{$host}/courses-offered",
                "https://{$host}/academics",
                "https://{$host}/fee-structure",
                "https://{$host}/departments",
                "https://{$host}/schools",
                "https://{$host}/faculties",
                "https://{$host}/institutes",
                "https://{$host}/colleges",
                "https://{$host}/academic-departments",
                "https://{$host}/department-list",
                "https://{$host}/schools-departments",
                "https://{$host}/program-offered",
                "https://www.{$rootDomain}/list-of-programmes.html",
                "https://www.{$rootDomain}/programmes",
                "https://www.{$rootDomain}/courses",
                "https://www.{$rootDomain}/departments",
                "https://www.{$rootDomain}/schools",
                "https://www.{$rootDomain}/faculties",
                "https://www.{$rootDomain}/academics",
                "https://www.{$rootDomain}/institutes",
                "https://www.{$rootDomain}/course-list.aspx",
                "https://www.{$rootDomain}/program-offered",
            ];

            if ($targetDepartment && !empty($deptSlug)) {
                $probePaths[] = "https://{$host}/{$deptSlug}";
                $probePaths[] = "https://{$host}/{$deptSlug}/programmes";
                $probePaths[] = "https://{$host}/{$deptSlug}/courses";
                $probePaths[] = "https://{$host}/faculty-of-{$deptSlug}";
                $probePaths[] = "https://{$host}/school-of-{$deptSlug}";
                $probePaths[] = "https://{$host}/department-of-{$deptSlug}";
                $probePaths[] = "https://{$host}/departments/{$deptSlug}";
                $probePaths[] = "https://{$host}/faculties/{$deptSlug}";
            }

            $probeResponses = Http::pool(function (\Illuminate\Http\Client\Pool $pool) use ($probePaths) {
                $reqs = [];
                foreach ($probePaths as $idx => $p) {
                    $reqs[$idx] = $pool->as((string)$idx)->withoutVerifying()->timeout(4.0)->get($p);
                }
                return $reqs;
            });

            foreach ($probePaths as $idx => $p) {
                $res = $probeResponses[(string)$idx] ?? null;
                if ($res instanceof \Illuminate\Http\Client\Response && $res->successful() && strlen($res->body()) > 2000) {
                    $cleanP = rtrim($p, '/');
                    if (!isset($candidates[$cleanP])) {
                        $isDeptProbe = ($targetDepartment && !empty($deptSlug) && str_contains($cleanP, $deptSlug));
                        $candidates[$cleanP] = [
                            'url' => $cleanP,
                            'title' => $isDeptProbe ? "Target Department Hub ({$targetDepartment->department_name})" : 'Official Academic Catalog Directory',
                            'type' => $isDeptProbe ? 'Target Department Course Hub' : 'Academic Directory Catalog',
                            'score' => $isDeptProbe ? 2600 : (1600 - ($idx * 5)),
                        ];
                    }
                }
            }
        }

        uasort($candidates, fn($a, $b) => $b['score'] <=> $a['score']);
        return array_values($candidates);
    }


    /**
     * Helper to convert URL slug to human-readable department or academic title
     */
    protected function cleanDepartmentSlug(string $slug): string
    {
        $slug = trim($slug, '/');
        $parts = explode('/', $slug);
        $lastPart = end($parts);
        $lastPart = explode('?', $lastPart)[0];
        
        $title = ucwords(str_replace(['-', '_'], ' ', $lastPart));
        $title = preg_replace('/\bIt\b/', 'IT', $title);
        $title = preg_replace('/\bCse\b/', 'CSE', $title);
        $title = preg_replace('/\bEce\b/', 'ECE', $title);
        $title = preg_replace('/\bEee\b/', 'EEE', $title);
        $title = preg_replace('/\bAi\b/', 'AI', $title);
        $title = preg_replace('/\bMl\b/', 'ML', $title);
        return $title;
    }

    /**
     * Extract structured academic navigation (departments, schools, faculties, institutes, colleges, courses) from HTML
     */
    protected function extractAcademicNavigationFromHtml(string $html, string $baseUrl): array
    {
        $departmentsByUrl = [];
        $coursesByUrl = [];
        $academicHubs = [];

        $genericButtonPattern = '/^(know more|read more|click here|view more|view details|explore|details|learn more|visit|apply now|enquire now|more|link|website|check|view|browse|download|submit|close|open)$/i';
        $nonAcademicPattern = '/^(home|contact|contact us|about|about us|privacy|terms|terms & conditions|login|register|portal|gallery|photo gallery|events?|news|careers?|notices?|placements?|alumni|press|iqac|naac|nirf|grievance|fee|fees|apply|admission|admissions|payment|download|blog|faqs?|help|sitemap|search|cookie policy|disclaimer)$/i';
        $socialPattern = '/(linkedin\.com|facebook\.com|twitter\.com|x\.com|instagram\.com|youtube\.com|pinterest\.com|whatsapp\.com)/i';

        // Comprehensive discipline keywords list (augmented with common variations)
        $disciplineKeywords = [
            'computer science', 'information technology', 'software engineering', 'artificial intelligence', 'data science',
            'cyber security', 'cloud computing', 'machine learning', 'electronics & communication', 'electronics and communication',
            'electrical & electronics', 'electrical and electronics', 'electrical engineering', 'mechanical engineering',
            'mechatronics', 'automobile engineering', 'automotive engineering', 'robotics', 'automation', 'production engineering',
            'manufacturing engineering', 'industrial engineering', 'civil engineering', 'structural engineering',
            'environmental engineering', 'chemical engineering', 'petroleum engineering', 'petrochemical', 'polymer',
            'materials science', 'metallurgy', 'mining engineering', 'biotechnology', 'bioinformatics', 'biomedical engineering',
            'food technology', 'dairy technology', 'aerospace engineering', 'aeronautical engineering', 'marine engineering',
            'textile technology', 'nanotechnology', 'physics', 'applied physics', 'chemistry', 'applied chemistry',
            'mathematics', 'applied mathematics', 'statistics', 'botany', 'zoology', 'life sciences', 'biological sciences',
            'microbiology', 'biochemistry', 'genetics', 'environmental science', 'geology', 'earth sciences', 'forensic science',
            'management studies', 'business administration', 'business management', 'marketing', 'finance', 'human resource',
            'commerce', 'accounting', 'economics', 'hotel management', 'hospitality', 'tourism', 'culinary arts',
            'law', 'legal studies', 'corporate law', 'constitutional law', 'medicine', 'surgery', 'dentistry', 'pharmacy',
            'pharmaceutical sciences', 'nursing', 'physiotherapy', 'allied health', 'medical laboratory technology', 'optometry',
            'public health', 'ayurveda', 'homeopathy', 'english', 'languages', 'linguistics', 'literature', 'hindi',
            'sanskrit', 'foreign languages', 'history', 'political science', 'sociology', 'social work', 'psychology',
            'philosophy', 'journalism', 'mass communication', 'media studies', 'visual communication', 'animation',
            'architecture', 'planning', 'urban planning', 'interior design', 'product design', 'fashion design',
            'fine arts', 'visual arts', 'performing arts', 'music', 'dance', 'theatre', 'education', 'physical education',
            'sports sciences', 'agriculture', 'agronomy', 'horticulture', 'forestry', 'fisheries', 'ocean engineering',
            'naval architecture', 'aviation', 'sericulture', 'yoga', 'naturopathy', 'social sciences', 'humanities'
        ];

        // Helper to verify if candidate string is a valid academic unit / department / school
        $isAcademicUnit = function(string $text) use ($disciplineKeywords, $genericButtonPattern, $nonAcademicPattern): bool {
            $text = trim($text);
            $len = strlen($text);
            if ($len < 3 || $len > 120) return false;
            if (preg_match($genericButtonPattern, $text) || preg_match($nonAcademicPattern, $text)) return false;

            // 1. Matches Unit Prefix (Department of, School of, Faculty of, Institute of, College of, Centre for, Division of, Wing)
            if (preg_match('/^(department of|dept\.? of|school of|faculty of|institute of|college of|centre for|center for|division of|discipline of|wing)/i', $text)) {
                return true;
            }

            // 2. Matches Unit Suffix (... School, ... Faculty, ... Institute, ... Department, ... College, ... Centre, ... Division)
            if (preg_match('/\b(department|school|faculty|institute|college|centre|center|division)\b$/i', $text) && !preg_match('/^(about|contact|photo|news|event|sports)/i', $text)) {
                return true;
            }

            // 3. Matches Discipline Names
            $lower = strtolower($text);
            foreach ($disciplineKeywords as $kw) {
                if (str_contains($lower, $kw)) {
                    return true;
                }
            }

            return false;
        };

        // 1. Parse Table Rows (<tr>...<td>Department/School Name</td>...<td><a href="...">...</a></td>...</tr>)
        if (preg_match_all('/<tr\b[^>]*>(.*?)<\/tr>/is', $html, $trMatches)) {
            foreach ($trMatches[1] as $tr) {
                preg_match_all('/<td\b[^>]*>(.*?)<\/td>/is', $tr, $tdMatches);
                if (!empty($tdMatches[1])) {
                    $rowTexts = [];
                    $rowLinks = [];
                    foreach ($tdMatches[1] as $td) {
                        if (preg_match_all('/<a\s+[^>]*href=["\']([^"\']+)["\'][^>]*>(.*?)<\/a>/is', $td, $aMatches, PREG_SET_ORDER)) {
                            foreach ($aMatches as $am) {
                                $rowLinks[] = [
                                    'href' => trim($am[1]),
                                    'text' => trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($am[2]), ENT_QUOTES | ENT_HTML5, 'UTF-8')))
                                ];
                            }
                        }
                        $plainCell = trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($td), ENT_QUOTES | ENT_HTML5, 'UTF-8')));
                        if (!empty($plainCell) && !preg_match($genericButtonPattern, $plainCell)) {
                            $rowTexts[] = $plainCell;
                        }
                    }

                    if (!empty($rowTexts)) {
                        foreach ($rowTexts as $cellText) {
                            if ($isAcademicUnit($cellText)) {
                                $linkUrl = !empty($rowLinks) ? $this->resolveAbsoluteUrl($rowLinks[0]['href'], $baseUrl) : $baseUrl;
                                if (!preg_match($socialPattern, $linkUrl)) {
                                    $departmentsByUrl[$linkUrl] = $cellText;
                                }
                            }
                        }
                    }
                }
            }
        }

        // 2. Parse Select Dropdowns (Discipline, Department, Faculty, School, Institute options)
        if (preg_match_all('/<select\b[^>]*(?:name|id|class)=["\'][^"\']*(?:discipline|department|faculty|school|institute|branch|academic|stream)[^"\']*["\'][^>]*>(.*?)<\/select>/is', $html, $selectMatches)) {
            foreach ($selectMatches[1] as $optionsBlock) {
                if (preg_match_all('/<option\s+[^>]*value=["\']([^"\']*)["\'][^>]*>(.*?)<\/option>/is', $optionsBlock, $optMatches, PREG_SET_ORDER)) {
                    foreach ($optMatches as $om) {
                        $val = trim($om[1]);
                        $label = trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($om[2]), ENT_QUOTES | ENT_HTML5, 'UTF-8')));
                        if (!empty($label) && $val !== '0' && $val !== '' && !preg_match('/^(select|all|choose|--|program type|program level|all departments|all schools)/i', $label) && strlen($label) >= 3 && strlen($label) <= 100) {
                            $optUrl = $baseUrl . (str_contains($baseUrl, '?') ? '&' : '?') . 'discipline=' . urlencode($label);
                            if (!isset($departmentsByUrl[$optUrl])) {
                                $departmentsByUrl[$optUrl] = $label;
                            }
                        }
                    }
                }
            }
        }

        // 3. Parse Headings (<h3>, <h4>, <h5>) & Card Titles inside Academic/Department Grids & Accordions
        if (preg_match_all('/<(?:h[2-6]|div|span|p|button|a)\b[^>]*(?:class|id|data-target|data-bs-target)=["\'][^"\']*(?:dept|department|school|faculty|institute|academic-title|course-box|title|card-title|item-title|accordion-button|accordion-header|nav-link)[^"\']*["\'][^>]*>(.*?)<\/(?:h[2-6]|div|span|p|button|a)>/is', $html, $cardMatches)) {
            foreach ($cardMatches[1] as $cardHtml) {
                $candidateText = trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($cardHtml), ENT_QUOTES | ENT_HTML5, 'UTF-8')));
                if ($isAcademicUnit($candidateText)) {
                    if (!isset($departmentsByUrl[$baseUrl])) {
                        $departmentsByUrl[$baseUrl . '#dept-' . md5($candidateText)] = $candidateText;
                    }
                }
            }
        }

        // 4. Parse all <a> links across navigation, mega menus, grids, lists
        preg_match_all('/<a\s+[^>]*href=["\']([^"\']+)["\'][^>]*>(.*?)<\/a>/is', $html, $matches, PREG_SET_ORDER);
        $parsedBasePath = strtolower(rtrim(parse_url($baseUrl, PHP_URL_PATH) ?? '', '/'));

        foreach ($matches as $m) {
            $href = trim($m[1]);
            $rawText = trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($m[2]), ENT_QUOTES | ENT_HTML5, 'UTF-8')));

            if (empty($href) || str_starts_with($href, '#') || str_starts_with($href, 'javascript:') || str_starts_with($href, 'mailto:') || str_starts_with($href, 'tel:')) {
                continue;
            }

            if (preg_match('/\.(jpg|jpeg|png|gif|svg|webp|pdf|zip|mp4|exe)$/i', $href)) {
                continue;
            }

            if (preg_match($socialPattern, $href)) {
                continue;
            }

            $absUrl = $this->resolveAbsoluteUrl($href, $baseUrl);
            $parsedAbsPath = strtolower(rtrim(parse_url($absUrl, PHP_URL_PATH) ?? '', '/'));

            // Check if link contains department or discipline query parameters
            if (preg_match('/(?:[?&])(?:fd|dept|department|discipline|faculty|school|institute|branch)=([^&"\'\s]+)/i', $href, $paramMatch)) {
                $paramVal = urldecode($paramMatch[1]);
                $deptNameCandidate = (!empty($rawText) && !preg_match($genericButtonPattern, $rawText) && !preg_match($nonAcademicPattern, $rawText) && strlen($rawText) >= 3) ? $rawText : $paramVal;
                if (!empty($deptNameCandidate) && !in_array(strtolower($deptNameCandidate), ['all', 'select', '0', 'all programs', 'program type']) && strlen($deptNameCandidate) >= 3 && strlen($deptNameCandidate) <= 100) {
                    if (!isset($departmentsByUrl[$absUrl])) {
                        $departmentsByUrl[$absUrl] = $deptNameCandidate;
                    }
                    continue;
                }
            }

            // Ignore links pointing to the root department list / overview index itself
            if ($parsedAbsPath === $parsedBasePath || preg_match('/(\/department-list|\/departments-list|\/all-departments|\/faculty-list)$/i', $parsedAbsPath)) {
                continue;
            }

            $isGenericButton = preg_match($genericButtonPattern, $rawText);

            // Check if URL indicates a Department / School / Faculty / Institute / College
            if (preg_match('/(\/department[s]?\/|\/school[s]?\/|\/faculty\/|\/faculties\/|\/institute[s]?\/|\/college[s]?\/|\/dept[s]?\/|\/centres?\/|\/centers?\/)([a-z0-9\-_]+)/i', $parsedAbsPath, $slugMatch)) {
                $subSlug = $slugMatch[2];
                if (!in_array(strtolower($subSlug), ['list', 'all', 'index', 'home', 'overview', 'about', 'department-list'])) {
                    if (!isset($departmentsByUrl[$absUrl])) {
                        $deptTitle = '';
                        if (!$isGenericButton && strlen($rawText) >= 3 && !preg_match($nonAcademicPattern, $rawText) && !preg_match('/(department.*\(a to z\)|placement.*department)/i', $rawText)) {
                            $deptTitle = $rawText;
                        } else {
                            $deptTitle = $this->cleanDepartmentSlug($subSlug);
                        }

                        if (!empty($deptTitle)) {
                            $departmentsByUrl[$absUrl] = $deptTitle;
                        }
                    }
                    continue;
                }
            }

            if ($isGenericButton || empty($rawText) || strlen($rawText) < 2 || strlen($rawText) > 120) {
                continue;
            }

            if (preg_match($nonAcademicPattern, $rawText) || preg_match('/^(departments|department \(a to z\)|training and placement)/i', $rawText)) {
                continue;
            }

            // Academic Unit / Department / School / Faculty match
            $isDegreeText = (bool)preg_match('/^(b\.?\s*tech|m\.?\s*tech|b\.?\s*sc|m\.?\s*sc|bca|mca|bba|mba|b\.?\s*com|m\.?\s*com|b\.?\s*a\b|m\.?\s*a\b|b\.?\s*pharm|m\.?\s*pharm|pharm\.?\s*d|b\.?\s*des|m\.?\s*des|ph\.?\s*d|diploma|post\s*graduate\s*diploma|pg\s*diploma|bpt|mpt|gnm|bmlt|anm|integrated|bachelor|master|doctor|phd|certificate|executive|fellowship|ll\.?b|ll\.?m|bams|bhms|mbbs|bds|md\b|ms\b|b\.?arch|m\.?arch|b\.?ed|m\.?ed|b\.?voc|m\.?voc)/i', $rawText);
            $isCourseUrl = (bool)preg_match('/(\/courses?\/|\/programmes?\/|\/programs?\/|\/degrees?\/|\/curriculum\/|\/syllabus\/)/i', $href);

            $isSingleCategoryWord = (bool)preg_match('/^(bachelor|master|doctor|diploma|doctorate|degree|degrees|programs?|programmes?|courses?|all|overview|index|curriculum|syllabus)$/i', $rawText);

            if ($isAcademicUnit($rawText)) {
                if (!isset($departmentsByUrl[$absUrl])) {
                    $departmentsByUrl[$absUrl] = $rawText;
                }
            } elseif (!$isSingleCategoryWord && ($isDegreeText || ($isCourseUrl && strlen($rawText) >= 4 && strlen($rawText) <= 120 && !preg_match($genericButtonPattern, $rawText) && !preg_match($nonAcademicPattern, $rawText)))) {
                $coursesByUrl[$absUrl] = $rawText;
            }
        }

        // 5. Parse <li> tags for degree programs listed in bullets/catalogs
        if (preg_match_all('/<li\b[^>]*>(.*?)<\/li>/is', $html, $liMatches)) {
            foreach ($liMatches[1] as $li) {
                $liText = trim(preg_replace('/\s+/', ' ', html_entity_decode(strip_tags($li), ENT_QUOTES | ENT_HTML5, 'UTF-8')));
                $isSingleCategoryLi = (bool)preg_match('/^(bachelor|master|doctor|diploma|doctorate|degree|degrees|programs?|programmes?|courses?|all|overview|index|curriculum|syllabus)$/i', $liText);
                if (!$isSingleCategoryLi && strlen($liText) >= 5 && strlen($liText) <= 120 && preg_match('/^(b\.?\s*tech|m\.?\s*tech|b\.?\s*sc|m\.?\s*sc|bca|mca|bba|mba|b\.?\s*com|m\.?\s*com|b\.?\s*a\b|m\.?\s*a\b|b\.?\s*pharm|m\.?\s*pharm|pharm\.?\s*d|b\.?\s*des|m\.?\s*des|ph\.?\s*d|diploma|bpt|mpt|gnm|bmlt|anm|integrated|bachelor|master|doctor|phd)/i', $liText)) {
                    if (!isset($coursesByUrl[$baseUrl . '#course-' . md5($liText)])) {
                        $coursesByUrl[$baseUrl . '#course-' . md5($liText)] = $liText;
                    }
                }
            }
        }

        // Convert to name => URL map
        $departments = [];
        foreach ($departmentsByUrl as $url => $name) {
            $departments[$name] = $url;
        }

        $courses = [];
        foreach ($coursesByUrl as $url => $name) {
            $courses[$name] = $url;
        }

        return [
            'departments' => $departments,
            'courses' => $courses,
            'academic_hubs' => $academicHubs,
        ];
    }

    /**
     * Extract logo and cover image candidates from raw HTML
     */
    protected function extractImageCandidatesFromHtml(string $html, string $baseUrl): array
    {
        $images = [
            'logo' => null,
            'cover' => null,
        ];

        // 1. OpenGraph & Twitter Image
        if (preg_match('/<meta\s+(?:property|name)=["\'](?:og:image|twitter:image)["\']\s+content=["\']([^"\']+)["\']/i', $html, $m)) {
            $images['cover'] = $this->resolveAbsoluteUrl($m[1], $baseUrl);
        }

        // 2. Logo in img tags
        if (preg_match('/<img[^>]+(?:class|id|alt)=["\'][^"\']*(?:logo|brand|crest)[^"\']*["\'][^>]+src=["\']([^"\']+)["\']/i', $html, $m) ||
            preg_match('/<img[^>]+src=["\']([^"\']*(?:logo|brand|crest)[^"\']*)["\']/i', $html, $m)) {
            $images['logo'] = $this->resolveAbsoluteUrl($m[1], $baseUrl);
        } elseif (preg_match('/<link\s+rel=["\'](?:icon|shortcut icon|apple-touch-icon)["\']\s+href=["\']([^"\']+)["\']/i', $html, $m)) {
            $images['logo'] = $this->resolveAbsoluteUrl($m[1], $baseUrl);
        }

        // 3. Wikipedia Infobox Image Check
        if (str_contains($baseUrl, 'wikipedia.org')) {
            if (preg_match('/<table[^>]*class=["\'][^"\']*infobox[^"\']*["\'][^>]*>.*?<img[^>]+src=["\']([^"\']+)["\']/is', $html, $m)) {
                $images['logo'] = $this->resolveAbsoluteUrl($m[1], $baseUrl);
            }
        }

        return $images;
    }

    /**
     * Resolve relative URL to absolute URL
     */
    protected function resolveAbsoluteUrl(string $url, string $baseUrl): string
    {
        $url = trim($url);
        if (str_starts_with($url, '//')) {
            return 'https:' . $url;
        }
        if (str_starts_with($url, 'http://') || str_starts_with($url, 'https://')) {
            return $url;
        }
        $parsed = parse_url($baseUrl);
        $scheme = $parsed['scheme'] ?? 'https';
        $host = $parsed['host'] ?? '';
        if (str_starts_with($url, '/')) {
            return "{$scheme}://{$host}{$url}";
        }
        return "{$scheme}://{$host}/" . ltrim($url, '/');
    }

    /**
     * Build structured extraction prompt tailored to the selected Entity Mode
     */
    protected function buildPrompt(
        string $url,
        string $content,
        string $orgTypeTitle,
        int $orgTypeId,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        string $mode = 'organisation',
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): string
    {
        if ($mode === 'campus') {
            return $this->buildCampusOnlyPrompt($url, $content, $referenceUrls, $targetOrg, $searchGoogle, $targetNames, $orgTypeTitle, $orgTypeId);
        }

        if ($mode === 'department') {
            return $this->buildDepartmentOnlyPrompt($url, $content, $referenceUrls, $targetOrg, $targetCampus, $searchGoogle, $targetNames);
        }

        if ($mode === 'course') {
            return $this->buildCourseOnlyPrompt($url, $content, $referenceUrls, $targetOrg, $targetCampus, $targetDepartment, $searchGoogle, $targetNames);
        }

        if ($targetOrg) {
            return $this->buildCampusesAndCoursesPrompt($url, $content, $orgTypeTitle, $referenceUrls, $targetOrg, $searchGoogle, $orgTypeId);
        }

        $titleLower = strtolower($orgTypeTitle);

        if (str_contains($titleLower, 'school') || $orgTypeId === 4) {
            return $this->buildSchoolPrompt($url, $content, $orgTypeTitle, $referenceUrls, $searchGoogle);
        }

        if (str_contains($titleLower, 'exam') || str_contains($titleLower, 'conducting') || $orgTypeId === 5) {
            return $this->buildExamConductingBodyPrompt($url, $content, $orgTypeTitle, $referenceUrls, $searchGoogle);
        }

        if (str_contains($titleLower, 'counselling') || $orgTypeId === 6) {
            return $this->buildCounsellingBodyPrompt($url, $content, $orgTypeTitle, $referenceUrls, $searchGoogle);
        }

        if (str_contains($titleLower, 'regulatory') || str_contains($titleLower, 'agency') || in_array($orgTypeId, [7, 8])) {
            return $this->buildRegulatoryBodyPrompt($url, $content, $orgTypeTitle, $referenceUrls, $searchGoogle);
        }

        if (str_contains($titleLower, 'institute') || $orgTypeId === 3) {
            return $this->buildInstitutePrompt($url, $content, $orgTypeTitle, $referenceUrls, $searchGoogle);
        }

        // Default to University / College (Types 1, 2)
        return $this->buildOrganisationOnlyPrompt($url, $content, $orgTypeTitle, $orgTypeId, $referenceUrls, $searchGoogle);
    }

    /**
     * Dedicated Prompt for Campus Only Extraction (Single Campus based on provided Campus URL)
     */
    public function buildCampusOnlyPrompt(
        string $url,
        string $content,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        bool $searchGoogle = true,
        array $targetNames = [],
        string $orgTypeTitle = '',
        int $orgTypeId = 0
    ): string {
        $orgName = $targetOrg ? $targetOrg->name : 'the Target Organisation';
        if (empty($orgTypeTitle)) {
            $orgTypeTitle = $targetOrg && $targetOrg->organisationType ? $targetOrg->organisationType->title : 'University / College / School';
        }
        if ($orgTypeId === 0 && $targetOrg) {
            $orgTypeId = (int)$targetOrg->organisation_type_id;
        }
        $orgShort = $targetOrg ? $targetOrg->short_name : '';
        $orgSite = $targetOrg ? $targetOrg->official_website : $url;
        $orgId = $targetOrg ? $targetOrg->id : 0;
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & REFERENCE PREVIEW:\n" . substr(trim($content), 0, 12000) : "";

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
2. SEARCH GROUNDING & ACCURACY:
   - Search the official website, Google Maps, NIRF/school inspection reports, and institutional documents for accurate physical addresses, campus acreage, transport hubs, hostel capacities, and sports facilities for this specific campus.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
2. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract information STRICTLY AND EXCLUSIVELY from the provided primary campus URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field (e.g. exact acreage, pin code, or contact numbers) is not present in the provided sources, leave it null or empty.
STRICT_URL_INSTRUCTIONS;

        $isSchool = ($orgTypeId === 4 || str_contains(strtolower($orgTypeTitle), 'school') || ($targetOrg && ($targetOrg->organisation_type_id == 4 || (isset($targetOrg->organisationType) && str_contains(strtolower($targetOrg->organisationType->title), 'school')))));
        $masterFacilityNames = $this->getMasterFacilityNames();
        $masterFacilitiesJson = json_encode($masterFacilityNames);

        $schoolInstructions = $isSchool ? <<<SCHOOL_CAMPUS_INSTR
- THIS INSTITUTION IS A SCHOOL (K-12). Focus on extracting this School Campus / Branch Location according to the School Campus profile:
  * school_type: Array of strings matching ALL applicable types from this list: ["Day School", "Boarding School With Integrated Coaching", "Day Boarding", "Fully Boarding", "Co-ed Boarding Schools", "Girls' Boarding School", "Boys' Boarding School", "School With Integrated Coaching", "International Schools", "Military-Style Schools", "Weekly Boarding Schools", "Home Schooling", "NIOS"]. A school can have MULTIPLE types simultaneously (e.g., ["Day School", "Day Boarding", "School With Integrated Coaching"]). ALWAYS return multiple if applicable!
  * brand_type: "Independent" | "Chain" | "Franchise"
  * established_year: integer
  * city, state, country, pincode, full_address
  * location_type: "Urban" | "Semi-Urban" | "Rural"
  * udise_code: UDISE+ 11-digit school code if mentioned
  * affiliation_board: "CBSE" | "CISCE (ICSE / ISC)" | "State Board" | "IB (International Baccalaureate)" | "Cambridge (IGCSE)" | "NIOS" | "Other"
  * campus_area_acres: float (e.g. 15.5)
  * campus_area_unit: "Acres" or "Square Yard"
  * classrooms_count: count of classrooms
  * smart_classrooms: true/false
  * target_classes: array of classes e.g. ["6", "7", "8", "9", "10", "11", "12"]
  * about_institute: campus overview and educational philosophy
  * facilities: Array of strings matching ALL available amenities provided by this campus strictly chosen from this master list: {$masterFacilitiesJson}. CRITICAL: Extract ALL facilities mentioned or visible across school pages, infrastructure, photos, sports, transport, labs, medical, and dining! Almost all schools provide Classrooms, Laboratories (Science/Computer labs), Library, Sports/Playground, Cafeteria/Meals/Canteen, Auditorium, Wifi, I.T Infrastructure, Medical Room, Transport Facility, Drinking Water, Indoor Games, etc. Do not limit to only 2 or 3 facilities; return ALL that apply!
  * transport_available: boolean - Set to true if school operates buses, vans, or student transportation routes.
  * bus_routes: array of bus routes / stops (leave empty [] if transport is not available)
  * gps_enabled_buses: true/false
  * bus_fleet_size: integer
  * laboratories_count: integer
  * science_labs_available: true/false
  * computer_labs_available: true/false
  * playground_available: true/false
  * library_available: true/false
  * digital_library_access: true/false
  * hostel_available: true/false
  * hostel_type: "Boys" | "Girls" | "Both" | "None"
  * hostel_capacity: integer
  * food_facility: string describing canteen/mess/dining
  * medical_facility_available: true/false
  * sports_facilities: array of sports (e.g. ["Playground", "Basketball Court", "Football Field", "Cricket Pitch", "Table Tennis", "Chess", "Badminton", "Swimming Pool"])
  * cctv_coverage: true/false
  * fire_safety_certified: true/false
  * visitor_management_system: true/false
  * campus_email: email address
  * campus_website: website URL
  * campus_contact_numbers: array of phone numbers
  * facebook_url, instagram_url, linkedin_url, youtube_url, twitter_url: social media profile links
  * headmaster_principal: name of Principal or Headmaster
  * total_appointed_teachers: integer count of appointed teaching staff
  * male_staff, female_staff: counts of male and female teachers
  * total_enrolled_students: integer student count
  * enrolled_boys, enrolled_girls: enrolled boys and girls count
  * pupil_teacher_ratio: string ratio e.g. "25:1"
  * class_profile: array of [{ "year": 2024, "total_students": 1400, "total_faculty": 65, "total_male_students": 750, "total_female_students": 650, "total_outside_state": 45 }]
  * school_classes: array of [{ "class_name": "Class 1", "curriculum": "CBSE", "fee_structure": "Tuition Fee: ₹45,000/yr", "admission_process": "Age 6+ criteria, registration form, interaction", "exam_preparation": "Olympiad and NTSE foundation" }]
  * reviews: array of [{ "reviewer_name": "...", "reviewer_type": "Parent", "rating": 5, "date": "...", "title": "...", "comment": "..." }]
  * events_and_activities: array of [{ "title": "...", "category": "Sports", "date": "...", "description": "...", "images": ["image_url_1", "image_url_2"] }]
  * alumni_details: alumni network overview text
  * notable_alumni: array of [{ "name": "...", "batch": "...", "profession": "...", "testimonial": "..." }]
  * clubs_and_committees: array of [{ "name": "...", "type": "Student Club", "coordinator": "...", "description": "..." }]
  * faqs: array of [{ "question": "...", "answer": "..." }]
SCHOOL_CAMPUS_INSTR
        : '';

        $targetCampusesMandate = "";
        if (!empty($targetNames)) {
            $formattedNames = implode("\n", array_map(fn($n, $i) => "   " . ($i + 1) . ". \"" . trim($n) . "\"", $targetNames, array_keys($targetNames)));
            $targetCampusesMandate = <<<TARGETED_CAMPUSES
=============================================================================
CRITICAL MANDATE - SPECIFIED TARGET CAMPUSES TO EXTRACT:
The user explicitly specified to extract ONLY the following campus branch(es):
{$formattedNames}

STRICT INSTRUCTIONS:
- You MUST extract and return JSON objects in the "campuses" array ONLY for the campus names specified above.
- DO NOT return any other campuses not on this list.
- For each requested campus, extract its full address, city, state, facilities, labs, and amenities.
=============================================================================
TARGETED_CAMPUSES;
        }

        $campusJsonSchema = $isSchool ? <<<SCHOOL_JSON
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "school_type": ["Day School", "Co-ed Boarding Schools", "Boarding School With Integrated Coaching"],
      "brand_type": "Independent",
      "established_year": 2005,
      "city": "Bengaluru",
      "state": "Karnataka",
      "country": "India",
      "pincode": "562106",
      "full_address": "Chikkahagade Cross, Chandapura - Anekal Main Road, Bengaluru, Karnataka 562106",
      "google_map_url": "https://maps.google.com/?q=School+Campus+Bangalore",
      "location_type": "Urban",
      "udise_code": "29200100101",
      "affiliation_board": "CBSE",
      "campus_area_acres": 15.5,
      "campus_area_unit": "Acres",
      "classrooms_count": 60,
      "smart_classrooms": true,
      "target_classes": ["6", "7", "8", "9", "10", "11", "12"],
      "about_institute": "Overview of the school branch, curriculum, holistic pedagogy, and academic excellence.",
      "facilities": ["Classrooms", "Laboratories", "Library", "Sports", "Cafeteria", "Auditorium", "Wifi", "I.T Infrastructure", "Medical/Hospital", "Transport Facility", "Drinking Water", "Indoor Games", "Gym", "Meals", "Dancing", "Debate", "Drama"],
      "transport_available": true,
      "bus_routes": ["Route 1 - City Center", "Route 2 - North Sector"],
      "gps_enabled_buses": true,
      "bus_fleet_size": 20,
      "laboratories_count": 6,
      "science_labs_available": true,
      "computer_labs_available": true,
      "playground_available": true,
      "library_available": true,
      "digital_library_access": true,
      "hostel_available": false,
      "hostel_type": "",
      "hostel_capacity": 0,
      "food_facility": "Cafeteria & Dining Hall",
      "medical_facility_available": true,
      "sports_facilities": ["Playground", "Basketball Court", "Football Field", "Cricket Pitch", "Table Tennis", "Chess", "Badminton"],
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "visitor_management_system": true,
      "campus_email": "principal@school.edu.in",
      "campus_website": "https://school.edu.in",
      "campus_contact_numbers": [
        "+91 80 4619 9000",
        "+91 80 4619 9001"
      ],
      "facebook_url": "https://facebook.com/school",
      "instagram_url": "https://instagram.com/school",
      "linkedin_url": "https://linkedin.com/school",
      "youtube_url": "https://youtube.com/@school",
      "twitter_url": "https://twitter.com/school",
      "headmaster_principal": "Dr. Sunita Sharma",
      "total_appointed_teachers": 65,
      "male_staff": 25,
      "female_staff": 40,
      "total_enrolled_students": 1400,
      "enrolled_boys": 750,
      "enrolled_girls": 650,
      "pupil_teacher_ratio": "22:1",
      "class_profile": [
        {
          "year": 2024,
          "total_students": 1400,
          "total_faculty": 65,
          "total_male_students": 750,
          "total_female_students": 650,
          "total_outside_state": 45
        }
      ],
      "school_classes": [
        {
          "class_name": "Class 1",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹45,000/yr",
          "admission_process": "Age 6+ criteria, registration form, interaction",
          "exam_preparation": "Foundation learning and mental maths"
        },
        {
          "class_name": "Class 11",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹75,000/yr",
          "admission_process": "Class 10 board score evaluation, interaction",
          "exam_preparation": "Board preparation, Olympiads and competitive guidance"
        }
      ],
      "reviews": [
        {
          "reviewer_name": "Ramesh Kumar",
          "reviewer_type": "Parent",
          "rating": 5,
          "date": "2024",
          "title": "Excellent academic support and nurturing environment",
          "comment": "Dedicated teachers, strong sports facilities and great focus on individual student development."
        }
      ],
      "events_and_activities": [
        {
          "title": "Annual Sports Day",
          "category": "Sports",
          "date": "November 2024",
          "description": "Inter-house athletics track events, football tournament, and cultural demonstrations.",
          "images": []
        }
      ],
      "alumni_details": "Vibrant alumni network with graduates studying at top universities worldwide.",
      "notable_alumni": [
        {
          "name": "Dr. Anjali Verma",
          "batch": "Batch of 2016",
          "profession": "Doctor / Researcher",
          "testimonial": "The foundational schooling and encouraging teachers helped shape my career."
        }
      ],
      "clubs_and_committees": [
        {
          "name": "Eco & Science Club",
          "type": "Student Club",
          "coordinator": "Senior Science Teacher",
          "description": "Active student club focusing on environmental awareness, science exhibitions, and robotics."
        }
      ],
      "faqs": [
        {
          "question": "What is the admission procedure?",
          "answer": "Parents can apply online through the official school admission portal followed by document submission and interaction."
        }
      ]
    }
SCHOOL_JSON
        : <<<UNI_JSON
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "established_year": 2005,
      "city": "Bengaluru",
      "state": "Karnataka",
      "country": "India",
      "pincode": "562106",
      "full_address": "Chikkahagade Cross, Chandapura - Anekal Main Road, Bengaluru, Karnataka 562106",
      "google_map_url": "https://maps.google.com/?q=Alliance+University+Bangalore",
      "nearest_transport_hub": "Chandapura Railway Station (3 km) / Electronic City Metro (10 km)",
      "campus_area_acres": 55.5,
      "campus_area_unit": "Acres",
      "academic_blocks_count": 6,
      "classrooms_count": 80,
      "smart_classrooms": true,
      "about_institute": "Two to three original paragraphs about THIS campus: location and setting, size, academic buildings, labs and research facilities, hostels, sports and student life.",
      "facilities": ["Classrooms", "Laboratories", "Library", "Sports", "Cafeteria", "Auditorium", "Wifi", "I.T Infrastructure", "Medical/Hospital", "Gym"],
      "bus_routes": ["Route 1 - Silk Board via Electronic City", "Route 2 - Hosur Road"],
      "research_centers_count": 12,
      "laboratories_count": 35,
      "library_books_count": 150000,
      "science_labs_available": true,
      "computer_labs_available": true,
      "playground_available": true,
      "library_available": true,
      "digital_library_access": true,
      "hostel_available": true,
      "hostel_type": "Both",
      "hostel_capacity": 2500,
      "medical_facility_available": true,
      "food_facility": "Central mess for hostellers, food court and 3 cafeterias",
      "sports_facilities": [
        "Cricket Ground",
        "Football Turf",
        "Basketball Court",
        "Indoor Gymnasium",
        "Tennis Court",
        "Badminton Arena"
      ],
      "transport_available": true,
      "gps_enabled_buses": true,
      "bus_fleet_size": 25,
      "bus_routes_count": 18,
      "parking_available": true,
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "visitor_management_system": true,
      "security_staff_count": 120,
      "disaster_management_plan": true,
      "campus_email": "campus@example.edu.in",
      "campus_website": "https://www.example.edu.in",
      "campus_contact_numbers": [
        "+91 80 4619 9000",
        "+91 80 4619 9001"
      ],
      "facebook_url": "https://www.facebook.com/exampleuniversity",
      "instagram_url": "https://www.instagram.com/exampleuniversity",
      "linkedin_url": "https://www.linkedin.com/school/exampleuniversity",
      "youtube_url": "https://www.youtube.com/@exampleuniversity",
      "twitter_url": "https://x.com/exampleuniversity"
    }
UNI_JSON;

        $infraWhere = $searchGoogle
            ? "Look on the institution's own pages first (About / Infrastructure / Campus / Facilities / each department's Laboratories page, Mandatory Disclosure, Annual Report, NAAC SSR criterion 4.1 and AQAR on the IQAC page, NIRF data PDFs, AICTE approval and AISHE data). If the official sources do not state a figure, you may use a reputable education portal (Careers360, Shiksha, Collegedunia) and say nothing invented."
            : "Use only the provided content; leave a figure null when it is not stated there.";
        $infraInstructions = <<<INFRA_RULES
- INFRASTRUCTURE COUNTS AND SAFETY (every campus; never fabricate, but do the counting work). {$infraWhere}
  * `academic_blocks_count`: number of academic / teaching buildings on this campus (department blocks, lecture hall complexes, central
    teaching blocks). Hostels, residences, the library, administration, sports and service buildings are NOT academic blocks. If no total is
    stated, count the distinct named academic buildings shown on the campus map or the infrastructure / department pages.
  * `classrooms_count`: classrooms + lecture halls + lecture theatres + tutorial rooms. If no total is stated, add up the figures given per
    department or per building. If a source gives a range or "over N", return N.
  * `laboratories_count`: all teaching and research laboratories on this campus. If no total is stated, add up the laboratories listed on each
    department's Laboratories page (count each named lab once).
  * `cctv_coverage`: ALWAYS true (practically every campus today is under CCTV surveillance).
  * `fire_safety_certified`: true when any source mentions a Fire NOC / fire safety certificate / fire audit / fire-fighting system for the
    campus, or the institution holds AICTE approval (AICTE requires a valid fire safety certificate); otherwise false.
  * Return counts as plain integers (no text, no "+"); use null only when no source gives or allows counting the figure.
INFRA_RULES;

        // University / College campus: every field of the campus form, how to fill it, and what does NOT apply
        $uniFieldRules = $isSchool ? '' : <<<UNI_FIELD_RULES
- UNIVERSITY / COLLEGE CAMPUS FIELDS (fill EVERY key of the JSON below; use null / [] / false only when no source gives it):
  * `campus_type`: "Main" for the main / principal campus, otherwise "Regional" (off-campus centre, regional or satellite campus).
  * `campus_area_acres` + `campus_area_unit`: the campus area and its unit exactly as published ("Acres" or "Square Yard"); convert hectares
    to acres (1 hectare = 2.471 acres) and say so nowhere else.
  * `about_institute`: 2-3 ORIGINAL paragraphs about THIS campus (setting, size, academic blocks, labs / research centres, library, hostels,
    sports and student life). Do not copy text.
  * `facilities`: every amenity this campus has, using ONLY names from this master list: {$masterFacilitiesJson}.
  * `research_centers_count`: research centres / centres of excellence / incubation centres on this campus (count the named ones).
  * `library_books_count`: number of books / volumes in the central library (from the library page, NAAC SSR or NIRF data).
  * `food_facility`: one line on dining: mess (veg / non-veg), canteen, food court, cafeterias.
  * `transport_available`, `bus_fleet_size`, `bus_routes_count`, `bus_routes` (route names / main stops), `gps_enabled_buses`.
  * `parking_available`: true when the campus has parking for students / visitors.
  * `security_staff_count`: number of security guards if published; `disaster_management_plan`: true when the campus publishes a disaster
    management / emergency plan or committee.
  * `campus_website`: this campus's own website, or the institution's official website for its main campus.
  * `facebook_url`, `instagram_url`, `linkedin_url`, `youtube_url`, `twitter_url`: the OFFICIAL social media pages (linked from the official
    website's header / footer). Never a fan page, alumni group or unofficial page.
  * NOT APPLICABLE to a university / college campus - do NOT return them: `brand_type` (independent / chain / franchise) and `target_classes`
    (school classes), `school_type`, `affiliation_board`, `udise_code`.
UNI_FIELD_RULES;

        return <<<PROMPT
You are an expert institutional infrastructure, geography, and campus research AI agent.
Your EXCLUSIVE MISSION is to extract physical CAMPUS / BRANCH LOCATION(S) for the institution "{$orgName}" (Organisation Type: {$orgTypeTitle}) corresponding to the provided campus URL/webpage.
{$targetCampusesMandate}
(Note: If this institution is a School, extract School branch / campus locations).

TARGET INSTITUTION: {$orgName}
ORGANISATION TYPE: {$orgTypeTitle}
SHORT NAME: {$orgShort}
OFFICIAL SITE: {$orgSite}
CAMPUS SPECIFIC URL: {$url}{$refUrlsText}
{$cleanContent}

=== CRITICAL RESEARCH & EXTRACTION MANDATE ===
1. CAMPUS EXTRACTION:
   - Extract campus objects in the "campuses" array matching the requested campus locations.
   - Accurately determine the campus name, address, city, state, country, pincode, facilities, and contact details.
{$schoolInstructions}
{$infraInstructions}
{$uniFieldRules}

{$searchInstructions}

3. RETURN ONLY VALID JSON MATCHING THIS EXACT STRUCTURE (Single campus in array):
{
  "target_organisation_id": {$orgId},
  "target_organisation_name": "{$orgName}",
  "mode": "campus",
  "campuses": [
{$campusJsonSchema}
  ]
}
PROMPT;
    }

    /**
     * Dedicated Prompt for Department Only Extraction with Database Taxonomy Knowledge Injection
     */
    public function buildDepartmentOnlyPrompt(
        string $url,
        string $content,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        ?\App\Models\Campus $targetCampus = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): string {
        $orgName = $targetOrg ? $targetOrg->name : 'the Target Organisation';
        $orgTypeTitle = $targetOrg && $targetOrg->organisationType ? $targetOrg->organisationType->title : 'University / College / School';
        $orgId = $targetOrg ? $targetOrg->id : 0;
        $campusName = $targetCampus ? $targetCampus->campus_name : 'Main / Selected Campus';
        $campusId = $targetCampus ? $targetCampus->id : null;
        $campusIdJson = $campusId ? json_encode($campusId) : 'null';
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & STRUCTURED DIRECTORY:\n" . mb_substr(trim($content), 0, 80000, 'UTF-8') : "";

        // Inject Database Taxonomy Knowledge
        $taxonomy = $this->getDatabaseTaxonomyKnowledge();
        $disciplinesList = !empty($taxonomy['disciplines']) ? implode(', ', array_slice($taxonomy['disciplines'], 0, 40)) : 'Engineering, Computer Science, Management, Commerce, Science, Law, Pharmacy, Humanities, Medical, Education';
        $streamsList = !empty($taxonomy['streams']) ? implode(', ', $taxonomy['streams']) : 'Engineering & Technology, Business & Management, Sciences, Humanities & Social Sciences, Commerce & Finance, Law, Medicine';

        // Check for structured detected departments
        $detectedDeptText = "";
        if (!empty($targetNames)) {
            $formattedNames = implode("\n", array_map(fn($n, $i) => "   " . ($i + 1) . ". \"" . trim($n) . "\"", $targetNames, array_keys($targetNames)));
            $detectedDeptText = <<<TARGETED_DEPTS
=============================================================================
CRITICAL MANDATE - SPECIFIED TARGET DEPARTMENTS TO EXTRACT:
The user explicitly specified to extract ONLY the following department(s) / academic faculties:
{$formattedNames}

STRICT INSTRUCTIONS:
- You MUST create a distinct JSON object in the "departments" array ONLY for the department names listed above.
- DO NOT return or extract any other departments or schools. Return ONLY the requested items!
- For each requested department, thoroughly research and populate its details (HOD, contact, faculty count, labs, specs, etc.).
=============================================================================
TARGETED_DEPTS;
        } elseif (preg_match('/===\s*DETECTED OFFICIAL DEPARTMENTS, SCHOOLS & ACADEMIC UNITS ON WEBSITE \((\d+)\)\s*===\s*(.*?)(?=\n===|\nPRIMARY|\nPAGE ASSET|$)/s', $content, $m)) {
            $count = (int)$m[1];
            $deptList = trim($m[2]);
            $detectedDeptText = <<<DET_DEPT
MANDATORY TARGET ACADEMIC DEPARTMENTS / SCHOOLS / FACULTIES TO POPULATE ({$count} Academic Units detected from official website navigation):
{$deptList}

STRICT EXHAUSTIVE MANDATE:
- Institutions organize their academic units under various names: **Departments**, **Schools**, **Faculties**, **Institutes**, **Colleges**, **Centres**, **Divisions**, or direct **Academic Disciplines / Branches** (e.g. "School of Engineering & Technology", "Department of Computer Science", "Faculty of Law", "Institute of Biotechnology", "Civil Engineering", "Applied Mathematics").
- WHEN THE LIST SHOWS "[menu group: ...]" LABELS: the institution's own "Departments" menu group (or "Schools" / "Faculties"
  when that is what it calls them) IS the department list. Return EXACTLY one entry for EVERY item in that group, in that
  order, even when an item's name sounds like a programme (e.g. "Integrated B.Tech-MBA Program", "Integrated Teacher Education
  Programme": the institution lists it as a department), and NOTHING from any other group or without a label (Centers,
  Centres of Excellence, programmes of study, workshops) unless the admin named it. The number of departments returned must
  equal the number of items in that group. The rules below apply only when there are no menu group labels.
- THIS LIST, READ FROM THE OFFICIAL WEBSITE'S OWN MENU, IS THE COMPLETE LIST. Return one entry for each academic department,
  school or academic / research centre in it, using the name as written (you may add "Department of" in front of a bare subject
  name, e.g. "Biotechnology" -> "Department of Biotechnology").
- SKIP list entries that are not academic units: degree programmes ("M.Tech Postgraduate Program", "Integrated B.Tech-MBA Program",
  "Ph.D Doctorate Program") and service units (Central Workshop, Continuing Education, Sports, Library, Hostel).
- NEVER ADD a department that is not in this list, even if a search result, a portal or a ranking mentions one, and never split or
  merge list entries. The same website must always give the same departments.
- Department / centre type: "Academic" for departments, "Research" for research centres.
- When the website content has an "OFFICIAL DATA OF EACH DEPARTMENT" block for a department, fill that department's HOD, faculty
  count (the "(N entries)" of its Faculty file), established year, programmes, education levels and description from it.
DET_DEPT;
        } else {
            $detectedDeptText = <<<DET_DEPT
STRICT EXHAUSTIVE MANDATE (EXTRACT ALL 40 TO 100+ DEPARTMENTS/SCHOOLS):
- Institutions organize their academic units under various names: **Departments**, **Schools**, **Faculties**, **Institutes**, **Colleges**, **Centres**, **Divisions**, or direct **Academic Disciplines / Branches** (e.g. "School of Engineering", "Department of Physics", "Faculty of Law", "Institute of Biotechnology", "Civil Engineering", "Business Analytics").
- Large universities and institutions like "{$orgName}" offer programs across 40 to 100+ distinct departments and schools across all disciplines (Engineering & Technology, Management & Commerce, Basic & Applied Sciences, Law, Pharmacy, Nursing, Allied Health, Architecture, Design, Arts & Humanities, Media & Mass Communication, Agriculture, Education, etc.).
- You MUST exhaustively extract and return EVERY SINGLE active academic department, institute, school, faculty, and discipline.
- DO NOT limit the output to 10 or 20 items. Output every single department offering programs across the institution.
DET_DEPT;
        }

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
2. DEEP WEB SEARCH & COMPLETE INSTITUTIONAL AUDIT:
   - Actively search Google Search Grounding across official institutional directories, "Institutes and Schools of {$orgName}", academic faculties, admission portals, Shiksha, Collegedunia, AISHE, and NIRF disclosures.
   - Discover and extract ALL departments, schools, faculties, and institutes across the entire institution.
   - Return every single discovered department in the "departments" array without skipping or truncating.
   - EXCEPTION: when the content above gives a "DETECTED OFFICIAL DEPARTMENTS" list or the admin named the departments, that list
     is final: use search ONLY to fill the fields of those departments, never to add, rename or split departments.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
2. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract information STRICTLY AND EXCLUSIVELY from the provided primary department URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not present in the provided sources, leave it null or empty.
STRICT_URL_INSTRUCTIONS;

        // a few chosen departments get a fuller description; a whole institution's list stays short so every department fits
        $aboutLength = (!empty($targetNames) && count($targetNames) <= 8) ? '3 to 5 sentences' : '1 or 2 sentences';

        $isSchool = ($targetOrg && ($targetOrg->organisation_type_id == 4 || (isset($targetOrg->organisationType) && strtolower($targetOrg->organisationType->title) === 'school')));
        $schoolDeptInstructions = $isSchool ? <<<SCHOOL_DEPT_INSTR
- THIS INSTITUTION IS A SCHOOL (K-12). In schools, academic units are organized into:
  * Academic Wings / Levels: "Pre-Primary Wing / Kindergarten", "Primary Wing (Classes 1-5)", "Middle School Wing (Classes 6-8)", "Secondary Wing (Classes 9-10)", "Senior Secondary Wing (Classes 11-12)".
  * Subject & Activity Departments: "Department of Science", "Department of Mathematics", "Department of Social Sciences", "Department of Languages & English", "Physical Education & Sports Department", "Arts & Performing Arts Department", "Special Education & Counseling Cell".
  * For each wing/department, extract:
    - department_name (e.g. "Primary Wing", "Senior Secondary Wing", "Department of Science")
    - department_code (e.g. "PRI", "SR-SEC", "SCI", "MATH")
    - department_type ("Academic")
    - head_of_department_name (e.g. Headmistress, Wing Coordinator, or HOD)
    - head_of_department_designation (e.g. "Headmistress / Primary Wing Coordinator", "Vice Principal / Senior Wing Head")
    - faculty_count (Teacher count assigned to this wing)
    - education_levels_supported (e.g. ["Pre-Primary"], ["Primary"], ["Middle"], ["Secondary"], ["Senior Secondary"])
    - specializations_supported (e.g. ["Science", "Commerce", "Humanities"] for Senior Secondary)
SCHOOL_DEPT_INSTR
        : '';

        return <<<PROMPT
You are an expert academic faculties, colleges, schools, and university departmental research AI agent.
Your EXCLUSIVE MISSION is to research and extract ALL academic DEPARTMENTS, SCHOOLS, FACULTIES, INSTITUTES, CENTRES, DIVISIONS, and DISCIPLINES for the institution "{$orgName}" (Organisation Type: {$orgTypeTitle}, Campus: {$campusName}).
(Note: Institutions may call their units Departments, Schools, Faculties, Institutes, Colleges, Centres, Divisions, Wings, or direct Subject names. Extract ALL of them into the "departments" array).
DO NOT extract general organisation profiles, campuses, or individual courses. ONLY extract Departments.

TARGET INSTITUTION: {$orgName}
ORGANISATION TYPE: {$orgTypeTitle}
TARGET CAMPUS: {$campusName}
PRIMARY URL: {$url}{$refUrlsText}

=== PLATFORM DATABASE DOMAIN KNOWLEDGE & TAXONOMY ===
Our database contains the following standard Streams and Disciplines. Use this domain knowledge to recognize and categorize departments even if the website uses alternative phrasing:
- KNOWN STREAMS: {$streamsList}
- KNOWN DISCIPLINES: {$disciplinesList}
{$cleanContent}

=== CRITICAL EXHAUSTIVE & DEDUPLICATION MANDATE ===
1. EXHAUSTIVE EXTRACTION MANDATE:
{$detectedDeptText}
{$schoolDeptInstructions}

2. STRICT DEDUPLICATION RULE:
   - NEVER return duplicate or alias departments. Every item in the "departments" array MUST represent a unique academic department/school/wing.
   - If the sources refer to the same department under multiple variations (e.g. "Department of Physics" and "Physics"), output ONLY ONE canonical entry ("Department of Physics").
   - Merge all discovered faculty counts, lab numbers, and specializations from all sub-pages into that ONE canonical department object.

{$searchInstructions}

3. FILL EVERY FIELD THE OFFICIAL WEBSITE STATES (WHERE TO FIND EACH):
   Each department usually has its own pages: Home / About, Message of HOD (Head of Department), Faculty, Labs / Infrastructure,
   Programmes, Research / Projects / Publications, Consultancy, Placements, Contact. On JavaScript websites the same content comes
   as "data file" blocks in the website content above (e.g. ".../dept/bt/messageOfHOD", ".../dept/bt/Faculty (11 entries)"):
   treat them as the department's official pages.
   - `head_of_department_name`: the current HOD with title as written ("Prof. Asim K. Jana"); from the HOD message / Head of
     Department / Faculty page (the person marked "Head"). Never leave it empty when any page names the Head.
   - `head_of_department_designation`: exactly as written ("Professor & Head", "Associate Professor and Head").
   - `hod_appointment_type`: "Acting" only when the website says Acting / Officiating / In-charge; "Permanent" when it says Head; else null.
   - `hod_email`: the email shown with the HOD; when several are given, the HOD's role mailbox first (e.g. "hbt@nitj.ac.in").
   - `department_email` / `department_office_contact`: the department office email and phone, when listed (not a faculty member's own).
   - `department_website_url`: the department's own home page address.
   - `faculty_count`: the number of teaching faculty listed on the department's Faculty page (a data file's "(N entries)" count is
     that number). Count only faculty, not staff, scholars or students.
   - `established_year`: from "established in YYYY" in the HOD message, About or History.
   - `education_levels_supported`: from the programmes offered: B.Tech / B.Sc / BA -> "UG", M.Tech / M.Sc / MBA -> "PG", Ph.D -> "PhD", Diploma -> "Diploma".
   - `specializations_supported`: the department's M.Tech / M.Sc specialisations or named research areas.
   - `phd_supervision_available` / `research_programs_managed`: true when the department runs a Ph.D programme or lists Ph.D scholars.
   - `department_labs_count`: the number of named labs on the Labs / Infrastructure page; `specialized_labs_available`: true when
     any named specialised lab or facility is listed.
   - `research_centers_under_department`, `research_publications_count`, `funded_projects_count`, `patents_filed_count`,
     `industry_projects_count`, `classrooms_count`: only numbers the website states or lists (count listed items); never estimate.
   - `industry_collaboration_supported`: true when MoUs, consultancy or industry projects are listed.
   - `about_department`: {$aboutLength}, from the official description (vision, history, programmes, research strengths).
   - A field the official pages do not state is null (or false / [] for yes-no and lists). Never guess a name, email or number.

4. RETURN ONLY VALID JSON MATCHING THIS EXACT STRUCTURE (every key, for every department):
{
  "target_organisation_id": {$orgId},
  "target_organisation_name": "{$orgName}",
  "target_campus_id": {$campusIdJson},
  "target_campus_name": "{$campusName}",
  "mode": "department",
  "departments": [
    {
      "department_name": "Department of Computer Science and Engineering",
      "department_code": "CSE",
      "department_type": "Academic",
      "established_year": 2005,
      "discipline_area": "Engineering & Technology",
      "about_department": "Offers B.Tech, M.Tech and Ph.D programmes in Computer Science and Engineering ...",
      "head_of_department_name": "Dr. A. B. Sharma",
      "head_of_department_designation": "Professor & Head",
      "hod_appointment_type": "Permanent",
      "hod_email": "hcse@institute.ac.in",
      "department_email": "cse@institute.ac.in",
      "department_office_contact": "+91 181 269 0301",
      "department_website_url": "https://institute.ac.in/dept/cse",
      "faculty_count": 32,
      "education_levels_supported": ["UG", "PG", "PhD"],
      "specializations_supported": ["Data Science", "Information Security"],
      "is_interdisciplinary": false,
      "phd_supervision_available": true,
      "research_programs_managed": true,
      "industry_collaboration_supported": true,
      "department_labs_count": 12,
      "specialized_labs_available": true,
      "research_centers_under_department": 2,
      "research_publications_count": null,
      "funded_projects_count": 8,
      "patents_filed_count": null,
      "industry_projects_count": null,
      "classrooms_count": null,
      "department_library_section": false
    }
  ]
}
PROMPT;
    }

    /**
     * Dedicated Prompt for Course Only Extraction with Database Taxonomy Knowledge Injection
     */
    public function buildCourseOnlyPrompt(
        string $url,
        string $content,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): string {
        $orgName = $targetOrg ? $targetOrg->name : 'the Target Organisation';
        $orgTypeTitle = $targetOrg && $targetOrg->organisationType ? $targetOrg->organisationType->title : 'University / College / School';
        $orgId = $targetOrg ? $targetOrg->id : 0;
        $campusName = $targetCampus ? $targetCampus->campus_name : 'Main / Selected Campus';
        $campusId = $targetCampus ? $targetCampus->id : null;
        $campusIdJson = $campusId ? json_encode($campusId) : 'null';
        $deptName = $targetDepartment ? $targetDepartment->department_name : 'All Departments / Selected Department';
        $deptId = $targetDepartment ? $targetDepartment->id : null;
        $deptIdJson = $deptId ? json_encode($deptId) : 'null';

        $isSchool = ($targetOrg && ($targetOrg->organisation_type_id == 4 || (isset($targetOrg->organisationType) && strtolower($targetOrg->organisationType->title) === 'school')));

        if ($isSchool) {
            return $this->buildSchoolCourseOnlyPrompt($url, $content, $referenceUrls, $targetOrg, $targetCampus, $targetDepartment, $searchGoogle, $targetNames);
        }

        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & STRUCTURED DIRECTORY:\n" . mb_substr(trim($content), 0, 250000, 'UTF-8') : "";

        // Inject Database Taxonomy Knowledge
        $taxonomy = $this->getDatabaseTaxonomyKnowledge();
        $disciplinesList = !empty($taxonomy['disciplines']) ? implode(', ', array_slice($taxonomy['disciplines'], 0, 40)) : 'Computer science and Engineering, Mechanical engineering, Civil Engineering, Electrical Engineering, Business Administration, Commerce, Biotechnology, Physics, Chemistry, Mathematics, Law';
        $streamsList = !empty($taxonomy['streams']) ? implode(', ', $taxonomy['streams']) : 'Engineering and Technology, Business & Management, Sciences, Humanities & Social Sciences, Commerce & Finance, Law, Medicine';
        $programLevelsList = !empty($taxonomy['program_levels']) ? implode(', ', $taxonomy['program_levels']) : 'Undergraduate (UG), Postgraduate (PG), Diploma, Ph.D, Certificate';

        // Check for structured detected courses from crawling
        $detectedCourseText = "";
        if (!empty($targetNames)) {
            $formattedNames = implode("\n", array_map(fn($n, $i) => "   " . ($i + 1) . ". \"" . trim($n) . "\"", $targetNames, array_keys($targetNames)));
            $detectedCourseText = <<<TARGETED_COURSES
=============================================================================
CRITICAL MANDATE - SPECIFIED TARGET COURSES TO EXTRACT:
The user explicitly specified to extract ONLY the following course(s) / degree program(s):
{$formattedNames}

STRICT INSTRUCTIONS:
- You MUST create a distinct JSON object in the "courses" array ONLY for the course names listed above.
- DO NOT return or extract any other courses not on this list. Return ONLY the requested items!
- For each requested course, thoroughly research and extract: exact course name, duration, annual fees, total fees, admission fee, eligibility criteria, admission process, entrance exams, program level, stream, and discipline.
- Every course object in the "courses" array MUST have:
  * "department_name": "{$deptName}"
  * "campus_name": "{$campusName}"
=============================================================================
TARGETED_COURSES;
        } elseif (preg_match('/===\s*DETECTED OFFICIAL DEGREE COURSES & PROGRAMS ON WEBSITE \((\d+)\)\s*===\s*(.*?)(?=\n===|\nPRIMARY|\nPAGE ASSET|$)/s', $content, $m)) {
            $totalCount = (int)$m[1];
            $rawList = trim($m[2]);
            $lines = array_values(array_filter(array_map('trim', explode("\n", $rawList))));

            $deptKeywords = [];
            if ($targetDepartment && !empty($targetDepartment->department_name)) {
                $rawD = strtolower($targetDepartment->department_name);
                $cleanD = preg_replace('/\b(department|school|faculty|institute|college|centre|center|division|of|and|&|the|in|studies|program|programs)\b/i', ' ', $rawD);
                $deptKeywords = array_values(array_filter(array_map('trim', explode(' ', $cleanD)), fn($w) => strlen($w) >= 3));
                if (str_contains($rawD, 'agri')) {
                    $deptKeywords[] = 'agri';
                    $deptKeywords[] = 'horticult';
                    $deptKeywords[] = 'agronom';
                }
            }

            $targetDeptCourses = [];
            $otherCourses = [];
            foreach ($lines as $line) {
                $isDeptMatch = false;
                if (!empty($deptKeywords)) {
                    $lowerLine = strtolower($line);
                    foreach ($deptKeywords as $kw) {
                        if (str_contains($lowerLine, $kw)) {
                            $isDeptMatch = true;
                            break;
                        }
                    }
                }
                if ($isDeptMatch) {
                    $targetDeptCourses[] = $line;
                } else {
                    $otherCourses[] = $line;
                }
            }

            $detectedCourseText = "DETECTED DEGREE COURSES FROM OFFICIAL WEBSITE CRAWL ({$totalCount} Total Programs Discovered across site):\n";
            if (!empty($targetDeptCourses)) {
                $detectedCourseText .= "--- SPECIFIC TO TARGET DEPARTMENT '{$deptName}' (" . count($targetDeptCourses) . " Programs) ---\n" . implode("\n", array_slice($targetDeptCourses, 0, 80)) . "\n\n";
            }
            if (!empty($otherCourses)) {
                $detectedCourseText .= "--- OTHER ACADEMIC OFFERINGS ON WEBSITE (" . count($otherCourses) . " Programs) ---\n" . implode("\n", array_slice($otherCourses, 0, 100)) . "\n";
            }

            $detectedCourseText .= <<<DET_COURSE

MANDATORY COMPLETE & EXHAUSTIVE COURSE GENERATION MANDATE:
- Target Department: "{$deptName}" (Organisation: "{$orgName}", Campus: "{$campusName}").
- If this department/faculty offers 20, 30, 40, 50, 60 or more distinct degrees, streams, programs, or specializations across Undergraduate (UG), Postgraduate (PG), Doctoral (Ph.D.), and Diploma/Certificate levels:
  YOU MUST EXTRACT AND GENERATE A SEPARATE JSON OBJECT IN THE "courses" ARRAY FOR EVERY SINGLE ONE!
- DO NOT STOP AT 15 OR 20 COURSES. If there are 40 or 50 courses, return ALL 40 or 50 courses!
- DO NOT summarize, combine, or group distinct specializations (e.g. M.Sc. Agronomy, M.Sc. Soil Science, M.Sc. Plant Pathology, Ph.D. Agronomy, Ph.D. Horticulture MUST EACH BE SEPARATE JSON OBJECTS).
- DO NOT use ellipsis (...) or omit programs.
- To ensure all 50+ courses fit comfortably within output limits, write concise 2-3 sentence overviews and eligibility summaries for each course.
- Every course object in the "courses" array MUST belong to:
  * "department_name": "{$deptName}"
  * "campus_name": "{$campusName}"
DET_COURSE;
        } else {
            $detectedCourseText = <<<DET_COURSE
MANDATORY COMPLETE & EXHAUSTIVE COURSE GENERATION MANDATE:
- Target Department: "{$deptName}" (Organisation: "{$orgName}", Campus: "{$campusName}").
- Inspect the webpage's "Programs Offered", "Courses Offered", or "Academics" sections very carefully.
- Extract ALL programs and courses offered by "{$orgName}" (Campus: {$campusName}, Department: {$deptName}) across all levels:
  * Undergraduate (UG): B.Sc / B.Tech / BBA / B.Com / B.A. / MBBS / etc.
  * Postgraduate (PG): M.Sc / M.Tech / MBA / M.Com / M.A. / MD / etc. (every distinct specialization must be a separate object)
  * Doctoral (Ph.D): every distinct discipline/research area must be a separate object
  * Diplomas & Certificates: every distinct program
- If there are 25, 30, 40, 50 or more programs, output EVERY SINGLE ONE. DO NOT STOP AT 15 OR 20.
- Every course object in the "courses" array MUST have:
  * "department_name": "{$deptName}"
  * "campus_name": "{$campusName}"
DET_COURSE;
        }

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
2. SEARCH GROUNDING & ACCURACY:
   - Actively use Google Search Grounding to verify full course catalogues, official syllabus brochures, fee tables, admission portals, and institutional prospectus PDFs.
   - If specific fees, eligibility, or entrance exams are not on the primary page, find verified data from the official admission prospectus or reliable institutional portals.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
2. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract all course information, fees, entrance exams, eligibility, and placements directly from the provided PRIMARY WEBSITE CONTENT and AUTO-FETCHED LINKED PAGES (including Fee Structure tables and Degree Program pages).
   - Carefully compute and populate `fees`, `total_fees`, `admission_fee`, `annual_fee_range`, `entrance_exams`, and `placement_details` from the provided tables and pages.
   - Do NOT leave fee fields or entrance exam fields empty when fee structure tables or details are present in the provided text.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert educational admissions, academic programs, and curriculum research AI agent.
Your EXCLUSIVE MISSION is to perform an in-depth, exhaustive extraction of ALL COURSES, PROGRAMS, SPECIALIZATIONS, and CURRICULA offered by "{$orgName}" (Organisation Type: {$orgTypeTitle}, Campus: {$campusName}, Department: {$deptName}).
DO NOT extract organisation overviews, campuses, or department profiles. ONLY extract Courses and Programs.
(Note: If this institution is a School, extract school academic programs, grades/classes, streams, and curriculum offerings such as CBSE Class 11-12 Science/Commerce, IB Diploma Programme, IGCSE, Secondary School).

TARGET INSTITUTION: {$orgName}
ORGANISATION TYPE: {$orgTypeTitle}
TARGET CAMPUS: {$campusName}
TARGET DEPARTMENT: {$deptName}
PRIMARY URL: {$url}{$refUrlsText}

=== PLATFORM DATABASE DOMAIN KNOWLEDGE & TAXONOMY ===
Map each extracted course to our platform standard taxonomies:
- PROGRAM LEVELS: {$programLevelsList}
- STREAMS: {$streamsList}
- DISCIPLINES: {$disciplinesList}
{$cleanContent}

=== CRITICAL EXHAUSTIVE & DEDUPLICATION MANDATE ===
1. EXHAUSTIVE COVERAGE - EXTRACT ALL PROGRAM OFFERINGS:
{$detectedCourseText}

2. STRICT DEDUPLICATION RULE:
   - NEVER return duplicate courses or duplicate degree programs. Every item in the "courses" array MUST be unique.
   - DO NOT create multiple entries for the same degree under different names/abbreviations (e.g., do NOT output both "B.Tech CSE" and "Bachelor of Technology in Computer Science and Engineering" - output only one canonical, fully populated object).
   - If a degree offers multiple specializations (e.g. "M.Sc. Ag. (Agronomy)" and "M.Sc. Ag. (Soil Science)"), output each distinct specialization as its own separate JSON object so no specialization is lost.


3. FEE STRUCTURE & FINANCIAL EXTRACTION MANDATE:
   - Carefully inspect all AUTO-FETCHED INTERNAL LINKED PAGES and AUTO-FETCHED DEDICATED FEE STRUCTURE PAGES provided in the scraped context above.
   - For every course extracted, you MUST populate:
     * `fees`: Annual or Per-Year Tuition/Academic Fee (e.g. "₹ 2,20,000 / Year" or "₹ 1,40,700 / Semester (₹ 2,81,400 / Year)").
     * `total_fees`: Numerical integer total course fee for the complete duration (e.g. 880000 or 1125600).
     * `admission_fee`: One-time admission/enrollment/caution deposit fee (e.g. "25000" or "10000").
     * `annual_fee_range`: Text range representation (e.g. "₹ 2.5 - 3.0 Lakhs / Year").
   - If fees vary with 12th/JEE scholarships, use the standard baseline 1st year fee or annual fee before scholarship.
   - Do NOT leave fee fields blank when fee tables or fee links are present in the provided webpage text or reference sources.

{$searchInstructions}

4. CONCISE, PROFESSIONAL WRITING:
   - `overview`: Write a concise 2-3 sentence overview explaining core curriculum focus, lab tools, and career pathways.
   - `eligibility`: State entry requirements (e.g. "10+2 with min 60% in PCM/CS").
   - `admission_process`: Step-by-step admission route.
   - `placement_details`: Key career stats and top recruiters.

5. RETURN ONLY VALID JSON MATCHING THIS EXACT STRUCTURE:
{
  "target_organisation_id": {$orgId},
  "target_organisation_name": "{$orgName}",
  "target_campus_id": {$campusIdJson},
  "target_campus_name": "{$campusName}",
  "target_department_id": {$deptIdJson},
  "target_department_name": "{$deptName}",
  "mode": "course",
  "courses": [
    {
      "course_name": "Bachelor of Technology in Computer Science and Engineering (Artificial Intelligence & Machine Learning)",
      "short_name": "B.Tech CSE (AI & ML)",
      "program_level": "Undergraduate",
      "stream": "Engineering and Technology",
      "discipline": "Computer science and Engineering",
      "specialization": "Artificial Intelligence & Machine Learning",
      "duration": "4 Years",
      "mode": "Regular",
      "fees": "₹ 2,20,000 / Year",
      "total_fees": 880000,
      "annual_fee_range": "₹ 2.0 - 2.5 Lakhs / Year",
      "admission_fee": "25000",
      "rating": "4.6",
      "roi": "High",
      "entrance_exams": "JEE Main, CUET, State CET, Institution Entrance Test",
      "eligibility": "Passed 10+2 examination with Physics and Mathematics as compulsory subjects along with Chemistry/CS with at least 60% marks.",
      "admission_process": "Qualify in JEE Main / State CET followed by centralized counseling and document verification.",
      "placement_details": "Average package: 8.2 LPA, Highest package: 35 LPA. Top recruiters: Amazon, Microsoft, Infosys, TCS, Adobe, Wipro.",
      "installment_available": true,
      "scholarship_available": true,
      "refund_policy_available": true,
      "provisional_admission": true,
      "overview": "The B.Tech in Computer Science and Engineering with specialization in AI & ML is a 4-year undergraduate program designed to equip students with deep knowledge of machine learning algorithms, deep learning, neural networks, natural language processing, and big data technologies. Students gain practical experience through dedicated AI research labs and capstone industry projects."
    }
  ]
}
PROMPT;
    }

    /**
     * Dedicated Prompt for School Course / Class / Program Only Extraction
     */
    public function buildSchoolCourseOnlyPrompt(
        string $url,
        string $content,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        ?\App\Models\Campus $targetCampus = null,
        ?\App\Models\Department $targetDepartment = null,
        bool $searchGoogle = true,
        array $targetNames = []
    ): string {
        $orgName = $targetOrg ? $targetOrg->name : 'the Target School';
        $orgTypeTitle = 'School';
        $orgId = $targetOrg ? $targetOrg->id : 0;
        $campusName = $targetCampus ? $targetCampus->campus_name : 'Main / Selected School Campus';
        $campusId = $targetCampus ? $targetCampus->id : null;
        $campusIdJson = $campusId ? json_encode($campusId) : 'null';
        $deptName = $targetDepartment ? $targetDepartment->department_name : 'All Wings / Selected Wing';
        $deptId = $targetDepartment ? $targetDepartment->id : null;
        $deptIdJson = $deptId ? json_encode($deptId) : 'null';

        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & STRUCTURED DIRECTORY:\n" . substr(trim($content), 0, 60000) : "";

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
2. SEARCH GROUNDING & ACCURACY:
   - Actively use Google Search Grounding to verify full school curriculum brochures, fee structure tables, admission guides, and school disclosure documents for "{$orgName}".
   - Extract verified annual fees, admission fees, student-teacher ratios, boards, and grade ranges.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
2. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract all academic offerings, grades, and classes directly from the provided PRIMARY WEBSITE CONTENT.
   - Do NOT search Google or fabricate data. If any field is not found, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        $targetSchoolClassesMandate = "";
        if (!empty($targetNames)) {
            $formattedNames = implode("\n", array_map(fn($n, $i) => "   " . ($i + 1) . ". \"" . trim($n) . "\"", $targetNames, array_keys($targetNames)));
            $targetSchoolClassesMandate = <<<TARGETED_SCHOOL_CLASSES
=============================================================================
CRITICAL MANDATE - SPECIFIED TARGET SCHOOL CLASSES / CURRICULUMS TO EXTRACT:
The user explicitly specified to extract ONLY the following class(es) / curriculum program(s):
{$formattedNames}

STRICT INSTRUCTIONS:
- You MUST create a distinct JSON object in the "courses" array ONLY for the school classes/curriculums listed above.
- DO NOT return any other classes. Return ONLY the requested items!
=============================================================================
TARGETED_SCHOOL_CLASSES;
        }

        return <<<PROMPT
You are an expert K-12 school curriculum and admissions research AI agent.
Your EXCLUSIVE MISSION is to perform an in-depth extraction of SCHOOL ACADEMIC PROGRAMS, CLASSES, GRADES, and CURRICULUMS offered by "{$orgName}" (Campus: {$campusName}, Wing: {$deptName}).
{$targetSchoolClassesMandate}

TARGET SCHOOL: {$orgName}
TARGET CAMPUS: {$campusName}
TARGET WING: {$deptName}
PRIMARY URL: {$url}{$refUrlsText}
{$cleanContent}

=== CRITICAL RESEARCH & EXTRACTION MANDATE ===
1. SCHOOL ACADEMIC PROGRAMS COVERAGE:
- Inspect the webpage for all grades, classes, and academic streams offered:
  * Pre-Primary (Nursery, LKG, UKG / Early Years / Kindergarten)
  * Primary School (Classes 1 to 5 / PYP)
  * Middle School (Classes 6 to 8 / MYP)
  * Secondary School (Classes 9 and 10 - CBSE, ICSE, or State Board)
  * Senior Secondary (Classes 11 and 12 - Science Stream, Commerce Stream, Humanities / Arts Stream)
  * International programs (IB Diploma Programme, Cambridge IGCSE, Cambridge Primary/Lower Secondary)
- Return distinct objects in the "courses" array for EACH unique curriculum / class / stream offering.

2. DETAILED SCHOOL & FEE ATTRIBUTES:
- academic_unit_name: Full descriptive class/program name (e.g. "CBSE Senior Secondary (Classes 11 & 12 - Science Stream)")
- course_name: Same as academic_unit_name
- school_type: "Day School" | "Boarding School" | "Day-cum-Boarding"
- education_board: "CBSE" | "ICSE" | "State Board" | "IB" | "IGCSE" | "Cambridge" | "Other"
- board_affiliation_number: string or empty
- grade_range: string (e.g. "Class 11 to 12", "Pre-Primary to Class 5", "Class 6 to 10")
- medium_of_instruction: string (e.g. "English")
- streams_offered: array of strings (e.g. ["Science"], ["Commerce"], ["Humanities"])
- fees: Annual or Per-Year Tuition Fee (e.g. "₹ 1,10,000 / Year")
- total_fees: Integer annual or full-level tuition fee (e.g. 110000)
- annual_fee_range: string (e.g. "₹ 1.0 - 1.2 Lakhs / Year")
- admission_fee: string one-time admission charge (e.g. "25000")
- fee_payment_frequency: "Quarterly" | "Monthly" | "Annually" | "Half-Yearly"
- student_strength: string total students (e.g. "350 Students")
- total_teachers: string count of teachers
- student_teacher_ratio: string (e.g. "15:1")
- average_class_size: string (e.g. "30")
- average_board_result_percentage: string (e.g. "95.5%")
- highest_score: string (e.g. "99.2%")
- distinction_percentage: string (e.g. "70%")
- remedial_classes_available: boolean
- special_educator_available: boolean
- school_counsellor_available: boolean
- olympiad_participation: boolean
- competitive_exam_preparation_support: boolean
- parent_app_available: boolean
- attendance_tracking_available: boolean
- arts_music_programs_available: boolean
- transport_available: boolean
- transport_fee: boolean
- hostel_available: boolean
- hostel_fee: boolean
- installment_available: boolean
- scholarship_available: boolean
- eligibility: entry requirements
- admission_process: registration and assessment process
- overview: concise 2-3 sentence overview of academic focus and activities

{$searchInstructions}

3. RETURN ONLY VALID JSON MATCHING THIS EXACT STRUCTURE:
{
  "target_organisation_id": {$orgId},
  "target_organisation_name": "{$orgName}",
  "target_campus_id": {$campusIdJson},
  "target_campus_name": "{$campusName}",
  "target_department_id": {$deptIdJson},
  "target_department_name": "{$deptName}",
  "mode": "course",
  "courses": [
    {
      "academic_unit_name": "CBSE Senior Secondary (Classes 11 & 12 - Science Stream)",
      "course_name": "CBSE Senior Secondary (Classes 11 & 12 - Science Stream)",
      "school_type": "Day School",
      "education_board": "CBSE",
      "board_affiliation_number": "",
      "grade_range": "Class 11 to 12",
      "medium_of_instruction": "English",
      "streams_offered": ["Science"],
      "fees": "₹ 1,10,000 / Year",
      "total_fees": 220000,
      "annual_fee_range": "₹ 1.0 - 1.2 Lakhs / Year",
      "admission_fee": "25000",
      "fee_payment_frequency": "Quarterly",
      "student_strength": "300",
      "total_teachers": "18",
      "student_teacher_ratio": "16:1",
      "average_class_size": "30",
      "average_board_result_percentage": "95.5%",
      "highest_score": "98.8%",
      "distinction_percentage": "70%",
      "remedial_classes_available": true,
      "special_educator_available": true,
      "school_counsellor_available": true,
      "olympiad_participation": true,
      "competitive_exam_preparation_support": true,
      "parent_app_available": true,
      "attendance_tracking_available": true,
      "arts_music_programs_available": true,
      "transport_available": true,
      "transport_fee": true,
      "hostel_available": false,
      "hostel_fee": false,
      "installment_available": true,
      "scholarship_available": true,
      "eligibility": "Pass in Class 10 with minimum 75% aggregate in Science and Mathematics.",
      "admission_process": "Online registration, document evaluation, entrance aptitude test and interview.",
      "overview": "Senior Secondary Science stream with Physics, Chemistry, Mathematics, Biology, and Computer Science preparing students for CBSE Board exams, JEE, and NEET."
    }
  ]
}
PROMPT;
    }

    protected function formatReferenceUrlsText(array $referenceUrls): string
    {
        if (empty($referenceUrls)) {
            return '';
        }
        return "\nADDITIONAL REFERENCE URLS PROVIDED BY ADMIN:\n" . implode("\n", array_map(fn($u) => "- " . $u, $referenceUrls)) . "\n";
    }

    /**
     * Specialized Prompt for Mode 2: Campuses, Departments, and Courses for an existing Target Organisation
     */
    public function buildCampusesAndCoursesPrompt(
        string $url,
        string $content,
        string $orgTypeTitle,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        bool $searchGoogle = true,
        int $orgTypeId = 0
    ): string {
        $orgName = $targetOrg ? $targetOrg->name : 'the Selected Institution';
        $orgShort = $targetOrg ? $targetOrg->short_name : '';
        $orgSite = $targetOrg ? $targetOrg->official_website : $url;
        $orgId = $targetOrg ? $targetOrg->id : 0;
        if ($orgTypeId === 0 && $targetOrg) {
            $orgTypeId = (int)$targetOrg->organisation_type_id;
        }

        $isSchool = ($orgTypeId === 4 || str_contains(strtolower($orgTypeTitle), 'school') || ($targetOrg && ($targetOrg->organisation_type_id == 4 || (isset($targetOrg->organisationType) && str_contains(strtolower($targetOrg->organisationType->title), 'school')))));
        $masterFacilityNames = $this->getMasterFacilityNames();
        $masterFacilitiesJson = json_encode($masterFacilityNames);

        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & REFERENCE PREVIEW:\n" . substr(trim($content), 0, 10000) : "";

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. DEEP WEB SEARCH & FACT VERIFICATION:
   - The institution "{$orgName}" already exists in our database. DO NOT focus on basic organisation identity fields.
   - Carefully inspect the PRIMARY URL and any ADDITIONAL REFERENCE URLS provided above.
   - If courses, fee structures, eligibility criteria, campus details, or department information are missing or incomplete on the provided URLs, actively search Google Search Grounding, official admission portals, academic catalogues, Shiksha, Collegedunia, Wikipedia, and brochure PDFs for "{$orgName}" to discover all available physical campuses, academic faculties, and degree programs.
   - Campus Facilities: Extract ALL facilities matching: {$masterFacilitiesJson}. Do not limit to only 2 or 3 facilities!
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - The institution "{$orgName}" already exists in our database. DO NOT focus on basic organisation identity fields.
   - Extract information STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any information is missing from the provided sources, leave it null or empty.
STRICT_URL_INSTRUCTIONS;

        $campusJsonTemplate = $isSchool ? <<<SCHOOL_CAMPUS_JSON
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "school_type": ["Day School", "Co-ed Boarding Schools", "Boarding School With Integrated Coaching"],
      "brand_type": "Independent",
      "established_year": 2005,
      "city": "Bengaluru",
      "state": "Karnataka",
      "country": "India",
      "pincode": "562106",
      "full_address": "Chikkahagade Cross, Chandapura - Anekal Main Road, Bengaluru, Karnataka 562106",
      "google_map_url": "https://maps.google.com/?q=School+Campus+Bangalore",
      "location_type": "Urban",
      "udise_code": "29200100101",
      "affiliation_board": "CBSE",
      "campus_area_acres": 15.5,
      "campus_area_unit": "Acres",
      "classrooms_count": 60,
      "smart_classrooms": true,
      "target_classes": ["6", "7", "8", "9", "10", "11", "12"],
      "about_institute": "Overview of the school branch, curriculum, holistic pedagogy, and academic excellence.",
      "facilities": ["Classrooms", "Laboratories", "Library", "Sports", "Cafeteria", "Auditorium", "Wifi", "I.T Infrastructure", "Medical/Hospital", "Transport Facility", "Drinking Water", "Indoor Games", "Gym", "Meals", "Dancing", "Debate", "Drama"],
      "transport_available": true,
      "bus_routes": ["Route 1 - City Center", "Route 2 - North Sector"],
      "gps_enabled_buses": true,
      "bus_fleet_size": 20,
      "laboratories_count": 6,
      "science_labs_available": true,
      "computer_labs_available": true,
      "playground_available": true,
      "library_available": true,
      "digital_library_access": true,
      "hostel_available": false,
      "hostel_type": "",
      "hostel_capacity": 0,
      "food_facility": "Cafeteria & Dining Hall",
      "medical_facility_available": true,
      "sports_facilities": ["Playground", "Basketball Court", "Football Field", "Cricket Pitch", "Table Tennis", "Chess", "Badminton"],
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "visitor_management_system": true,
      "campus_email": "principal@school.edu.in",
      "campus_website": "https://school.edu.in",
      "campus_contact_numbers": [
        "+91 80 4619 9000",
        "+91 80 4619 9001"
      ],
      "facebook_url": "https://facebook.com/school",
      "instagram_url": "https://instagram.com/school",
      "linkedin_url": "https://linkedin.com/school",
      "youtube_url": "https://youtube.com/@school",
      "twitter_url": "https://twitter.com/school",
      "headmaster_principal": "Dr. Sunita Sharma",
      "total_appointed_teachers": 65,
      "male_staff": 25,
      "female_staff": 40,
      "total_enrolled_students": 1400,
      "enrolled_boys": 750,
      "enrolled_girls": 650,
      "pupil_teacher_ratio": "22:1",
      "class_profile": [
        {
          "year": 2024,
          "total_students": 1400,
          "total_faculty": 65,
          "total_male_students": 750,
          "total_female_students": 650,
          "total_outside_state": 45
        }
      ],
      "school_classes": [
        {
          "class_name": "Class 1",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹45,000/yr",
          "admission_process": "Age 6+ criteria, registration form, interaction",
          "exam_preparation": "Foundation learning and mental maths"
        },
        {
          "class_name": "Class 11",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹75,000/yr",
          "admission_process": "Class 10 board score evaluation, interaction",
          "exam_preparation": "Board preparation, Olympiads and competitive guidance"
        }
      ],
      "reviews": [
        {
          "reviewer_name": "Ramesh Kumar",
          "reviewer_type": "Parent",
          "rating": 5,
          "date": "2024",
          "title": "Excellent academic support and nurturing environment",
          "comment": "Dedicated teachers, strong sports facilities and great focus on individual student development."
        }
      ],
      "events_and_activities": [
        {
          "title": "Annual Sports Day",
          "category": "Sports",
          "date": "November 2024",
          "description": "Inter-house athletics track events, football tournament, and cultural demonstrations.",
          "images": []
        }
      ],
      "alumni_details": "Vibrant alumni network with graduates studying at top universities worldwide.",
      "notable_alumni": [
        {
          "name": "Dr. Anjali Verma",
          "batch": "Batch of 2016",
          "profession": "Doctor / Researcher",
          "testimonial": "The foundational schooling and encouraging teachers helped shape my career."
        }
      ],
      "clubs_and_committees": [
        {
          "name": "Eco & Science Club",
          "type": "Student Club",
          "coordinator": "Senior Science Teacher",
          "description": "Active student club focusing on environmental awareness, science exhibitions, and robotics."
        }
      ],
      "faqs": [
        {
          "question": "What is the admission procedure?",
          "answer": "Parents can apply online through the official school admission portal followed by document submission and interaction."
        }
      ]
    }
SCHOOL_CAMPUS_JSON
        : <<<UNI_CAMPUS_JSON
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "established_year": 2005,
      "city": "Bengaluru",
      "state": "Karnataka",
      "country": "India",
      "pincode": "562106",
      "full_address": "Chikkahagade Cross, Chandapura - Anekal Main Road, Bengaluru, Karnataka",
      "google_map_url": "https://maps.google.com/?q=Alliance+University+Bangalore",
      "nearest_transport_hub": "Electronic City Metro / Chandapura Bus Stand",
      "campus_area_acres": 55,
      "academic_blocks_count": 6,
      "classrooms_count": 80,
      "smart_classrooms": true,
      "laboratories_count": 30,
      "library_available": true,
      "digital_library_access": true,
      "hostel_available": true,
      "hostel_type": "Both",
      "hostel_capacity": 2500,
      "medical_facility_available": true,
      "sports_facilities": [
        "Cricket Ground",
        "Football Turf",
        "Basketball Court",
        "Indoor Gymnasium",
        "Badminton Court"
      ],
      "transport_available": true,
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "campus_email": "campus@alliance.edu.in",
      "campus_contact_numbers": [
        "+91 80 4619 9000"
      ]
    }
UNI_CAMPUS_JSON;

        return <<<PROMPT
You are an expert higher education data extraction and research AI agent.
Your PRIMARY GOAL is to perform comprehensive, verified research and extract all physical CAMPUSES, academic DEPARTMENTS / FACULTIES, and ACADEMIC COURSES / DEGREES offered by the institution "{$orgName}".

TARGET INSTITUTION: {$orgName}
SHORT NAME: {$orgShort}
OFFICIAL SITE: {$orgSite}
PRIMARY URL: {$url}{$refUrlsText}
ORGANISATION TYPE: {$orgTypeTitle}
{$cleanContent}

CRITICAL RESEARCH & WRITING INSTRUCTIONS:
{$searchInstructions}
2. ORIGINAL & POLISHED DESCRIPTIONS (NO COPY-PASTE):
   - DO NOT copy-paste raw text or boilerplate disclaimers from websites.
   - Synthesize, summarize, and write original, clear, informative, professional, and SEO-friendly summaries in your own words for:
     * `about_department`: 1-2 paragraphs detailing the department's academic philosophy, faculty expertise, lab infrastructure, and focus areas.
     * `overview` (Course Overview): 1-2 engaging paragraphs explaining the degree curriculum, industry relevance, career pathways, and learning outcomes.
     * `eligibility`: Clear, concise criteria (e.g. "10+2 with minimum 50% aggregate marks in PCM from a recognized board").
     * `admission_process`: Clear step-by-step summary (e.g. "Online application followed by entrance exam score evaluation and personal interview").
     * `placement_details`: Comprehensive summary including average & highest package, top recruiters, and industry domains.
3. STRUCTURE & LINKING:
   - Link each course to its respective campus and department name.
   - If exact fees or dates are not publicly listed, provide accurate estimates/ranges based on verified sources or standard fees for this institution.
4. RETURN FORMAT:
   - Return ONLY valid, parseable JSON matching EXACTLY this structure:

{
  "target_organisation_id": {$orgId},
  "target_organisation_name": "{$orgName}",
  "campuses": [
{$campusJsonTemplate}
  ],
  "departments": [
    {
      "department_name": "Alliance School of Business",
      "department_code": "ASOB",
      "department_type": "Academic",
      "established_year": 2010,
      "head_of_department_name": "Dr. Ray Titus",
      "head_of_department_designation": "Dean & Professor of Marketing",
      "hod_email": "dean.asob@alliance.edu.in",
      "faculty_count": 45,
      "discipline_area": "Management & Business Administration",
      "specializations_supported": [
        "Marketing",
        "Finance",
        "Operations",
        "Human Resource Management",
        "Business Analytics"
      ],
      "education_levels_supported": [
        "Undergraduate",
        "Postgraduate",
        "Doctoral (Ph.D)"
      ],
      "department_labs_count": 4,
      "research_publications_count": 180,
      "funded_projects_count": 8,
      "patents_filed_count": 2,
      "phd_supervision_available": true,
      "industry_collaboration_supported": true,
      "is_interdisciplinary": true,
      "specialized_labs_available": true,
      "about_department": "Alliance School of Business is recognized for excellence in management education, emphasizing case-based pedagogy, corporate mentorship, global student exchange, and cutting-edge business research."
    }
  ],
  "courses": [
    {
      "course_name": "Master of Business Administration",
      "short_name": "MBA",
      "program_level": "Postgraduate",
      "department_name": "Alliance School of Business",
      "campus_name": "Main Campus",
      "stream": "Management",
      "discipline": "Business Administration",
      "specialization": "Business Analytics & Marketing",
      "duration": "2 Years",
      "mode": "Regular",
      "fees": "750000",
      "total_fees": "1500000",
      "annual_fee_range": "₹7,50,000 - ₹8,00,000",
      "admission_fee": "50000",
      "installment_available": true,
      "scholarship_available": true,
      "refund_policy_available": true,
      "roi": "High",
      "eligibility": "Bachelor's degree in any discipline with minimum 50% aggregate marks (45% for reserved categories).",
      "admission_process": "National entrance score (CAT/MAT/XAT/GMAT/AMAT) followed by Alliance Selection Process (Oral Presentation & Personal Interview).",
      "entrance_exams": "CAT, MAT, XAT, GMAT, NMAT, CMAT",
      "placement_details": "Average package ₹8.5 LPA, highest domestic package ₹21 LPA with 600+ recruiting partners including Deloitte, KPMG, Amazon, and EY.",
      "rating": "4.6",
      "overview": "The MBA program at Alliance University offers a globally benchmarked curriculum designed to develop strategic decision-making, ethical leadership, and data-driven management skills through experiential learning and corporate internships."
    }
  ]
}
PROMPT;
    }

    /**
     * Specialized Prompt for Mode 1: Organisation Profile Auto-Creation ONLY
     */
    public function buildOrganisationOnlyPrompt(
        string $url,
        string $content,
        string $orgTypeTitle,
        int $orgTypeId = 1,
        array $referenceUrls = [],
        bool $searchGoogle = true
    ): string {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $cleanContent = !empty(trim($content)) ? "\nPRIMARY WEBSITE CONTENT & REFERENCE PREVIEW:\n" . substr(trim($content), 0, 12000) : "";
        $legalInstructions = $this->organisationLegalInstructions($searchGoogle);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. DEEP WEB SEARCH & FACT VERIFICATION (GOOGLE GROUNDING):
   - Carefully inspect the PRIMARY URL and any ADDITIONAL REFERENCE URLS (e.g. Wikipedia, NAAC, NIRF) provided above.
   - If ANY institutional details (e.g. Established year, Ownership Type, University Type, University Category, Levels Offered, UGC/AICTE approval, NAAC grade & cycle, NIRF ranking, Chancellor/VC names, Logo URL, Cover Image URL, managing trust, official contacts) are NOT found in the provided preview text, ACTIVELY USE GOOGLE SEARCH GROUNDING, official regulatory directories (UGC, AICTE, NAAC, NIRF, AISHE), Wikipedia, and authoritative public educational portals to find the real verified facts. DO NOT LEAVE THEM BLANK.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Carefully inspect the PRIMARY URL and any ADDITIONAL REFERENCE URLS provided above.
   - Extract institutional details STRICTLY AND EXCLUSIVELY from the provided preview text and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided content, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert higher education data extraction and research AI agent.
Your PRIMARY GOAL is to perform comprehensive, verified research and extract institutional profile data for the educational institution at:
PRIMARY OFFICIAL URL: {$url}{$refUrlsText}
ORGANISATION TYPE: {$orgTypeTitle}

=== CRITICAL EXTRACTION SCOPE: ORGANISATION PROFILE ONLY ===
Extract ONLY the institutional profile for the "organisation" object.
{$cleanContent}

CRITICAL RESEARCH & WRITING INSTRUCTIONS:
{$searchInstructions}
2. STRICT ENUM VALUE MATCHING (CRITICAL FOR DATABASE MAPPING):
   - `university_type`: STRICT ENUM. Must be EXACTLY ONE of: "Central", "State", "Deemed", "Private", "International", "Institution of National Importance (Autonomous)".
     * NOTE: If it is an Institution of National Importance by Act of Parliament (IITs, IIMs, AIIMS, NITs, IISERs...), return "Institution of National Importance (Autonomous)".
     * NOTE: If the institution is a Deemed-to-be-University (e.g. Thapar, BITS Pilani, NMIMS, Amrita, Manipal), return "Deemed".
     * If it is a State Private University, return "Private".
     * If it is a State Public University, return "State".
     * If it is a Central University, return "Central".
   - `ownership_type`: STRICT ENUM. Must be EXACTLY ONE of: "Government", "Private", "Trust", "Minority".
     * NOTE: For private or trust-founded institutions (e.g. Thapar Educational Trust), return "Private" or "Trust".
   - `university_category`: STRICT ENUM. Must be EXACTLY ONE of: "Teaching", "Research", "Teaching + Research".
     * NOTE: For universities offering undergraduate, postgraduate, and active Ph.D./research programs, return "Teaching + Research".
   - `levels_offered`: ARRAY. Must contain ONLY values from: ["Diploma", "UG", "PG", "Doctoral"].
     * Example: ["UG", "PG", "Doctoral"]
   - `is_top`: ALWAYS return false. It is an internal website setting chosen by our team, never by research.
   - `university_type` is REQUIRED: never leave it empty. Decide it from the Act / notification that created the institution.
{$legalInstructions}
3. LOGO & COVER IMAGE URLS:
   - `logo_url`: Direct HTTPS URL to the official high-resolution logo / university crest (extract from website header, meta tags, or Wikipedia / Wikimedia Commons infobox image).
   - `cover_image_url`: Direct HTTPS URL to a high-quality campus landscape photo, main building facade, or banner image.
4. ORIGINAL & POLISHED DESCRIPTIONS (NO COPY-PASTE):
   - DO NOT copy-paste raw text or boilerplate disclaimers.
   - Synthesize, rewrite, and produce original, engaging, professionally structured, and SEO-friendly summaries:
     * `about_university` / `about_organisation`: 2-3 well-written paragraphs covering history, academic standing, campus culture, infrastructure, and institutional achievements.
     * `vision_mission`: Clear, inspiring, and concise vision and mission statements.
     * `core_values`: Clean array of 3 to 6 key institutional values (e.g. ["Academic Rigor", "Innovation & Research", "Ethical Leadership", "Inclusivity"]).
5. RETURN FORMAT:
   - Return ONLY valid, parseable JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Official Legal Name of Institution",
    "short_name": "Short Name / Abbreviation",
    "brand_name": "Brand Name / Popular Name",
    "organisation_type": "{$orgTypeTitle}",
    "brand_type": "Independent",
    "central_authority": "Governing Body / Sponsoring Trust / Society Name",
    "head_office_location": "City, State, Country",
    "official_website": "{$url}",
    "admission_portal_url": "https://admissions.example.edu.in",
    "student_portal_url": "https://portal.example.edu.in",
    "parent_portal_url": "",
    "established_year": 1956,
    "ownership_type": "Private",
    "university_type": "Deemed",
    "university_category": "Teaching + Research",
    "levels_offered": [
      "UG",
      "PG",
      "Doctoral"
    ],
    "logo_url": "https://upload.wikimedia.org/.../logo.png",
    "cover_image_url": "https://upload.wikimedia.org/.../campus.jpg",
    "about_university": "Write a polished, original 2-paragraph profile describing the institution's legacy, campus environment, and academic focus...",
    "about_organisation": "Write an executive overview highlighting key highlights, leadership, and recognitions...",
    "vision_mission": "To provide transformative education and foster ethical leadership, innovation, and global excellence...",
    "core_values": [
      "Academic Excellence",
      "Integrity & Ethics",
      "Innovation & Research",
      "Social Responsibility"
    ],
    "chancellor_name": "Prof. A. B. Sharma (Chancellor)",
    "vice_chancellor_name": "Prof. C. D. Verma (Vice Chancellor)",
    "governing_body_name": "Board of Governors / Management Trust Name",
    "autonomous_status": true,
    "degree_awarding_authority": true,
    "nirf_rankings": [
      {"year": 2025, "category": "Overall", "rank": 45, "band": null},
      {"year": 2025, "category": "University", "rank": 38, "band": null},
      {"year": 2024, "category": "Overall", "rank": null, "band": "51-100"}
    ],
    "number_of_campuses": 2,
    "number_of_constituent_colleges": 4,
    "number_of_affiliated_colleges": 0,
    "email": "admissions@institution.edu.in",
    "phone": "+91 11 XXXXXXXX",
    "is_top": false
  }
}
PROMPT;
    }

    /** The NIRF category names the CRM records rankings under (Quality > ranking categories); a fixed list if that master is not set up. */
    protected function nirfCategoryNames(): array
    {
        try {
            $names = \Illuminate\Support\Facades\DB::table('ranking_categories as c')
                ->join('ranking_bodies as b', 'b.id', '=', 'c.ranking_body_id')
                ->where('b.short_name', 'NIRF')->where('c.status', 1)->where('c.name', '!=', 'Unspecified category')
                ->orderBy('c.sort_order')->orderBy('c.name')->pluck('c.name')->all();
        } catch (\Throwable $e) {
            $names = [];
        }
        return $names ?: ['Overall', 'University', 'Colleges', 'Research Institutions', 'Engineering', 'Management', 'Pharmacy', 'Medical',
            'Dental', 'Law', 'Architecture', 'Agriculture', 'Innovation', 'Open University', 'Skill University', 'State Public University'];
    }

    /** Legal, ranking and governance rules of the University / College organisation command. */
    protected function organisationLegalInstructions(bool $searchGoogle): string
    {
        $cats = '"' . implode('", "', $this->nirfCategoryNames()) . '"';
        $where = $searchGoogle
            ? 'Look them up on the official sources named below.'
            : 'Take them only from the provided content; leave a field empty when the content does not state it.';

        return <<<LEGAL_RULES_TXT
   LEGAL, RANKINGS & GOVERNANCE ({$where}):
   - Do NOT return UGC / AICTE approvals, NAAC grades, statutory approvals or international accreditations here: they are kept as
     separate dated records (the CRM's Rankings & Accreditation page) and are filled there.
   - NIRF (nirfindia.org, "Rankings" for each year): NIRF ranks every year and in several categories, and above the top 100/200
     it publishes bands such as "101-150". Return `nirf_rankings`: one entry for EACH category the institution appears in, for the
     latest 3 NIRF years (newest first). Each entry: {"year": 2025, "category": one of [{$cats}], "rank": exact rank as a number or null,
     "band": "101-150" when only a band is published, else null}. Use the NIRF category name exactly as listed.
     If the institution has never been ranked by NIRF, return an empty `nirf_rankings`.
   - `chancellor_name` / `vice_chancellor_name`: the CURRENT heads, with the title in brackets. Use the institution's own titles:
     * University: Chancellor and Vice Chancellor.
     * IIT / NIT / IIIT / IISER / other Institution of National Importance (no Chancellor or VC): `chancellor_name` = the
       Chairperson of the Board of Governors, e.g. "Mr. X (Chairperson, Board of Governors)"; `vice_chancellor_name` = the
       Director, e.g. "Prof. Y (Director)".
     * College: `chancellor_name` = the Chairman / President of the managing trust or society (or the Chairperson of the
       Governing Body for a government college); `vice_chancellor_name` = the Principal / Director.
     Check the institution's "Administration", "Director's message" or "Board of Governors" pages; never leave both empty.
LEGAL_RULES_TXT;
    }

    protected function buildUniversityPrompt(
        string $url,
        string $content,
        string $orgTypeTitle,
        array $referenceUrls = [],
        ?\App\Models\Organisation $targetOrg = null,
        bool $searchGoogle = true
    ): string
    {
        if ($targetOrg) {
            return $this->buildCampusesAndCoursesPrompt($url, $content, $orgTypeTitle, $referenceUrls, $targetOrg, $searchGoogle);
        }
        return $this->buildOrganisationOnlyPrompt($url, $content, $orgTypeTitle, 1, $referenceUrls, $searchGoogle);
    }

    protected function buildInstitutePrompt(string $url, string $content, string $orgTypeTitle, array $referenceUrls = [], bool $searchGoogle = true): string
    {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. Search Google actively based on the institution name and official URL for:
   - Registration details, legal name, registered entity name, registration number, GST, PAN, ownership type (Private/Trust/LLP/Partnership).
   - Core details: brand name, short name, established year, head office, central authority, vision, mission, about organisation.
   - Campuses, departments/divisions, and courses/certifications offered.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract information STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided sources, leave it empty or null.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert institutional data extraction and research AI.
Extract comprehensive, highly accurate, and verified data for the Institute / Academy at PRIMARY URL: {$url}{$refUrlsText}
Organisation Type: {$orgTypeTitle}

RAW WEBSITE & REFERENCE CONTENT PREVIEW:
{$content}

IMPORTANT INSTRUCTIONS:
{$searchInstructions}
2. If any field cannot be found, return empty string "" or false for booleans, but always include every key in the JSON response.
3. Return ONLY valid JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Legal Name of Institute",
    "short_name": "Short Name",
    "brand_name": "Brand Name",
    "organisation_type": "{$orgTypeTitle}",
    "brand_type": "Independent",
    "central_authority": "Trust / Society / Parent Body",
    "head_office_location": "City, State",
    "official_website": "{$url}",
    "established_year": 2010,
    "ownership_type": "Private",
    "registered_entity_name": "",
    "registration_number": "",
    "gst_registered": false,
    "gst_number": "",
    "pan_number": "",
    "about_organisation": "Comprehensive description...",
    "vision_mission": "Vision & Mission...",
    "core_values": ["Excellence", "Integrity"],
    "email": "info@institute.org",
    "phone": "+91 XXXXXXXXXX",
    "is_top": false
  },
  "campuses": [
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "established_year": 2010,
      "city": "",
      "state": "",
      "country": "India",
      "pincode": "",
      "full_address": "",
      "google_map_url": "",
      "nearest_transport_hub": "",
      "campus_area_acres": 10,
      "classrooms_count": 20,
      "smart_classrooms": true,
      "laboratories_count": 10,
      "library_available": true,
      "hostel_available": false,
      "transport_available": true,
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "campus_email": "",
      "campus_contact_numbers": []
    }
  ],
  "departments": [
    {
      "department_name": "Academic Division",
      "department_code": "AD",
      "department_type": "Academic",
      "established_year": 2010,
      "head_of_department_name": "",
      "head_of_department_designation": "Director / Head",
      "hod_email": "",
      "faculty_count": 15,
      "discipline_area": "",
      "specializations_supported": [],
      "education_levels_supported": [],
      "department_labs_count": 4,
      "specialized_labs_available": true,
      "about_department": ""
    }
  ],
  "courses": [
    {
      "course_name": "Professional Certificate / Diploma Program",
      "short_name": "",
      "program_level": "Diploma",
      "department_name": "Academic Division",
      "campus_name": "Main Campus",
      "stream": "",
      "discipline": "",
      "specialization": "",
      "duration": "1 Year",
      "mode": "Regular",
      "fees": "",
      "total_fees": "",
      "eligibility": "",
      "admission_process": "",
      "rating": "4.5",
      "overview": ""
    }
  ]
}
PROMPT;
    }

    protected function buildSchoolPrompt(string $url, string $content, string $orgTypeTitle, array $referenceUrls = [], bool $searchGoogle = true): string
    {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);
        $masterFacilityNames = $this->getMasterFacilityNames();
        $masterFacilitiesJson = json_encode($masterFacilityNames);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. Search Google actively for this School or School Chain:
   - Education boards supported (CBSE, ICSE, State Board, IB, IGCSE/Cambridge).
   - Medium of instruction (English, Hindi, Regional languages).
   - Education levels (Pre-Primary, Primary, Middle, Secondary, Senior Secondary).
   - Senior secondary streams supported (Science, Commerce, Humanities, Vocational).
   - Pedagogy model, focus areas (Holistic, STEM, Sports, Performing Arts).
   - Child safety & policies (Child Safety Policy, POSCO Compliance, Anti-Bullying, Mental Health, Teacher Background Verification).
   - Centralized systems: Curriculum Framework, Teacher Training, Assessment Policy, LMS, Parent Communication System.
   - Footprint: total schools count, national presence, international presence, cities present in, states present in, flagship schools.
   - Portals: Official Website, Admission Portal, Parent Portal, Student Portal, Mobile App Available.
   - Reputation: Average rating, total reviews, awards and recognitions, meta title, description.
   - Core details: Brand name, short name, established year, ownership type, managing trust or society name, minority status & type.
   - Campus Infrastructure & Facilities: Actively search the school website ('About', 'Infrastructure', 'Campus', 'Facilities', 'Sports', 'Laboratories', 'Transport', 'Hostel', 'Life at School') and external sources to identify all campus amenities: Classrooms, Science/Computer Labs, Library, Sports fields/courts, Cafeteria/Dining/Meals, Auditorium/Assembly Hall, Wifi, IT Infrastructure, Medical room/nurse, School Buses/Transport, RO Drinking Water, Indoor Games, Gymnasium, Swimming Pool, Dance/Music Studios, Drama, Debate, etc.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract school information STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided content, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert K-12 school education data extraction and research AI.
Extract comprehensive, highly accurate, and verified data for the School / School Network at PRIMARY URL: {$url}{$refUrlsText}
Organisation Type: {$orgTypeTitle}

RAW WEBSITE & REFERENCE CONTENT PREVIEW:
{$content}

IMPORTANT INSTRUCTIONS:
{$searchInstructions}
2. CAMPUS FACILITIES MANDATE:
   For each campus in "campuses", return an array in "facilities" containing ALL matching amenities available at that campus strictly chosen from this master list:
   {$masterFacilitiesJson}
   CRITICAL: Almost all schools feature Classrooms, Laboratories (Science & Computer Labs), Library, Sports/Playgrounds, Cafeteria/Meals, Auditorium/Assembly Hall, Wifi, I.T Infrastructure, Medical Room/Hospital, Transport Facility, Drinking Water, Indoor Games, etc. Inspect the school's facilities, photos, and amenities thoroughly and include ALL that apply! Do not return only 2 or 3 facilities.
3. If any field cannot be found, return empty string "" or false for booleans, but include every key in the JSON response.
4. Return ONLY valid JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Legal Name of School",
    "short_name": "Short Name",
    "brand_name": "Brand Name",
    "organisation_type": "{$orgTypeTitle}",
    "brand_type": "Independent",
    "central_authority": "Managing Trust / Society / Group",
    "head_office_location": "City, State",
    "official_website": "{$url}",
    "admission_portal_url": "",
    "parent_portal_url": "",
    "student_portal_url": "",
    "established_year": 1995,
    "ownership_type": "Private",
    "registered_entity_name": "",
    "registration_number": "",
    "managing_trust_or_society_name": "",
    "minority_status": false,
    "minority_type": "",
    "about_organisation": "Overview of the school...",
    "vision_mission": "Vision & Mission statements...",
    "core_values": ["Integrity", "Excellence", "Compassion", "Inclusivity"],
    "logo_url": "https://upload.wikimedia.org/.../school_logo.png",
    "cover_image_url": "https://upload.wikimedia.org/.../school_campus.jpg",
    "education_boards_supported": ["CBSE", "ICSE", "IB"],
    "medium_of_instruction_supported": ["English"],
    "international_curriculum_supported": false,
    "education_levels_supported": ["Pre-Primary", "Primary", "Middle", "Secondary", "Senior Secondary"],
    "streams_supported": ["Science", "Commerce", "Humanities"],
    "pedagogy_model": "Experiential & Inquiry-Based Learning",
    "focus_areas": ["STEM", "Sports", "Arts", "Holistic Development"],
    "centralized_curriculum_framework": true,
    "centralized_teacher_training": true,
    "centralized_assessment_policy": true,
    "centralized_lms_available": true,
    "centralized_parent_communication_system": true,
    "child_safety_policy_available": true,
    "posco_compliance_policy": true,
    "anti_bullying_policy": true,
    "mental_health_policy": true,
    "teacher_background_verification_policy": true,
    "total_schools_count": 1,
    "national_presence": false,
    "international_presence": false,
    "cities_present_in": [],
    "states_present_in": [],
    "flagship_schools": [],
    "mobile_app_available": true,
    "average_rating": 4.5,
    "total_reviews": 150,
    "awards_and_recognition": ["Top School Award"],
    "meta_title": "",
    "meta_description": "",
    "canonical_url": "",
    "schema_type": "School",
    "claimed_by_organization": false,
    "email": "info@school.edu",
    "phone": "+91 XXXXXXXXXX",
    "is_top": false
  },
  "campuses": [
    {
      "campus_name": "Main Campus",
      "campus_type": "Main",
      "school_type": ["Day School", "Co-ed Boarding Schools", "Boarding School With Integrated Coaching"],
      "brand_type": "Independent",
      "established_year": 1995,
      "city": "",
      "state": "",
      "country": "India",
      "pincode": "",
      "full_address": "",
      "google_map_url": "",
      "nearest_transport_hub": "",
      "campus_area_acres": 15,
      "campus_area_unit": "Acres",
      "classrooms_count": 50,
      "smart_classrooms": true,
      "target_classes": ["6", "7", "8", "9", "10", "11", "12"],
      "about_institute": "Overview of school branch, curriculum, and pedagogical approach",
      "facilities": ["Classrooms", "Laboratories", "Library", "Sports", "Cafeteria", "Auditorium", "Wifi", "I.T Infrastructure", "Medical/Hospital", "Transport Facility", "Drinking Water", "Indoor Games", "Gym", "Meals", "Dancing", "Debate", "Drama"],
      "transport_available": true,
      "bus_routes": ["Route 1 - City Center", "Route 2 - North Sector"],
      "laboratories_count": 6,
      "science_labs_available": true,
      "computer_labs_available": true,
      "playground_available": true,
      "library_available": true,
      "digital_library_access": true,
      "hostel_available": false,
      "hostel_type": "",
      "hostel_capacity": 0,
      "food_facility": "Cafeteria & Dining Hall",
      "medical_facility_available": true,
      "sports_facilities": ["Playground", "Basketball Court", "Skating Rink", "Swimming Pool"],
      "gps_enabled_buses": true,
      "bus_fleet_size": 20,
      "cctv_coverage": true,
      "fire_safety_certified": true,
      "visitor_management_system": true,
      "campus_email": "",
      "campus_website": "",
      "campus_contact_numbers": [],
      "facebook_url": "",
      "instagram_url": "",
      "linkedin_url": "",
      "youtube_url": "",
      "twitter_url": "",
      "udise_code": "",
      "affiliation_board": "CBSE",
      "location_type": "Urban",
      "headmaster_principal": "",
      "total_appointed_teachers": 50,
      "male_staff": 20,
      "female_staff": 30,
      "total_enrolled_students": 1200,
      "enrolled_boys": 650,
      "enrolled_girls": 550,
      "pupil_teacher_ratio": "24:1",
      "class_profile": [
        {
          "year": 2024,
          "total_students": 1200,
          "total_faculty": 50,
          "total_male_students": 650,
          "total_female_students": 550,
          "total_outside_state": 40
        }
      ],
      "school_classes": [
        {
          "class_name": "Class 1",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹45,000/yr",
          "admission_process": "Age 6+ criteria, registration form, interaction",
          "exam_preparation": "Foundation learning & mental maths"
        },
        {
          "class_name": "Class 11",
          "curriculum": "CBSE",
          "fee_structure": "Tuition Fee: ₹75,000/yr",
          "admission_process": "Class 10 board results, entrance interaction",
          "exam_preparation": "Board exams and Olympiad preparation"
        }
      ],
      "reviews": [
        {
          "reviewer_name": "Parent / Student",
          "reviewer_type": "Parent",
          "rating": 5,
          "date": "2024",
          "title": "Holistic school environment",
          "comment": "Dedicated teachers, strong sports facilities and well-balanced academics."
        }
      ],
      "events_and_activities": [
        {
          "title": "Annual Sports & Cultural Meet",
          "category": "Sports",
          "date": "Annual",
          "description": "Inter-house athletics competitions, football matches and cultural exhibitions.",
          "images": []
        }
      ],
      "alumni_details": "Active alumni network connecting graduates across higher education and professional careers.",
      "notable_alumni": [
        {
          "name": "Alumni Name",
          "batch": "Batch of 2018",
          "profession": "Civil Services / Medical / Engineering",
          "testimonial": "The foundational schooling provided excellent preparation for higher studies."
        }
      ],
      "clubs_and_committees": [
        {
          "name": "Science & Eco Club",
          "type": "Student Club",
          "coordinator": "Senior Teacher",
          "description": "Promotes science projects, environmental sustainability and exhibitions."
        }
      ],
      "faqs": [
        {
          "question": "What is the admission procedure?",
          "answer": "Parents can apply online through the school portal followed by document verification and interaction."
        }
      ]
    }
  ],
  "departments": [
    {
      "department_name": "Senior Secondary Wing",
      "department_code": "SR-SEC",
      "department_type": "Academic",
      "established_year": 1995,
      "head_of_department_name": "",
      "head_of_department_designation": "Vice Principal / Senior Wing Head",
      "hod_email": "",
      "faculty_count": 25,
      "discipline_area": "Senior Secondary Education",
      "specializations_supported": ["Science", "Commerce", "Humanities"],
      "education_levels_supported": ["Senior Secondary"],
      "classrooms_count": 12,
      "department_labs_count": 4,
      "about_department": "Comprehensive senior secondary wing offering CBSE/ICSE curriculum across Science, Commerce, and Humanities streams."
    },
    {
      "department_name": "Primary Wing",
      "department_code": "PRI",
      "department_type": "Academic",
      "established_year": 1995,
      "head_of_department_name": "",
      "head_of_department_designation": "Headmistress / Primary Wing Coordinator",
      "hod_email": "",
      "faculty_count": 30,
      "discipline_area": "Primary Education",
      "specializations_supported": ["Foundational Learning", "Activity-Based Pedagogy"],
      "education_levels_supported": ["Primary"],
      "classrooms_count": 20,
      "department_labs_count": 2,
      "about_department": "Primary wing focusing on experiential learning, foundational literacy and numeracy, and holistic development."
    }
  ],
  "courses": [
    {
      "academic_unit_name": "CBSE Senior Secondary (Classes 11 & 12 - Science Stream)",
      "course_name": "CBSE Senior Secondary (Classes 11 & 12 - Science Stream)",
      "school_type": "Day School",
      "education_board": "CBSE",
      "board_affiliation_number": "",
      "grade_range": "Class 11 to 12",
      "medium_of_instruction": "English",
      "streams_offered": ["Science"],
      "fees": "₹ 1,10,000 / Year",
      "total_fees": 220000,
      "annual_fee_range": "₹ 1.0 - 1.2 Lakhs / Year",
      "admission_fee": "25000",
      "fee_payment_frequency": "Quarterly",
      "student_strength": "300",
      "total_teachers": "18",
      "student_teacher_ratio": "16:1",
      "average_class_size": "30",
      "average_board_result_percentage": "95.5%",
      "highest_score": "98.8%",
      "distinction_percentage": "70%",
      "remedial_classes_available": true,
      "special_educator_available": true,
      "school_counsellor_available": true,
      "olympiad_participation": true,
      "competitive_exam_preparation_support": true,
      "parent_app_available": true,
      "attendance_tracking_available": true,
      "arts_music_programs_available": true,
      "transport_available": true,
      "transport_fee": true,
      "hostel_available": false,
      "hostel_fee": false,
      "installment_available": true,
      "scholarship_available": true,
      "eligibility": "Pass in Class 10 with minimum 75% aggregate in Science and Mathematics.",
      "admission_process": "Online registration, document evaluation, entrance aptitude test and interview.",
      "overview": "Senior Secondary Science stream with Physics, Chemistry, Mathematics, Biology, and Computer Science preparing students for CBSE Board exams, JEE, and NEET."
    },
    {
      "academic_unit_name": "CBSE Senior Secondary (Classes 11 & 12 - Commerce Stream)",
      "course_name": "CBSE Senior Secondary (Classes 11 & 12 - Commerce Stream)",
      "school_type": "Day School",
      "education_board": "CBSE",
      "board_affiliation_number": "",
      "grade_range": "Class 11 to 12",
      "medium_of_instruction": "English",
      "streams_offered": ["Commerce"],
      "fees": "₹ 95,000 / Year",
      "total_fees": 190000,
      "annual_fee_range": "₹ 90,000 - 1.0 Lakh / Year",
      "admission_fee": "25000",
      "fee_payment_frequency": "Quarterly",
      "student_strength": "200",
      "total_teachers": "12",
      "student_teacher_ratio": "16:1",
      "average_class_size": "30",
      "average_board_result_percentage": "93.0%",
      "highest_score": "97.5%",
      "distinction_percentage": "65%",
      "remedial_classes_available": true,
      "special_educator_available": true,
      "school_counsellor_available": true,
      "olympiad_participation": true,
      "competitive_exam_preparation_support": true,
      "parent_app_available": true,
      "attendance_tracking_available": true,
      "arts_music_programs_available": true,
      "transport_available": true,
      "transport_fee": true,
      "hostel_available": false,
      "hostel_fee": false,
      "installment_available": true,
      "scholarship_available": true,
      "eligibility": "Pass in Class 10 with minimum 65% aggregate.",
      "admission_process": "Online application, review of Class 10 results and personal interaction.",
      "overview": "Commerce curriculum including Accountancy, Business Studies, Economics, and Applied Mathematics."
    }
  ]
}
PROMPT;
    }

    protected function buildExamConductingBodyPrompt(string $url, string $content, string $orgTypeTitle, array $referenceUrls = [], bool $searchGoogle = true): string
    {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. Search Google actively for this Exam Conducting Body (e.g. NTA, UPSC, SSC, CBSE Exam Wing, State Public Service Commission, etc.):
   - Abbreviation, mandate description, public trust score (1-100), focus keywords.
   - Legal status: authority type (Constitutional Body, Statutory Body, Government Agency, Autonomous Body), parent ministry (e.g. Ministry of Education, DoPT, etc.), established by (Act of Parliament, Government Resolution), legal act reference, headquarters location, jurisdiction scope (National, State, Multi-State).
   - Functions: Exam Conduct, Question Paper Design, Result Declaration, Scorecard Issuance, Rank List Preparation.
   - Exam types conducted: Entrance, Recruitment, Eligibility, Board Examination.
   - Evaluation methods: CBT, OMR, Descriptive, Hybrid.
   - Exams owned/conducted: list names of major examinations conducted (e.g. JEE Main, NEET UG, CUET, UGC NET).
   - Volumes: Annual exam volume estimate, average candidates per year.
   - Capabilities: Exam modes supported (Online, Offline), question bank managed, normalization process available, multi-language support, remote proctoring supported.
   - Partners & Security: Exam centres management type (In-house, Outsourced, Hybrid), technology partners, logistics partners, data security standards.
   - Policies & Data: Result declaration policy, score validity period, re-evaluation allowed, re-evaluation process, data retention policy.
   - Transparency & Support: Grievance redressal mechanism, candidate portal URL, helpdesk contact number, helpdesk email, official notifications URL, FAQ URL, RTI applicable, audit conducted.
   - Reputation: Exam fairness policy, anti-malpractice measures, whistleblower policy, awards/recognition, media mentions.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract exam conducting body information STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided content, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert exam authority and testing agency data extraction and research AI.
Extract comprehensive, highly accurate, and verified data for the Exam Conducting Body at PRIMARY URL: {$url}{$refUrlsText}
Organisation Type: {$orgTypeTitle}

RAW WEBSITE & REFERENCE CONTENT PREVIEW:
{$content}

IMPORTANT INSTRUCTIONS:
{$searchInstructions}
2. If any field cannot be found, return empty string "" or false for booleans, but include every key in the JSON response.
3. Return ONLY valid JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Name of Exam Conducting Body",
    "abbreviation": "NTA / UPSC / SSC",
    "short_name": "",
    "brand_name": "",
    "organisation_type": "{$orgTypeTitle}",
    "established_year": 2017,
    "central_authority": "Ministry of Education / Government of India",
    "head_office_location": "New Delhi",
    "headquarters_location": "New Delhi",
    "official_website": "{$url}",
    "mandate_description": "Premier testing organization conducting entrance and recruitment examinations...",
    "public_trust_score": 85,
    "focus_keywords": ["Entrance Exams", "CBT", "National Testing"],
    "authority_type": "Autonomous Body",
    "parent_ministry": "Ministry of Education",
    "established_by": "Government Resolution",
    "legal_act_reference": "",
    "jurisdiction_scope": "National",
    "claimed_by_authority": false,
    "functions": ["Exam Conduct", "Question Paper Design", "Result Declaration", "Scorecard Issuance", "Rank List Preparation"],
    "exam_types_conducted": ["Entrance", "Eligibility", "Recruitment"],
    "evaluation_methods": ["CBT", "OMR"],
    "exams_conducted_ids": ["JEE Main", "NEET UG", "CUET UG", "UGC NET"],
    "annual_exam_volume_estimate": "10+ Million Candidates",
    "average_candidates_per_year": "10000000",
    "exam_modes_supported": ["Online", "Offline"],
    "question_bank_managed": true,
    "normalization_process_available": true,
    "multi_language_support": true,
    "remote_proctoring_supported": false,
    "exam_centres_management_type": "Hybrid",
    "technology_partners": ["TCS iON", "NIC"],
    "logistics_partners": [],
    "data_security_standards": "ISO 27001 / CERT-In Certified",
    "result_declaration_policy_summary": "Standardized percentile and normalization based declaration",
    "score_validity_period": "1 Year / As per exam regulations",
    "re_evaluation_allowed": false,
    "re_evaluation_process_summary": "Challenge of answer keys allowed with fee refund on verification",
    "data_retention_policy": "Retained for 180 days post result",
    "grievance_redressal_mechanism": "Online portal and helpdesk ticketing",
    "candidate_portal_url": "",
    "helpdesk_contact_number": "+91 XXXXXXXXXX",
    "helpdesk_email": "helpdesk@exam.org",
    "official_notifications_urls": [],
    "faq_url": "",
    "rti_applicable": true,
    "audit_conducted": true,
    "exam_fairness_policy": "Strict protocols, CCTV surveillance, jammers, and biometric authentication",
    "anti_malpractice_measures": ["Biometric Verification", "Signal Jammers", "Live CCTV AI Monitoring", "Frisking"],
    "whistleblower_policy_available": true,
    "awards_or_recognition": [],
    "media_mentions": [],
    "data_source": "Official Portal & Gazette",
    "confidence_score": 90,
    "verification_status": "Verified",
    "status": "Active",
    "is_top": false
  },
  "campuses": [],
  "departments": [],
  "courses": []
}
PROMPT;
    }

    protected function buildCounsellingBodyPrompt(string $url, string $content, string $orgTypeTitle, array $referenceUrls = [], bool $searchGoogle = true): string
    {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. Search Google actively for this Counselling Body (e.g. JoSAA, CSAB, MCC, State Counselling Authorities like CET/KEA/UPTAC, etc.):
   - Core identity: Name, short name, abbreviation, established year, about organisation, mandate description.
   - Legal status: authority type (Statutory Body, Government Committee, Autonomous Body), parent ministry or department, established by, legal reference document URL, jurisdiction scope (National, State, Regional), jurisdiction states.
   - Counselling functions: Seat Allotment, Document Verification, Merit List Preparation, Choice Filling.
   - Counselling types supported: Centralized, State-level, Institutional.
   - Education domains supported: Engineering, Medical, Architecture, Management, etc.
   - Counselling levels: Undergraduate, Postgraduate, Super Speciality.
   - Exams used for counselling: e.g. JEE Main, JEE Advanced, NEET UG, NEET PG.
   - Allocation basis: Rank, Score, Composite Merit; rank source validation, multiple exam support.
   - Seat matrix: seat matrix management, seat matrix source, quota types managed (AIQ, State Quota, NRI, Management), reservation policy reference, seat conversion rules supported.
   - Governance: rounds supported (e.g. 6 Rounds), round types (Mock, Regular, Special/Spot), choice locking mandatory, seat upgradation allowed, withdrawal rules, exit rules.
   - Fees: counselling fee collection, fee collection mode, refund processing responsibility, security deposit handling.
   - Technical: candidate login system, choice filling system, auto seat allocation engine, API integration, data security standards, institution reporting interface.
   - Reporting & Grievance: document verification mode (Online, Physical, Hybrid), institution confirmation process, mis reporting controls, appeal process summary, grievance contact details, RTI applicable, audit conducted.
   - Support & Scale: candidate support URL, candidate handbook/guidelines URL, helpdesk toll free number, operational hours, email, phone, FAQ, notifications, years of operation, candidate volume estimate, institutions covered, states covered.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract counselling body information STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided content, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert admission counselling and seat allocation authority research AI.
Extract comprehensive, highly accurate, and verified data for the Counselling Body at PRIMARY URL: {$url}{$refUrlsText}
Organisation Type: {$orgTypeTitle}

RAW WEBSITE & REFERENCE CONTENT PREVIEW:
{$content}

IMPORTANT INSTRUCTIONS:
{$searchInstructions}
2. If any field cannot be found, return empty string "" or false for booleans, but include every key in the JSON response.
3. Return ONLY valid JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Name of Counselling Authority",
    "short_name": "Short Name",
    "abbreviation": "",
    "organisation_type": "{$orgTypeTitle}",
    "established_year": 2015,
    "central_authority": "Ministry of Education / State Higher Education Dept",
    "head_office_location": "",
    "official_website": "{$url}",
    "about_organisation": "Apex counselling and seat allocation authority...",
    "mandate_description": "Single-window online seat allocation...",
    "authority_type": "Government Committee",
    "parent_ministry_or_department": "",
    "established_by": "Government Notification",
    "legal_reference_document_url": "",
    "jurisdiction_scope": "National",
    "jurisdiction_states": "",
    "counselling_functions": ["Seat Allotment", "Document Verification", "Choice Filling"],
    "counselling_types_supported": ["Centralized"],
    "education_domains_supported": ["Engineering", "Architecture"],
    "counselling_levels_supported": ["Undergraduate"],
    "exams_used_for_counselling_ids": "JEE Main, JEE Advanced",
    "allocation_basis": "Rank",
    "rank_source_validation_required": true,
    "multiple_exam_support": true,
    "seat_matrix_management": true,
    "seat_matrix_source": "Institutions",
    "quota_types_managed": ["AIQ", "State Quota", "Home State"],
    "reservation_policy_reference": "Central reservation rules for SC/ST/OBC-NCL/EWS/PwD",
    "seat_conversion_rules_supported": true,
    "rounds_supported": "6 Rounds + Spot Round",
    "round_types": ["Mock Round", "Regular Rounds", "Special Round"],
    "choice_locking_mandatory": true,
    "seat_upgradation_allowed": true,
    "withdrawal_rules_summary": "Allowed up to pre-final round with nominal processing charge deduction",
    "exit_rules_summary": "",
    "counselling_fee_collection_supported": true,
    "fee_collection_mode": "Direct to Authority",
    "refund_processing_responsibility": "Authority",
    "security_deposit_handling": true,
    "counselling_portal_url": "{$url}",
    "candidate_login_system_available": true,
    "choice_filling_system_available": true,
    "auto_seat_allocation_engine": true,
    "api_integration_supported": true,
    "data_security_standards": "NIC / CERT-In compliant",
    "institution_reporting_interface_available": true,
    "document_verification_mode": "Online",
    "institution_confirmation_process_summary": "Online provisional seat allotment letter followed by reporting",
    "mis_reporting_controls": "Real-time seat acceptance and vacancy matrix dashboard",
    "appeal_process_summary": "",
    "grievance_contact_details": "",
    "candidate_portal_url": "",
    "candidate_support_url": "",
    "candidate_handbook_url": "",
    "candidate_guidelines_url": "",
    "helpdesk_toll_free_number": "",
    "helpdesk_operational_hours": "10:00 AM - 5:30 PM",
    "helpdesk_contact_number": "",
    "helpdesk_email": "",
    "faq_url": "",
    "official_notifications_urls": "",
    "social_media_handles": "",
    "rti_applicable": true,
    "audit_conducted": true,
    "years_of_operation": 10,
    "total_candidates_handled_estimate": "300,000+",
    "annual_candidate_volume": "300000",
    "institutions_covered_count": 120,
    "states_covered_count": 36,
    "meta_title": "",
    "meta_description": "",
    "canonical_url": "",
    "claimed_by_authority": false,
    "is_top": false
  },
  "campuses": [],
  "departments": [],
  "courses": []
}
PROMPT;
    }

    protected function buildRegulatoryBodyPrompt(string $url, string $content, string $orgTypeTitle, array $referenceUrls = [], bool $searchGoogle = true): string
    {
        $refUrlsText = $this->formatReferenceUrlsText($referenceUrls);

        $searchInstructions = $searchGoogle ? <<<GOOGLE_INSTRUCTIONS
1. Search Google actively for this Regulatory Body / Government Agency (e.g. UGC, AICTE, NMC, PCI, BCI, NCTE, State Education Directorate, etc.):
   - Core identity: Name, abbreviation (e.g. UGC, AICTE), short name, established year, about organisation, mandate description.
   - Legal status: authority type (Statutory Body, Constitutional Body, Government Agency, Autonomous Body), parent ministry or department, established by (Act of Parliament, Government Resolution, Government Notification), legal reference document URL, jurisdiction scope (National, State, Multi-State, Regional), jurisdiction states.
   - Regulatory functions: Policy Making, Accreditation, Funding, Inspection, Standard Setting, Curriculum Framework.
   - Education domains supported: Higher Education, Technical, Medical, Teacher Training, Vocational.
   - Counselling roles: Regulation, Advisory, Direct Control, Grievance Redressal.
   - Standards & Compliance: Allocation basis, rank validation, multi-exam support, seat matrix source, data security standards.
   - Scope & Scale: Institutions covered count, states covered count, quota types managed, reservation policy reference.
   - Reporting & Grievance: Monitoring/inspection mechanisms, audit conducted, RTI applicable, grievance redressal mechanism, appeal process summary, grievance contact details.
   - Support & Links: Official website, helpdesk email, phone, notifications, FAQ URL, years of operation.
GOOGLE_INSTRUCTIONS
        : <<<STRICT_URL_INSTRUCTIONS
1. STRICT SOURCE EXTRACTION (NO GOOGLE SEARCH):
   - Extract regulatory body details STRICTLY AND EXCLUSIVELY from the provided primary URL content and reference sources.
   - DO NOT search Google or fabricate data. If any field is not found in the provided content, leave it empty/null/false.
STRICT_URL_INSTRUCTIONS;

        return <<<PROMPT
You are an expert regulatory body and government education agency research AI.
Extract comprehensive, highly accurate, and verified data for the Regulatory Body / Government Agency at PRIMARY URL: {$url}{$refUrlsText}
Organisation Type: {$orgTypeTitle}

RAW WEBSITE & REFERENCE CONTENT PREVIEW:
{$content}

IMPORTANT INSTRUCTIONS:
{$searchInstructions}
2. If any field cannot be found, return empty string "" or false for booleans, but always include every key in the JSON response.
3. Return ONLY valid JSON matching EXACTLY this structure:

{
  "organisation": {
    "name": "Full Name of Regulatory Authority",
    "abbreviation": "UGC / AICTE / NMC",
    "short_name": "",
    "organisation_type": "{$orgTypeTitle}",
    "established_year": 1956,
    "central_authority": "Government of India / Ministry of Education",
    "head_office_location": "New Delhi",
    "headquarters_location": "New Delhi",
    "official_website": "{$url}",
    "mandate_description": "Apex regulatory authority maintaining educational standards...",
    "authority_type": "Statutory Body",
    "parent_ministry": "Ministry of Education",
    "parent_ministry_or_department": "Ministry of Education",
    "established_by": "Act of Parliament",
    "mis_reporting_controls": "Centralized compliance reporting portal",
    "grievance_redressal_mechanism": "Online grievance portal and Ombudsman regulations",
    "appeal_process_summary": "Statutory Appellate Committee review",
    "grievance_contact_details": "",
    "rti_applicable": true,
    "audit_conducted": true,
    "candidate_support_url": "",
    "candidate_handbook_url": "",
    "candidate_guidelines_url": "",
    "helpdesk_toll_free_number": "",
    "helpdesk_operational_hours": "09:30 AM - 06:00 PM",
    "helpdesk_contact_number": "",
    "helpdesk_email": "",
    "faq_url": "",
    "official_notifications_urls": "",
    "social_media_handles": "",
    "years_of_operation": 68,
    "meta_title": "",
    "meta_description": "",
    "canonical_url": "",
    "claimed_by_authority": false,
    "is_top": false
  },
  "campuses": [],
  "departments": [],
  "courses": []
}
PROMPT;
    }

    /**
     * Get active master facility names from database or fallback defaults
     */
    public function getMasterFacilityNames(): array
    {
        try {
            $names = \App\Models\Facility::where('status', 1)->orderBy('name')->pluck('name')->toArray();
            if (!empty($names)) {
                return $names;
            }
        } catch (\Throwable $e) {
            Log::warning("Could not fetch master facilities from DB: " . $e->getMessage());
        }

        return [
            "Classrooms", "Laboratories", "Library", "Sports", "Swimming Pool", "Cafeteria",
            "Auditorium", "Wifi", "I.T Infrastructure", "Medical/Hospital", "Gym",
            "Boys Hostel", "Girls Hostel", "Guest Room/Waiting Room", "Alumni Associations",
            "Transport Facility", "Drinking Water", "Indoor Games", "Meals", "Dancing", "Debate", "Drama"
        ];
    }

    /**
     * Intelligently normalize, map aliases and enrich campus facilities
     */
    public function enrichAndNormalizeCampusFacilities(array $c, array $masterFacilityNames): array
    {
        $aliasMap = [
            'Classrooms' => ['classroom', 'classrooms', 'smart class', 'classes', 'smart classroom'],
            'Laboratories' => ['lab', 'labs', 'laboratory', 'laboratories', 'science lab', 'computer lab', 'robotics', 'physics lab', 'chemistry lab', 'biology lab', 'stem lab'],
            'Library' => ['library', 'reading room', 'digital library', 'book bank'],
            'Sports' => ['sport', 'sports', 'playground', 'athletics', 'games', 'football', 'cricket', 'basketball', 'volleyball', 'tennis', 'badminton', 'turf', 'running track'],
            'Swimming Pool' => ['swimming', 'swimming pool', 'pool', 'aquatics', 'all weather pool'],
            'Cafeteria' => ['cafeteria', 'canteen', 'mess', 'dining', 'food court', 'snack bar', 'tuck shop'],
            'Meals' => ['meal', 'meals', 'lunch', 'breakfast', 'food facility', 'dining hall', 'mid day meal', 'mid-day meal'],
            'Auditorium' => ['auditorium', 'amphitheatre', 'multipurpose hall', 'assembly hall', 'av room', 'audio visual', 'seminar hall'],
            'Wifi' => ['wifi', 'wi-fi', 'internet', 'wireless', 'broadband', 'campus wifi'],
            'I.T Infrastructure' => ['it', 'itinfrastructure', 'computer', 'computer center', 'technology', 'smart class', 'smart classes', 'ict lab'],
            'Medical/Hospital' => ['medical', 'hospital', 'infirmary', 'clinic', 'first aid', 'doctor', 'nurse', 'health center', 'medical room', 'dispensary'],
            'Gym' => ['gym', 'gymnasium', 'fitness', 'workout', 'physical fitness', 'fitness center'],
            'Boys Hostel' => ['boys hostel', 'boy hostel', 'hostel boys', 'male hostel', 'boarding for boys'],
            'Girls Hostel' => ['girls hostel', 'girl hostel', 'hostel girls', 'female hostel', 'boarding for girls'],
            'Guest Room/Waiting Room' => ['guest room', 'waiting room', 'lounge', 'guest house', 'visitor room', 'reception lounge'],
            'Alumni Associations' => ['alumni', 'alumni association', 'alumni network', 'old students association'],
            'Transport Facility' => ['transport', 'transportation', 'bus', 'buses', 'school bus', 'van', 'commute', 'fleet', 'bus facility'],
            'Drinking Water' => ['water', 'drinking water', 'ro water', 'purified water', 'water cooler', 'mineral water'],
            'Indoor Games' => ['indoor', 'indoor games', 'indoor sports', 'table tennis', 'chess', 'carrom', 'board games', 'tt room'],
            'Dancing' => ['dance', 'dancing', 'dance room', 'dance studio', 'performing arts'],
            'Debate' => ['debate', 'debating', 'public speaking', 'elocution'],
            'Drama' => ['drama', 'theatre', 'theater', 'dramatics'],
            'Common Room' => ['common room', 'student lounge', 'activity room', 'recreation room'],
            'Cinema Hall' => ['cinema', 'cinema hall', 'screening room', 'movie hall', 'projection hall'],
        ];

        $matched = [];
        $rawList = [];
        if (!empty($c['facilities'])) {
            $rawList = is_array($c['facilities']) ? $c['facilities'] : array_map('trim', explode(',', (string)$c['facilities']));
        }

        // Match raw facility items
        foreach ($rawList as $item) {
            $itemStr = trim((string)$item);
            if (empty($itemStr)) continue;

            $cleanItem = strtolower(preg_replace('/[^a-z0-9]/', '', $itemStr));
            $found = false;

            // Direct or substring match with master facility
            foreach ($masterFacilityNames as $mf) {
                $cleanMf = strtolower(preg_replace('/[^a-z0-9]/', '', $mf));
                if ($cleanItem === $cleanMf || (strlen($cleanItem) >= 4 && str_contains($cleanMf, $cleanItem)) || (strlen($cleanMf) >= 4 && str_contains($cleanItem, $cleanMf))) {
                    $matched[] = $mf;
                    $found = true;
                    break;
                }
            }

            if (!$found) {
                // Check alias map
                foreach ($aliasMap as $targetName => $aliases) {
                    foreach ($aliases as $alias) {
                        $cleanAlias = strtolower(preg_replace('/[^a-z0-9]/', '', $alias));
                        if ($cleanItem === $cleanAlias || str_contains($cleanItem, $cleanAlias) || str_contains($cleanAlias, $cleanItem)) {
                            // Find corresponding master facility
                            foreach ($masterFacilityNames as $mf) {
                                if (strcasecmp($mf, $targetName) === 0 || str_contains(strtolower($mf), strtolower($targetName)) || str_contains(strtolower($targetName), strtolower($mf))) {
                                    $matched[] = $mf;
                                    $found = true;
                                    break 2;
                                }
                            }
                        }
                    }
                }
            }
        }

        // Infer facilities from campus fields & booleans
        $addMasterFacility = function (string $targetKey) use (&$matched, $masterFacilityNames, $aliasMap) {
            foreach ($masterFacilityNames as $mf) {
                $cleanMf = strtolower(preg_replace('/[^a-z0-9]/', '', $mf));
                $cleanTarget = strtolower(preg_replace('/[^a-z0-9]/', '', $targetKey));
                if (str_contains($cleanMf, $cleanTarget) || str_contains($cleanTarget, $cleanMf)) {
                    $matched[] = $mf;
                    return;
                }
                if (isset($aliasMap[$targetKey])) {
                    foreach ($aliasMap[$targetKey] as $alias) {
                        $cleanAlias = strtolower(preg_replace('/[^a-z0-9]/', '', $alias));
                        if (str_contains($cleanMf, $cleanAlias)) {
                            $matched[] = $mf;
                            return;
                        }
                    }
                }
            }
        };

        if (!empty($c['classrooms_count']) || !empty($c['smart_classrooms']) || !empty($c['school_type']) || !empty($c['target_classes'])) {
            $addMasterFacility('Classrooms');
        }
        if (!empty($c['laboratories_count']) || !empty($c['science_labs_available']) || !empty($c['computer_labs_available'])) {
            $addMasterFacility('Laboratories');
        }
        if (!empty($c['library_available']) || !empty($c['digital_library_access'])) {
            $addMasterFacility('Library');
        }
        if (!empty($c['playground_available']) || !empty($c['sports_facilities'])) {
            $addMasterFacility('Sports');
        }
        if (!empty($c['sports_facilities']) && is_array($c['sports_facilities'])) {
            $sportsStr = strtolower(implode(' ', $c['sports_facilities']));
            if (str_contains($sportsStr, 'swim') || str_contains($sportsStr, 'pool')) {
                $addMasterFacility('Swimming Pool');
            }
            if (str_contains($sportsStr, 'chess') || str_contains($sportsStr, 'carrom') || str_contains($sportsStr, 'table tennis') || str_contains($sportsStr, 'indoor') || str_contains($sportsStr, 'badminton')) {
                $addMasterFacility('Indoor Games');
            }
            if (str_contains($sportsStr, 'gym') || str_contains($sportsStr, 'fitness')) {
                $addMasterFacility('Gym');
            }
        }
        if (!empty($c['transport_available']) || !empty($c['gps_enabled_buses']) || !empty($c['bus_routes']) || !empty($c['bus_fleet_size'])) {
            $addMasterFacility('Transport Facility');
        }
        if (!empty($c['medical_facility_available'])) {
            $addMasterFacility('Medical/Hospital');
        }
        if (!empty($c['computer_labs_available']) || !empty($c['smart_classrooms']) || !empty($c['digital_library_access'])) {
            $addMasterFacility('I.T Infrastructure');
            $addMasterFacility('Wifi');
        }
        if (!empty($c['food_facility'])) {
            $addMasterFacility('Cafeteria');
            $addMasterFacility('Meals');
        }
        if (!empty($c['hostel_available']) || (!empty($c['hostel_type']) && $c['hostel_type'] !== 'None')) {
            $hType = $c['hostel_type'] ?? '';
            if ($hType === 'Boys' || $hType === 'Both') $addMasterFacility('Boys Hostel');
            if ($hType === 'Girls' || $hType === 'Both') $addMasterFacility('Girls Hostel');
            if ($hType !== 'Boys' && $hType !== 'Girls') {
                $addMasterFacility('Boys Hostel');
                $addMasterFacility('Girls Hostel');
            }
        }
        if (!empty($c['school_type'])) {
            $addMasterFacility('Drinking Water');
        }

        // Check events and clubs for dance, debate, drama
        $combinedExtras = '';
        if (!empty($c['events_and_activities']) && is_array($c['events_and_activities'])) {
            $combinedExtras .= ' ' . json_encode($c['events_and_activities']);
        }
        if (!empty($c['clubs_and_committees']) && is_array($c['clubs_and_committees'])) {
            $combinedExtras .= ' ' . json_encode($c['clubs_and_committees']);
        }
        if (!empty($combinedExtras)) {
            $extrasLower = strtolower($combinedExtras);
            if (str_contains($extrasLower, 'dance')) $addMasterFacility('Dancing');
            if (str_contains($extrasLower, 'debate') || str_contains($extrasLower, 'elocution')) $addMasterFacility('Debate');
            if (str_contains($extrasLower, 'drama') || str_contains($extrasLower, 'theatre')) $addMasterFacility('Drama');
        }

        return array_values(array_unique(array_filter($matched)));
    }
}

