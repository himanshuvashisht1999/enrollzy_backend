<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Organisation extends Model
{
    use \App\Models\Quality\Concerns\HasQualityRecords;

    /** organisation_types ids used in code. */
    public const TYPE_EXAM_CONDUCTING_BODY = 5;
    public const TYPE_COUNSELLING_BODY = 6;

    /** "University Type" choices (organisation forms, filtered pages). */
    public const UNIVERSITY_TYPES = ['Central', 'State', 'Deemed', 'Private', 'International', 'Institution of National Importance (Autonomous)'];

    protected $fillable = [
        'name',
        'sort_order',
        'organisation_type_id',
        'campus_type_new_id',
        'organisation_id_number',
        'brand_type',
        'franchise_partner_name',
        'franchise_start_year',
        'brand_compliance_verified',
        'central_authority',
        'head_office_location',
        'slug',
        'status',
        'is_top',
        'is_online_partner',   // Enrollzy's online admission partner university (shown first on the Online Degrees pages)
        // University Specific (Core)
        'university_id',
        'affiliating_organisation_id', // a college's university
        'legal_entity_type',           // affiliated / autonomous / constituent college, or the university's legal type
        'brand_name',
        'short_name',
        'logo_url',
        'cover_image_url',
        'established_year',
        'university_type',
        'ownership_type',
        'about_university',
        'vision_mission',
        'core_values',
        // Legal & Regulatory
        'degree_awarding_authority',
        'recognition_documents',
        // Governance
        'governing_body_name',
        'chancellor_name',
        'vice_chancellor_name',
        'autonomous_status',
        'university_category',
        'number_of_campuses',
        'number_of_constituent_colleges',
        'number_of_affiliated_colleges',
        // Academic
        'levels_offered',
        // Institute Specific
        'institute_id',
        'about_organisation',
        'registered_entity_name',
        'registration_number',
        'gst_registered',
        'gst_number',
        'pan_number',
        'legal_documents_urls',
        // School Specific (Type 4)
        'school_id',
        'managing_trust_or_society_name',
        'minority_status',
        'minority_type',
        'education_boards_supported',
        'medium_of_instruction_supported',
        'international_curriculum_supported',
        'education_levels_supported',
        'streams_supported',
        'pedagogy_model',
        'focus_areas',
        'centralized_curriculum_framework',
        'centralized_teacher_training',
        'centralized_assessment_policy',
        'centralized_lms_available',
        'centralized_parent_communication_system',
        'child_safety_policy_available',
        'posco_compliance_policy',
        'anti_bullying_policy',
        'mental_health_policy',
        'teacher_background_verification_policy',
        'total_schools_count',
        'cities_present_in',
        'states_present_in',
        'national_presence',
        'international_presence',
        'flagship_schools',
        'official_website',
        'admission_portal_url',
        'parent_portal_url',
        'student_portal_url',
        'mobile_app_available',
        'average_rating',
        'total_reviews',
        'awards_and_recognition',
        'schema_type',
        'meta_title',
        'meta_description',
        'canonical_url',
        'claimed_by_organization',
        'verification_status',
        // Exam Conducting Body Specific
        'exam_conducting_body_id',
        'abbreviation',
        'mandate_description',
        'authority_type',
        'parent_ministry',
        'established_by',
        'legal_act_reference',
        'headquarters_location',
        'jurisdiction_scope',
        'functions',
        'exam_types_conducted',
        'evaluation_methods',
        'exams_conducted_ids',
        'annual_exam_volume_estimate',
        'average_candidates_per_year',
        'exam_modes_supported',
        'question_bank_managed',
        'normalization_process_available',
        'multi_language_support',
        'remote_proctoring_supported',
        'exam_centres_management_type',
        'technology_partners',
        'logistics_partners',
        'data_security_standards',
        'result_declaration_policy_summary',
        'score_validity_period',
        're_evaluation_allowed',
        're_evaluation_process_summary',
        'data_retention_policy',
        'grievance_redressal_mechanism',
        'candidate_portal_url',
        'helpdesk_contact_number',
        'helpdesk_email',
        'official_notifications_urls',
        'faq_url',
        'rti_applicable',
        'audit_conducted',
        'exam_fairness_policy',
        'anti_malpractice_measures',
        'whistleblower_policy_available',
        'awards_or_recognition',
        'media_mentions',
        'public_trust_score',
        'focus_keywords',
        'claimed_by_authority',
        'data_source',
        'confidence_score',
        'last_updated_on',
        // Counselling Body Specific
        'counselling_body_id',
        'parent_ministry_or_department',
        'legal_reference_document_url',
        'jurisdiction_states',
        'counselling_functions',
        'counselling_types_supported',
        'education_domains_supported',
        'counselling_levels_supported',
        'exams_used_for_counselling_ids',
        'allocation_basis',
        'rank_source_validation_required',
        'multiple_exam_support',
        'seat_matrix_management',
        'seat_matrix_source',
        'quota_types_managed',
        'reservation_policy_reference',
        'seat_conversion_rules_supported',
        'rounds_supported',
        'round_types',
        'choice_locking_mandatory',
        'seat_upgradation_allowed',
        'withdrawal_rules_summary',
        'exit_rules_summary',
        'counselling_fee_collection_supported',
        'fee_collection_mode',
        'refund_processing_responsibility',
        'security_deposit_handling',
        'candidate_login_system_available',
        'choice_filling_system_available',
        'auto_seat_allocation_engine',
        'api_integration_supported',
        'institution_reporting_interface_available',
        'document_verification_mode',
        'institution_confirmation_process_summary',
        'mis_reporting_controls',
        'appeal_process_summary',
        'grievance_contact_details',
        'candidate_guidelines_url',
        'years_of_operation',
        'annual_candidate_volume',
        'institutions_covered_count',
        'states_covered_count',
        // Coaching institute (type 3), brand level
        'coaching_category_ids',
        'exams_prepared_for',
        'teaching_modes',
        'whatsapp_number',
        'facebook_url',
        'instagram_url',
        'youtube_url',
        'telegram_url',
        'play_store_url',
        'app_store_url',
        'founder_name',
        'director_name',
        'scholarship_test_name',
        'scholarship_test_dates',
        'scholarship_test_url',
        'scholarship_test_classes',
        'scholarship_test_mode',
        'scholarship_test_fee',
        'scholarship_test_benefit',
        'franchise_available',
        'franchise_contact_name',
        'franchise_contact_phone',
        'franchise_contact_email',
        'cin_number',
        'udyam_number',
    ];

    public const BRAND_TYPES = [
        'Independent',
        'Chain',
        'Franchise'
    ];

    protected $casts = [
        'status' => 'boolean',
        'core_values' => 'array',
        'degree_awarding_authority' => 'boolean',
        'ugc_recognized' => 'boolean',
        'aicte_approved' => 'boolean',
        'naac_accredited' => 'boolean',
        'autonomous_status' => 'boolean',
        'international_accreditations' => 'array',
        'statutory_approvals' => 'array',
        'recognition_documents' => 'array',
        'levels_offered' => 'array',
        // Institute Casts
        'gst_registered' => 'boolean',
        'legal_documents_urls' => 'array',
        // School Casts
        'minority_status' => 'boolean',
        'education_boards_supported' => 'array',
        'medium_of_instruction_supported' => 'array',
        'international_curriculum_supported' => 'boolean',
        'education_levels_supported' => 'array',
        'streams_supported' => 'array',
        'focus_areas' => 'array',
        'centralized_curriculum_framework' => 'boolean',
        'centralized_teacher_training' => 'boolean',
        'centralized_assessment_policy' => 'boolean',
        'centralized_lms_available' => 'boolean',
        'centralized_parent_communication_system' => 'boolean',
        'child_safety_policy_available' => 'boolean',
        'posco_compliance_policy' => 'boolean',
        'anti_bullying_policy' => 'boolean',
        'mental_health_policy' => 'boolean',
        'teacher_background_verification_policy' => 'boolean',
        'cities_present_in' => 'array',
        'states_present_in' => 'array',
        'national_presence' => 'boolean',
        'international_presence' => 'boolean',
        'flagship_schools' => 'array',
        'mobile_app_available' => 'boolean',
        'awards_and_recognition' => 'array',
        'claimed_by_organization' => 'boolean',
        'average_rating' => 'decimal:2',
        // Coaching institute (type 3)
        'coaching_category_ids' => 'array',
        'exams_prepared_for' => 'array',
        'teaching_modes' => 'array',
        'franchise_available' => 'boolean',
        // Exam Conducting Body Casts
        'functions' => 'array',
        'exam_types_conducted' => 'array',
        'evaluation_methods' => 'array',
        'exams_conducted_ids' => 'array',
        'exam_modes_supported' => 'array',
        'question_bank_managed' => 'boolean',
        'normalization_process_available' => 'boolean',
        'multi_language_support' => 'boolean',
        'remote_proctoring_supported' => 'boolean',
        'technology_partners' => 'array',
        'logistics_partners' => 'array',
        're_evaluation_allowed' => 'boolean',
        'official_notifications_urls' => 'array',
        'rti_applicable' => 'boolean',
        'audit_conducted' => 'boolean',
        'anti_malpractice_measures' => 'array',
        'whistleblower_policy_available' => 'boolean',
        'awards_or_recognition' => 'array',
        'media_mentions' => 'array',
        'focus_keywords' => 'array',
        'claimed_by_authority' => 'boolean',
        'last_updated_on' => 'datetime',
        // Counselling Body Casts
        'jurisdiction_states' => 'array',
        'counselling_functions' => 'array',
        'counselling_types_supported' => 'array',
        'education_domains_supported' => 'array',
        'counselling_levels_supported' => 'array',
        'exams_used_for_counselling_ids' => 'array',
        'rank_source_validation_required' => 'boolean',
        'multiple_exam_support' => 'boolean',
        'seat_matrix_management' => 'boolean',
        'quota_types_managed' => 'array',
        'seat_conversion_rules_supported' => 'boolean',
        'round_types' => 'array',
        'choice_locking_mandatory' => 'boolean',
        'seat_upgradation_allowed' => 'boolean',
        'counselling_fee_collection_supported' => 'boolean',
        'security_deposit_handling' => 'boolean',
        'candidate_login_system_available' => 'boolean',
        'choice_filling_system_available' => 'boolean',
        'auto_seat_allocation_engine' => 'boolean',
        'api_integration_supported' => 'boolean',
        'institution_reporting_interface_available' => 'boolean',
    ];

    protected static function boot()
    {
        parent::boot();

        static::creating(function ($organisation) {
            if (empty($organisation->slug)) {
                $slug = \Illuminate\Support\Str::slug($organisation->name);
                $originalSlug = $slug;
                $count = 1;
                while (\App\Models\Organisation::where('slug', $slug)->exists()) {
                    $slug = $originalSlug . '-' . $count;
                    $count++;
                }
                $organisation->slug = $slug;
            }

            if (empty($organisation->organisation_id_number)) {
                $organisation->organisation_id_number = 'ORG-' . strtoupper(\Illuminate\Support\Str::random(8));
            }

            // Auto-generate UUID for university_id if empty and type is University (1, 2)
            if (in_array($organisation->organisation_type_id, [1, 2]) && empty($organisation->university_id)) {
                $organisation->university_id = (string) \Illuminate\Support\Str::uuid();
            }

            // Auto-generate UUID for institute_id if empty and type is Institute (3)
            if ($organisation->organisation_type_id == 3 && empty($organisation->institute_id)) {
                $organisation->institute_id = (string) \Illuminate\Support\Str::uuid();
            }

            // Auto-generate UUID for school_id if empty and type is School (4)
            if ($organisation->organisation_type_id == 4 && empty($organisation->school_id)) {
                $organisation->school_id = (string) \Illuminate\Support\Str::uuid();
            }

            // Auto-generate UUID for exam_conducting_body_id if empty and type is Exam Conducting Body (5)
            if ($organisation->organisation_type_id == 5 && empty($organisation->exam_conducting_body_id)) {
                $organisation->exam_conducting_body_id = (string) \Illuminate\Support\Str::uuid();
            }

            // Auto-generate UUID for counselling_body_id if empty and type is Counselling Body (6)
            if ($organisation->organisation_type_id == 6 && empty($organisation->counselling_body_id)) {
                $organisation->counselling_body_id = (string) \Illuminate\Support\Str::uuid();
            }
        });

        static::deleting(function ($organisation) {
            // 1. Delete all campuses (withTrashed so soft-deleted ones are fully purged, which also cascades to their departments & courses)
            $organisation->campuses()->withTrashed()->get()->each(function ($campus) {
                $campus->forceDelete();
            });

            // 2. Delete any departments directly under this organisation that didn't have a campus or were missed
            $organisation->departments()->withTrashed()->get()->each(function ($department) {
                $department->forceDelete();
            });

            // 3. Delete any remaining organisation courses directly under this organisation
            $organisation->organisationCourses()->delete();

            // 4. Delete any organisation school courses
            if (\Illuminate\Support\Facades\Schema::hasTable('organisation_school_courses')) {
                \Illuminate\Support\Facades\DB::table('organisation_school_courses')
                    ->where('organisation_id', $organisation->id)
                    ->delete();
            }

            // 5. Clean up auxiliary tables
            if (method_exists($organisation, 'awards')) {
                $organisation->awards()->delete();
            }
            if (method_exists($organisation, 'sports')) {
                $organisation->sports()->delete();
            }
            if (method_exists($organisation, 'academicResults')) {
                $organisation->academicResults()->delete();
            }
            if (method_exists($organisation, 'feeStructures')) {
                $organisation->feeStructures()->delete();
            }
            if (method_exists($organisation, 'admissionRoutes')) {
                $organisation->admissionRoutes()->delete();
            }
            if (method_exists($organisation, 'accreditations')) {
                $organisation->accreditations()->detach();
            }
            // E-Learning Clean up
            if (method_exists($organisation, 'elearning') && $organisation->elearning) {
                $organisation->elearning()->delete();
            }
            if (method_exists($organisation, 'partners')) {
                $organisation->partners()->delete();
            }
            if (method_exists($organisation, 'instructors')) {
                $organisation->instructors()->delete();
            }
            if (method_exists($organisation, 'leaders')) {
                $organisation->leaders()->delete();
            }
            if (method_exists($organisation, 'elearningDomains')) {
                $organisation->elearningDomains()->delete();
            }
            if (method_exists($organisation, 'documents')) {
                $organisation->documents->each(function ($doc) {
                    if ($doc->file_path && file_exists(public_path($doc->file_path))) {
                        @unlink(public_path($doc->file_path));
                    }
                });
                $organisation->documents()->delete();
            }
        });
    }

    public function documents()
    {
        return $this->hasMany(OrganisationDocument::class)->orderBy('sort_order', 'asc');
    }

    /** the institute's own photos and videos (a branch's carry its campus_id) */
    public function media()
    {
        return $this->hasMany(OrganisationMedia::class)->where('campus_id', '')->orderBy('sort_order')->orderBy('id');
    }

    public function scopeOrdered($query)
    {
        return $query->orderBy('sort_order', 'asc')->orderBy('name', 'asc');
    }

    /** the status as the edit forms' select shows it: saved as 1 / 0 / 2 (OrganisationController maps the words back) */
    public function getStatusLabelAttribute(): string
    {
        $raw = $this->attributes['status'] ?? null; // the saved number (the boolean cast would read Archived, 2, as true)
        if ($raw === null) return 'Active'; // a new organisation: the forms' default, as before
        return [0 => 'Inactive', 1 => 'Active', 2 => 'Archived'][(int) $raw] ?? 'Inactive';
    }

    public function departments()
    {
        return $this->hasMany(Department::class)->orderBy('sort_order', 'asc')->orderBy('department_name', 'asc');
    }

    public function courses()
    {
        return $this->hasMany(OrganisationCourse::class)->orderBy('sort_order', 'asc');
    }

    public function organisationCourses()
    {
        return $this->hasMany(OrganisationCourse::class)->orderBy('sort_order', 'asc');
    }

    public function organisationType()
    {
        return $this->belongsTo(OrganisationType::class);
    }

    public function campusType()
    {
        return $this->belongsTo(CampusType::class);
    }

    public function accreditations()
    {
        return $this->belongsToMany(AccreditationApproval::class, 'organisation_accreditations');
    }

    public function awards()
    {
        return $this->hasMany(OrganisationAward::class);
    }

    public function sports()
    {
        return $this->hasMany(OrganisationSport::class);
    }

    public function organisationSubType()
    {
        return $this->belongsTo(OrganisationSubType::class);
    }

    public function academicResults()
    {
        return $this->hasMany(OrganisationAcademicResult::class);
    }

    public function feeStructures()
    {
        return $this->hasMany(OrganisationFee::class);
    }

    public function admissionRoutes()
    {
        return $this->hasMany(AdmissionRoute::class);
    }

    /** A college's university (Affiliated to, on the college form). */
    public function affiliatingOrganisation()
    {
        return $this->belongsTo(Organisation::class, 'affiliating_organisation_id');
    }

    public function campuses()
    {
        return $this->hasMany(Campus::class)->orderBy('sort_order', 'asc')->orderBy('campus_name', 'asc');
    }

    public function elearning()
    {
        return $this->hasOne(OrganisationElearning::class);
    }

    public function partners()
    {
        return $this->hasMany(OrganisationPartner::class)->orderBy('sort_order', 'asc');
    }

    public function instructors()
    {
        return $this->hasMany(OrganisationInstructor::class)->orderBy('sort_order', 'asc');
    }

    public function leaders()
    {
        return $this->hasMany(OrganisationLeader::class)->orderBy('sort_order', 'asc');
    }

    public function elearningDomains()
    {
        return $this->hasMany(OrganisationDomain::class)->orderBy('sort_order', 'asc');
    }

    public function facultyMappings()
    {
        return $this->hasMany(FacultyDepartmentMapping::class, 'organisation_id');
    }

    public function faculties()
    {
        return $this->belongsToMany(FacultyProfile::class, 'faculty_department_mapping', 'organisation_id', 'faculty_id')
                    ->withPivot('campus_id', 'department_id', 'designation_id', 'is_primary_department', 'status');
    }
}

