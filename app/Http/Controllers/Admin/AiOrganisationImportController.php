<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Services\GeminiOrganisationScraperService;
use App\Services\OrganisationImportService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class AiOrganisationImportController extends Controller
{
    protected GeminiOrganisationScraperService $scraper;
    protected OrganisationImportService $importer;

    public function __construct(GeminiOrganisationScraperService $scraper, OrganisationImportService $importer)
    {
        $this->scraper = $scraper;
        $this->importer = $importer;
    }

    /**
     * Dedicated full-page view for AI Organisation Auto-Creation
     */
    public function create()
    {
        $organisationTypes = \App\Models\OrganisationType::where('status', true)->orderBy('sort_order')->orderBy('title')->get();
        $organisations = \App\Models\Organisation::select('id', 'name', 'organisation_type_id', 'short_name', 'official_website')
            ->orderBy('name')
            ->get();
        $programLevels = \App\Models\ProgramLevel::where('status', true)->orderBy('title')->get();
        $streams = \App\Models\StreamOffered::where('status', true)->orderBy('title')->get();
        $disciplines = \App\Models\Discipline::where('status', true)->orderBy('title')->get();
        $courses = \App\Models\Course::select('id', 'name', 'program_level_id', 'stream_offered_id', 'discipline_id', 'duration')->orderBy('name')->get();
        $organisation = new \App\Models\Organisation();
        $schoolTypes = \App\Models\CampusTypeNew::where('status', 1)->orderBy('sort_order')->orderBy('title')->get();
        $brandTypes = \App\Models\Organisation::BRAND_TYPES;
        $facilitiesMaster = \App\Models\Facility::with('organisationTypes')->where('status', 1)->orderBy('name')->get();
        $academicClasses = \App\Models\AcademicClass::where('status', 1)->orderBy('sort_order')->orderBy('id')->get();

        return view('admin.organisations.ai_create', compact(
            'organisation',
            'organisationTypes',
            'organisations',
            'programLevels',
            'streams',
            'disciplines',
            'courses',
            'schoolTypes',
            'brandTypes',
            'facilitiesMaster',
            'academicClasses'
        ));
    }

    /**
     * Dedicated view for AI Targeted Incremental Add (Campus, Department, Course)
     */
    public function targetedAdd(Request $request)
    {
        // Only University, College, School organisations as requested
        $allowedTypeIds = \App\Models\OrganisationType::whereIn(\Illuminate\Support\Facades\DB::raw('LOWER(title)'), ['university', 'college', 'school'])->pluck('id')->toArray();
        if (empty($allowedTypeIds)) {
            $allowedTypeIds = [1, 2, 4];
        }

        $organisations = \App\Models\Organisation::whereIn('organisation_type_id', $allowedTypeIds)
            ->select('id', 'name', 'organisation_type_id', 'short_name', 'official_website')
            ->orderBy('name')
            ->get();

        $programLevels = \App\Models\ProgramLevel::where('status', true)->orderBy('title')->get();
        $streams = \App\Models\StreamOffered::where('status', true)->orderBy('title')->get();
        $disciplines = \App\Models\Discipline::where('status', true)->orderBy('title')->get();
        $courses = \App\Models\Course::select('id', 'name', 'program_level_id', 'stream_offered_id', 'discipline_id', 'duration')->orderBy('name')->get();
        $organisationTypes = \App\Models\OrganisationType::whereIn('id', $allowedTypeIds)->get();

        $preSelectedOrgId = $request->query('organisation_id');
        $preSelectedCampusId = $request->query('campus_id');
        $preSelectedDeptId = $request->query('department_id');
        $preSelectedMode = $request->query('mode', 'campus');

        return view('admin.organisations.ai_targeted_add', compact(
            'organisations',
            'organisationTypes',
            'programLevels',
            'streams',
            'disciplines',
            'courses',
            'preSelectedOrgId',
            'preSelectedCampusId',
            'preSelectedDeptId',
            'preSelectedMode'
        ));
    }

    /**
     * AJAX endpoint to get cascading options for Campuses and Departments
     */
    public function cascadingOptions(Request $request)
    {
        $organisationId = $request->query('organisation_id');
        $campusId = $request->query('campus_id');

        $campuses = [];
        $departments = [];

        if ($organisationId) {
            $campuses = \App\Models\Campus::where('organisation_id', $organisationId)
                ->select('id', 'campus_name', 'city')
                ->orderBy('campus_name')
                ->get();
        }

        if ($campusId) {
            $departments = \App\Models\Department::where('campus_id', $campusId)
                ->select('id', 'department_name', 'department_code')
                ->orderBy('department_name')
                ->get();
        } elseif ($organisationId) {
            $departments = \App\Models\Department::where('organisation_id', $organisationId)
                ->select('id', 'department_name', 'department_code')
                ->orderBy('department_name')
                ->get();
        }

        return response()->json([
            'success' => true,
            'campuses' => $campuses,
            'departments' => $departments
        ]);
    }

    /**
     * AJAX endpoint to preview/generate the AI prompt before extraction
     */
    public function previewPrompt(Request $request)
    {
        @set_time_limit(300);
        @ini_set('max_execution_time', '300');
        @ini_set('memory_limit', '512M');

        $mode = $request->input('mode', 'organisation');

        $rules = [
            'url' => 'nullable|string',
            'mode' => 'required|in:organisation,campus,department,course',
            'reference_urls' => 'nullable|array',
            'reference_urls.*' => 'nullable|string',
            'search_google' => 'nullable',
        ];

        if ($mode === 'organisation') {
            $rules['organisation_type_id'] = 'required|exists:organisation_types,id';
        } elseif ($mode === 'campus') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
        } elseif ($mode === 'department') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
            $rules['target_campus_id'] = 'nullable|exists:campuses,id';
        } elseif ($mode === 'course') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
            $rules['target_campus_id'] = 'nullable|exists:campuses,id';
            $rules['target_department_id'] = 'nullable|exists:departments,id';
        }

        $request->validate($rules);

        try {
            $url = $request->input('url') ?: 'https://www.example.edu';
            $orgType = $request->filled('organisation_type_id') ? \App\Models\OrganisationType::find($request->input('organisation_type_id')) : null;
            $orgTypeId = $orgType ? $orgType->id : 1;
            $orgTypeTitle = $orgType ? $orgType->title : 'University';

            $targetOrgId = $request->input('target_organisation_id');
            $targetOrg = $targetOrgId ? \App\Models\Organisation::find($targetOrgId) : null;
            $targetCampus = $request->filled('target_campus_id') ? \App\Models\Campus::find($request->input('target_campus_id')) : null;
            $targetDepartment = $request->filled('target_department_id') ? \App\Models\Department::find($request->input('target_department_id')) : null;

            if ($targetOrg && $targetOrg->organisationType) {
                $orgTypeTitle = $targetOrg->organisationType->title;
                $orgTypeId = $targetOrg->organisation_type_id;
            }

            $referenceUrls = [];
            if ($request->has('reference_urls') && is_array($request->input('reference_urls'))) {
                foreach ($request->input('reference_urls') as $ref) {
                    $trimmed = trim((string)$ref);
                    if (!empty($trimmed)) {
                        $referenceUrls[] = $trimmed;
                    }
                }
            }

            $targetNames = [];
            if ($request->has('target_names') && is_array($request->input('target_names'))) {
                foreach ($request->input('target_names') as $tName) {
                    $cleanT = trim((string)$tName);
                    if (!empty($cleanT)) {
                        $targetNames[] = $cleanT;
                    }
                }
            }

            $searchGoogle = $request->has('search_google') ? filter_var($request->input('search_google'), FILTER_VALIDATE_BOOLEAN) : true;

            $prompt = $this->scraper->buildExtractionPrompt(
                $url,
                $orgTypeTitle,
                $orgTypeId,
                $referenceUrls,
                $targetOrg,
                '',
                $mode,
                $targetCampus,
                $targetDepartment,
                $searchGoogle,
                $targetNames
            );

            return response()->json([
                'success' => true,
                'prompt' => $prompt,
                'mode' => $mode,
                'target_organisation_name' => $targetOrg ? $targetOrg->name : null,
                'target_campus_name' => $targetCampus ? $targetCampus->campus_name : null,
                'target_department_name' => $targetDepartment ? $targetDepartment->department_name : null,
                'search_google' => $searchGoogle
            ]);
        } catch (\Exception $e) {
            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * AJAX endpoint to extract and research institution data from URL using Gemini / Claude.
     *
     * With "async": answers at once with a job id and does the work after the answer is sent, because Cloudflare cuts any
     * request at 100 seconds (error 524) and a Claude run that opens many official pages takes several minutes. The page
     * then asks extractStatus() every few seconds until the result is there.
     */
    public function extract(Request $request)
    {
        if (!$request->boolean('async')) {
            return $this->extractNow($request);
        }
        $job = \Illuminate\Support\Str::random(40);
        $adminId = auth('admin')->id();
        \Illuminate\Support\Facades\Cache::put('ai_extract_job:' . $job, ['status' => 'running', 'admin' => $adminId, 'started' => now()->toIso8601String()], now()->addHours(2));
        app()->terminating(function () use ($request, $job, $adminId) {
            @ignore_user_abort(true);
            @set_time_limit(1200);
            try {
                $result = $this->extractNow($request)->getData(true);
            } catch (\Illuminate\Validation\ValidationException $e) {
                $result = ['success' => false, 'message' => implode(' ', \Illuminate\Support\Arr::flatten($e->errors()))];
            } catch (\Throwable $e) {
                Log::error('AI Organisation Extract (background) Error: ' . $e->getMessage());
                $result = ['success' => false, 'message' => $e->getMessage()];
            }
            \Illuminate\Support\Facades\Cache::put('ai_extract_job:' . $job, ['status' => 'done', 'admin' => $adminId, 'result' => $result], now()->addHours(2));
        });
        return response()->json(['success' => true, 'queued' => true, 'job' => $job]);
    }

    /** The result of a background extraction: {"status":"running"} until it is done, then the same reply extract() gives. */
    public function extractStatus(string $job)
    {
        $state = \Illuminate\Support\Facades\Cache::get('ai_extract_job:' . $job);
        if (!$state || (int) ($state['admin'] ?? 0) !== (int) auth('admin')->id()) {
            return response()->json(['status' => 'unknown', 'success' => false, 'message' => 'This extraction is not known (it may have expired). Please run it again.'], 404);
        }
        if (($state['status'] ?? '') !== 'done') {
            return response()->json(['status' => 'running', 'started' => $state['started'] ?? null]);
        }
        return response()->json(['status' => 'done'] + (array) ($state['result'] ?? ['success' => false, 'message' => 'No result was saved.']));
    }

    protected function extractNow(Request $request)
    {
        @set_time_limit(300);
        @ini_set('max_execution_time', '300');
        @ini_set('memory_limit', '512M');

        $mode = $request->input('mode', 'organisation');

        $rules = [
            'url' => 'required|url',
            'mode' => 'required|in:organisation,campus,department,course',
            'reference_urls' => 'nullable|array',
            'reference_urls.*' => 'nullable|string',
            'custom_prompt' => 'nullable|string',
            'search_google' => 'nullable',
            'engine' => 'nullable|in:gemini,claude',
        ];

        if ($mode === 'organisation') {
            $rules['organisation_type_id'] = 'required|exists:organisation_types,id';
        } elseif ($mode === 'campus') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
        } elseif ($mode === 'department') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
            $rules['target_campus_id'] = 'nullable|exists:campuses,id';
        } elseif ($mode === 'course') {
            $rules['target_organisation_id'] = 'required|exists:organisations,id';
            $rules['target_campus_id'] = 'nullable|exists:campuses,id';
            $rules['target_department_id'] = 'nullable|exists:departments,id';
        }

        $request->validate($rules);
        // Create by Gemini or Create by Claude: the same master command either way
        $this->scraper->useEngine($request->input('engine'));
        if ($this->scraper->engine() === 'claude') { @set_time_limit(600); @ini_set('max_execution_time', '600'); }

        try {
            $orgType = $request->filled('organisation_type_id') ? \App\Models\OrganisationType::find($request->input('organisation_type_id')) : null;
            $orgTypeId = $orgType ? $orgType->id : 1;
            $orgTypeTitle = $orgType ? $orgType->title : 'University';

            $targetOrgId = $request->input('target_organisation_id');
            $targetOrg = $targetOrgId ? \App\Models\Organisation::find($targetOrgId) : null;
            $targetCampus = $request->filled('target_campus_id') ? \App\Models\Campus::find($request->input('target_campus_id')) : null;
            if (!$targetCampus && $targetOrg) {
                $targetCampus = \App\Models\Campus::where('organisation_id', $targetOrg->id)->where('campus_type', 'Main')->first()
                    ?: \App\Models\Campus::where('organisation_id', $targetOrg->id)->first();
            }

            $targetDepartment = $request->filled('target_department_id') ? \App\Models\Department::find($request->input('target_department_id')) : null;

            if ($targetOrg && $targetOrg->organisationType) {
                $orgTypeTitle = $targetOrg->organisationType->title;
                $orgTypeId = $targetOrg->organisation_type_id;
            }

            $referenceUrls = [];
            if ($request->has('reference_urls') && is_array($request->input('reference_urls'))) {
                foreach ($request->input('reference_urls') as $ref) {
                    $trimmed = trim((string)$ref);
                    if (!empty($trimmed) && filter_var($trimmed, FILTER_VALIDATE_URL)) {
                        $referenceUrls[] = $trimmed;
                    }
                }
            }

            $customPrompt = $request->input('custom_prompt');
            $searchGoogle = $request->has('search_google') ? filter_var($request->input('search_google'), FILTER_VALIDATE_BOOLEAN) : true;

            $targetNames = [];
            if ($request->has('target_names') && is_array($request->input('target_names'))) {
                foreach ($request->input('target_names') as $tName) {
                    $cleanT = trim((string)$tName);
                    if (!empty($cleanT)) {
                        $targetNames[] = $cleanT;
                    }
                }
            }

            $data = $this->scraper->extractFromUrl(
                $request->input('url'),
                $orgTypeTitle,
                $orgTypeId,
                $referenceUrls,
                $targetOrg,
                !empty($customPrompt) ? $customPrompt : null,
                $mode,
                $targetCampus,
                $targetDepartment,
                $searchGoogle,
                $targetNames
            );

            $data['mode'] = $mode;
            $data['target_organisation_id'] = $targetOrg ? $targetOrg->id : null;
            $data['target_organisation_name'] = $targetOrg ? $targetOrg->name : null;
            $data['target_campus_id'] = $targetCampus ? $targetCampus->id : null;
            $data['target_campus_name'] = $targetCampus ? $targetCampus->campus_name : null;
            $data['target_department_id'] = $targetDepartment ? $targetDepartment->id : null;
            $data['target_department_name'] = $targetDepartment ? $targetDepartment->department_name : null;

            // Isolate entity arrays according to mode
            if ($mode === 'organisation') {
                if (!isset($data['organisation'])) {
                    $data['organisation'] = [];
                }
                if ($orgType) {
                    $data['organisation']['organisation_type_id'] = $orgType->id;
                    $data['organisation']['organisation_type'] = $orgType->title;
                }
                // Canonical URL must always be blank and Claimed by Organisation must always be unchecked
                $data['organisation']['canonical_url'] = '';
                $data['organisation']['claimed_by_organization'] = false;
                if (isset($data['organisation']['claimed_by_authority'])) {
                    $data['organisation']['claimed_by_authority'] = false;
                }
                $data['campuses'] = [];
                $data['departments'] = [];
                $data['courses'] = [];
            } elseif ($mode === 'campus') {
                $data['organisation'] = [];
                $data['departments'] = [];
                $data['courses'] = [];
                if (!isset($data['campuses']) || !is_array($data['campuses'])) {
                    $data['campuses'] = [];
                } elseif (count($data['campuses']) > 1) {
                    $data['campuses'] = array_slice($data['campuses'], 0, 1);
                }
            } elseif ($mode === 'department') {
                $data['organisation'] = [];
                $data['campuses'] = [];
                $data['courses'] = [];
                if (!isset($data['departments'])) {
                    $data['departments'] = [];
                }
            } elseif ($mode === 'course') {
                $data['organisation'] = [];
                $data['campuses'] = [];
                $data['departments'] = [];
                if (!isset($data['courses'])) {
                    $data['courses'] = [];
                }
            }

            // Ensure canonical_url is blank, claimed_by_organization unchecked, and reviews & ratings are not autofilled by AI (left blank)
            if (!empty($data['organisation']) && is_array($data['organisation'])) {
                $data['organisation']['canonical_url'] = '';
                $data['organisation']['claimed_by_organization'] = false;
                if (isset($data['organisation']['claimed_by_authority'])) {
                    $data['organisation']['claimed_by_authority'] = false;
                }
                $data['organisation']['average_rating'] = null;
                $data['organisation']['total_reviews'] = null;
                $data['organisation']['public_trust_rating'] = null;
                $data['organisation']['reviews'] = [];
                unset($data['organisation']['rating']);
                if (isset($data['organisation']['third_party_ratings'])) {
                    $data['organisation']['third_party_ratings'] = null;
                }
                if (isset($data['organisation']['app_details']) && is_array($data['organisation']['app_details'])) {
                    $data['organisation']['app_details']['android_rating'] = '';
                    $data['organisation']['app_details']['ios_rating'] = '';
                }
            }

            if (!empty($data['campuses']) && is_array($data['campuses'])) {
                foreach ($data['campuses'] as &$cItem) {
                    $cItem['reviews'] = [];
                    $cItem['rating'] = null;
                    $cItem['average_rating'] = null;
                    $cItem['total_reviews'] = null;
                }
                unset($cItem);
            }

            if (!empty($data['courses']) && is_array($data['courses'])) {
                foreach ($data['courses'] as &$crItem) {
                    $crItem['rating'] = null;
                }
                unset($crItem);
            }

            $masters = [
                'courses' => \App\Models\Course::select('id', 'name', 'program_level_id', 'stream_offered_id', 'discipline_id', 'duration')->orderBy('name')->get(),
                'program_levels' => \App\Models\ProgramLevel::select('id', 'title')->orderBy('title')->get(),
                'streams' => \App\Models\StreamOffered::select('id', 'title')->orderBy('title')->get(),
                'disciplines' => \App\Models\Discipline::select('id', 'title')->orderBy('title')->get(),
                'organisation_types' => \App\Models\OrganisationType::select('id', 'title')->orderBy('title')->get(),
                'school_types' => \App\Models\CampusTypeNew::where('status', 1)->orderBy('sort_order')->orderBy('title')->get(),
                'brand_types' => \App\Models\Organisation::BRAND_TYPES,
                'facilities' => \App\Models\Facility::with('organisationTypes:id,title')->where('status', 1)->orderBy('name')->get(['id', 'name', 'icon']),
                'academic_classes' => \App\Models\AcademicClass::where('status', 1)->orderBy('sort_order')->orderBy('id')->get(['id', 'name']),
            ];

            return response()->json([
                'success' => true,
                'data' => $data,
                'mode' => $mode,
                'selected_type_id' => $orgTypeId,
                'target_organisation_id' => $targetOrg ? $targetOrg->id : null,
                'target_organisation_name' => $targetOrg ? $targetOrg->name : null,
                'target_campus_id' => $targetCampus ? $targetCampus->id : null,
                'target_campus_name' => $targetCampus ? $targetCampus->campus_name : null,
                'target_department_id' => $targetDepartment ? $targetDepartment->id : null,
                'target_department_name' => $targetDepartment ? $targetDepartment->department_name : null,
                'masters' => $masters,
                'engine' => $this->scraper->engine(),
                'usage' => $this->scraper->engine() === 'claude' ? \App\Services\ClaudeExtractionService::$lastUsage : null,
                'message' => 'Data extracted and verified successfully.'
            ]);
        } catch (\Exception $e) {
            Log::error('AI Organisation Extract Error: ' . $e->getMessage());

            return response()->json([
                'success' => false,
                'message' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * AJAX endpoint to store reviewed & verified data
     */
    public function store(Request $request)
    {
        @set_time_limit(300);
        @ini_set('max_execution_time', '300');
        @ini_set('memory_limit', '512M');

        $request->validate([
            'extracted_json' => 'required',
        ]);

        try {
            $raw = $request->input('extracted_json');
            $data = is_array($raw) ? $raw : json_decode($raw, true);

            if (!is_array($data)) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid data payload received.'
                ], 422);
            }

            $mode = $data['mode'] ?? 'organisation';
            if ($mode === 'organisation') {
                $data['campuses'] = [];
                $data['departments'] = [];
                $data['courses'] = [];
            } elseif ($mode === 'campus') {
                $data['organisation'] = [];
                $data['departments'] = [];
                $data['courses'] = [];
            } elseif ($mode === 'department') {
                $data['organisation'] = [];
                $data['campuses'] = [];
                $data['courses'] = [];
            } elseif ($mode === 'course') {
                $data['organisation'] = [];
                $data['campuses'] = [];
                $data['departments'] = [];
            }
            if (isset($data['organisation']) && is_array($data['organisation'])) {
                $data['organisation']['canonical_url'] = '';
                $data['organisation']['claimed_by_organization'] = false;
                if (isset($data['organisation']['claimed_by_authority'])) {
                    $data['organisation']['claimed_by_authority'] = false;
                }
            }
            $organisation = $this->importer->saveImportedData($data);
            if ($mode === 'organisation') {
                $this->saveNirfRankings($organisation, $data['organisation'] ?? []);
            }

            if ($mode === 'campus') {
                $message = "Campuses for '{$organisation->name}' created successfully!";
                $redirectUrl = route('admin.organisations.edit', $organisation->id) . '#campuses';
            } elseif ($mode === 'department') {
                $message = "Departments for '{$organisation->name}' created successfully!";
                $redirectUrl = route('admin.organisations.edit', $organisation->id) . '#departments';
            } elseif ($mode === 'course') {
                $message = "Courses for '{$organisation->name}' created successfully!";
                $redirectUrl = route('admin.organisations.edit', $organisation->id) . '#courses';
            } else {
                $message = "Organisation '{$organisation->name}' created successfully!";
                $redirectUrl = route('admin.organisations.edit', $organisation->id);
            }

            session()->flash('success', $message);

            return response()->json([
                'success' => true,
                'message' => $message,
                'redirect_url' => $redirectUrl
            ]);
        } catch (\Exception $e) {
            Log::error('AI Organisation Store Error: ' . $e->getMessage());

            return response()->json([
                'success' => false,
                'message' => 'Failed to save data: ' . $e->getMessage()
            ], 500);
        }
    }

    /**
     * Year-wise NIRF from the create form ("nirf_rankings_json": [{year, category, rank, band}]) becomes unverified ranking
     * records (Quality records), one per year and category. Rows already recorded for that year and category are left alone.
     * A problem here never stops the organisation from being saved: it is logged instead.
     */
    private function saveNirfRankings(\App\Models\Organisation $organisation, array $orgInput): void
    {
        try {
            $rows = $orgInput['nirf_rankings_json'] ?? ($orgInput['nirf_rankings'] ?? []);
            $rows = is_string($rows) ? json_decode($rows, true) : $rows;
            if (!is_array($rows) || !$rows || !\Illuminate\Support\Facades\Schema::hasTable('entity_rankings')) return;

            $body = \App\Models\Quality\RankingBody::where('short_name', 'NIRF')->first();
            if (!$body) return;
            $cats = \App\Models\Quality\RankingCategory::where('ranking_body_id', $body->id)->get()->keyBy(fn ($c) => strtolower($c->name));

            foreach (array_slice($rows, 0, 60) as $r) {
                $year = (int) ($r['year'] ?? 0);
                $cat = $cats[strtolower(trim((string) ($r['category'] ?? '')))] ?? null;
                if ($year < 2016 || $year > now()->year + 1 || !$cat || !$cat->allowsLevel('organisation')) continue;
                $rank = is_numeric($r['rank'] ?? null) && (int) $r['rank'] > 0 ? (int) $r['rank'] : null;
                $band = !$rank && preg_match('/(\d+)\s*[-–]\s*(\d+)/', (string) ($r['band'] ?? ''), $m) && (int) $m[2] >= (int) $m[1] ? [(int) $m[1], (int) $m[2]] : null;
                if (!$rank && !$band) continue;

                $exists = \App\Models\Quality\EntityRanking::where(['entity_type' => 'organisation', 'entity_id' => (string) $organisation->id,
                    'ranking_body_id' => $body->id, 'ranking_category_id' => $cat->id, 'ranking_year' => $year])->exists();
                if ($exists) continue;

                \App\Models\Quality\EntityRanking::create([
                    'entity_type' => 'organisation', 'entity_id' => (string) $organisation->id,
                    'ranking_body_id' => $body->id, 'ranking_category_id' => $cat->id, 'ranking_year' => $year,
                    'rank_exact' => $rank, 'rank_band_from' => $band[0] ?? null, 'rank_band_to' => $band[1] ?? null,
                    'source_url' => 'https://www.nirfindia.org/',
                    'notes' => 'Added by AI (Create by Gemini / Claude) when the organisation was created. Please check it on nirfindia.org and verify.',
                    'created_by' => auth('admin')->id(),
                ]);
            }
        } catch (\Throwable $e) {
            Log::warning('AI create: NIRF rankings not saved for organisation ' . $organisation->id . ': ' . $e->getMessage());
        }
    }
}
