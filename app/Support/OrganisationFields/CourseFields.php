<?php

namespace App\Support\OrganisationFields;

/**
 * Which programme (organisation_courses) fields belong to which organisation type, and how the ones the hand-written edit blocks do not
 * show are drawn. One source of truth for three things:
 *   1. the field catalogue (a University is not asked for coaching-batch or school-board fields);
 *   2. the extra inputs on the programme edit page (everything relevant that the type's own block does not already contain);
 *   3. the save step (blank number boxes become NULL, not an invalid '').
 * Types: 1 University, 2 College, 3 Institute (coaching), 4 School, 9 E-Learning platform. The other types have no programmes.
 */
class CourseFields
{
    public const TYPES = [1, 2, 3, 4, 9];
    private const HIGHER = [1, 2, 3, 9];
    private const COACHING = [3, 9];
    /** a coaching institute's programme has one mode (Delivery Mode) and its fee range as two numbers (fee_min, fee_max) */
    private const NOT_COACHING_INSTITUTE = [1, 2, 9];
    private const INSTITUTE = [3];

    /** field => types it applies to. A field that is not listed applies to every programme type. */
    private const ONLY = [
        'course_id' => self::HIGHER, 'program_level_id' => self::HIGHER, 'stream_offered_id' => self::HIGHER, 'discipline_id' => self::HIGHER,
        'duration' => self::HIGHER, 'delivery_mode' => self::HIGHER, 'mode' => self::NOT_COACHING_INSTITUTE, 'average_course_fee_range' => self::NOT_COACHING_INSTITUTE,
        'career_prospects' => self::HIGHER, 'provisional_admission' => [1, 2], 'placement_details' => [1, 2, 9], 'rating' => [1, 2, 9], 'roi' => [1, 2, 9],
        'industrial_collaboration' => [1, 2], 'internship_ranking' => [1, 2],
        'program_url' => [9],
        'fee_after_scholarship' => [1, 2, 9],
        'transport_fee' => [4], 'hostel_fee' => [4],
        'school_type' => [4], 'education_board' => [4], 'board_affiliation_number' => [4], 'medium_of_instruction' => [4], 'grade_range' => [4],
        'student_strength' => [4], 'total_teachers' => [4], 'student_teacher_ratio' => [4], 'average_class_size' => [4],
        'total_batches' => self::COACHING, 'average_batch_size' => self::COACHING, 'separate_batches_for_droppers' => self::COACHING, 'merit_based_batching' => self::COACHING,
        'total_faculty_count' => self::COACHING, 'senior_faculty_count' => self::COACHING, 'average_faculty_experience_years' => self::COACHING,
        'visiting_faculty_available' => self::COACHING, 'doubt_solving_mode' => self::COACHING, 'personal_mentorship_available' => self::COACHING,
        'extra_classes_for_weak_students' => self::COACHING, 'parent_counselling_available' => self::COACHING, 'study_material_type' => self::COACHING,
        'dpp_provided' => self::COACHING, 'test_series_available' => self::COACHING, 'tests_per_month' => self::COACHING, 'online_test_platform_available' => self::COACHING,
        'total_selections_all_time' => self::COACHING, 'selections_last_year' => self::COACHING, 'highest_rank_achieved' => self::COACHING, 'average_selection_rate' => self::COACHING,
        // coaching institute programmes only (App\Support\Institutes\ProgramFields; drawn by the institute_program_extras partial)
        'product_type' => self::INSTITUTE, 'target_classes' => self::INSTITUTE, 'access_validity_months' => self::INSTITUTE, 'demo_class_available' => self::INSTITUTE,
        'demo_video_url' => self::INSTITUTE, 'total_tests' => self::INSTITUTE, 'full_syllabus_tests_count' => self::INSTITUTE, 'sectional_tests_count' => self::INSTITUTE,
        'all_india_rank_available' => self::INSTITUTE, 'performance_analysis_available' => self::INSTITUTE, 'early_bird_discount_percent' => self::INSTITUTE,
        'scholarship_discount_max_percent' => self::INSTITUTE, 'emi_amount' => self::INSTITUTE, 'emi_tenure_months' => self::INSTITUTE, 'gst_included' => self::INSTITUTE,
        'fee_includes' => self::INSTITUTE, 'fee_min' => self::INSTITUTE, 'fee_max' => self::INSTITUTE,
    ];

    /** Fields the hand-written block of each type already contains (the extra-fields partial must not draw them twice). */
    private const HAND_CODED = [
        1 => ['course_id', 'mode', 'fees', 'total_fees', 'student_strength', 'fees_structure', 'eligibility', 'admission_process', 'provisional_admission', 'curriculum', 'career_prospects', 'placement_details', 'rating', 'roi', 'industrial_collaboration', 'internship_ranking', 'course_languages'],
        2 => ['course_id', 'mode', 'fees', 'total_fees', 'student_strength', 'fees_structure', 'eligibility', 'admission_process', 'provisional_admission', 'curriculum', 'career_prospects', 'placement_details', 'rating', 'roi', 'industrial_collaboration', 'internship_ranking', 'course_languages'],
        3 => ['academic_unit_name', 'course_id', 'delivery_mode', 'total_fees', 'course_languages', 'total_selections_all_time', 'selections_last_year', 'highest_rank_achieved', 'average_selection_rate',
            'test_series_available', 'tests_per_month', 'installment_available', 'scholarship_available', 'refund_policy_available'],
        4 => ['academic_unit_name', 'school_type', 'course_languages', 'total_fees', 'education_board', 'grade_range', 'medium_of_instruction', 'student_strength', 'total_teachers', 'average_class_size', 'transport_fee', 'hostel_fee'],
        9 => ['course_id', 'mode', 'duration', 'total_fees', 'course_languages', 'rating', 'roi', 'eligibility', 'curriculum', 'career_prospects', 'fees_structure'],
    ];

    /** How each extra input is drawn. kind: text | number | select | multiselect | switch | textarea | master. */
    public const DEFS = [
        'academic_unit_name' => ['text', 'col' => 6, 'hint' => 'Shown instead of the master course name when filled'],
        'program_url' => ['text', 'col' => 6, 'ph' => 'https://... the course page on the platform', 'hint' => 'The official course page; the Enrollzy course page links to it'],
        'program_level_id' => ['master', 'model' => \App\Models\ProgramLevel::class, 'col' => 4],
        'stream_offered_id' => ['master', 'model' => \App\Models\StreamOffered::class, 'col' => 4],
        'discipline_id' => ['master', 'model' => \App\Models\Discipline::class, 'col' => 4],
        'duration' => ['text', 'ph' => 'e.g. 4 Years'],
        'mode' => ['select', 'options' => ['Regular', 'Online', 'Distance', 'Part-time']],
        'placement_details' => ['textarea'],
        'delivery_mode' => ['select', 'options' => ['Classroom', 'Online', 'Hybrid']],
        'fees' => ['text', 'ph' => 'e.g. 1,50,000 per year'],
        'fee_after_scholarship' => ['number', 'step' => '1', 'ph' => 'e.g. 115000', 'hint' => 'Total programme fee after the scholarship every student gets (keep Total Fees = the regular fee). The website shows both.'],
        'annual_fee_range' => ['text', 'ph' => 'e.g. ₹1.5L - ₹2.5L'],
        'admission_fee' => ['text'],
        'fee_payment_frequency' => ['multiselect', 'options' => ['Annual', 'Semester', 'Half-Yearly', 'Quarterly', 'Monthly', 'One-time']],
        'average_course_fee_range' => ['text'],
        'installment_available' => ['switch'], 'scholarship_available' => ['switch'], 'refund_policy_available' => ['switch'],
        'eligibility' => ['textarea'], 'admission_process' => ['textarea'], 'curriculum' => ['textarea'], 'fees_structure' => ['textarea'], 'career_prospects' => ['textarea'],
        'board_affiliation_number' => ['text'], 'student_teacher_ratio' => ['text', 'ph' => 'e.g. 20:1'],
        'total_batches' => ['number'], 'average_batch_size' => ['number'], 'separate_batches_for_droppers' => ['switch'], 'merit_based_batching' => ['switch'],
        'total_faculty_count' => ['number'], 'senior_faculty_count' => ['number'], 'average_faculty_experience_years' => ['number'],
        'visiting_faculty_available' => ['switch'], 'doubt_solving_mode' => ['select', 'options' => ['One-on-one', 'Doubt desk', 'Online chat', 'Mixed']],
        'personal_mentorship_available' => ['switch'], 'extra_classes_for_weak_students' => ['switch'], 'parent_counselling_available' => ['switch'],
        'study_material_type' => ['text', 'col' => 8, 'ph' => 'e.g. Printed modules + online'],
        'dpp_provided' => ['switch'], 'test_series_available' => ['switch'], 'tests_per_month' => ['number'], 'online_test_platform_available' => ['switch'],
        'selections_last_year' => ['number'], 'average_selection_rate' => ['number', 'step' => '0.01', 'max' => 100, 'ph' => 'e.g. 62.5 (per cent)'],
        'student_strength' => ['text'], 'total_teachers' => ['text'], 'average_class_size' => ['text'], 'highest_rank_achieved' => ['number', 'ph' => 'e.g. 15 for AIR 15'], 'total_selections_all_time' => ['number'],
        'verified_reviews_only' => ['switch'],
        'meta_title' => ['text', 'col' => 12], 'meta_description' => ['textarea'],
    ];

    /** Several choices kept in one text column as "Annual, Semester" (a single older value reads the same). */
    public const LIST_COLUMNS = ['fee_payment_frequency'];

    /** "Annual, Semester" (or a list from the form) -> ['Annual', 'Semester']. */
    public static function listValues($v): array
    {
        $items = is_array($v) ? $v : explode(',', (string) $v);
        return array_values(array_unique(array_filter(array_map(fn ($x) => trim((string) $x), $items), fn ($x) => $x !== '')));
    }

    /** Plain integer columns (nullable): a blank box must be saved as NULL. */
    public const INT_COLUMNS = ['total_batches', 'average_batch_size', 'total_faculty_count', 'senior_faculty_count', 'average_faculty_experience_years', 'tests_per_month',
        'total_selections_all_time', 'selections_last_year', 'highest_rank_achieved', 'access_validity_months', 'total_tests', 'full_syllabus_tests_count', 'sectional_tests_count',
        'emi_amount', 'emi_tenure_months', 'fee_min', 'fee_max'];
    /** Columns whose blank value is saved as NULL (ids and the like). */
    public const NULLABLE_BLANK = ['program_level_id', 'stream_offered_id', 'discipline_id', 'average_selection_rate', 'early_bird_discount_percent', 'scholarship_discount_max_percent', 'product_type', 'demo_video_url', 'program_url', 'fee_after_scholarship'];
    /** Percent columns (DECIMAL 5,2). */
    public const PERCENT_COLUMNS = ['average_selection_rate', 'early_bird_discount_percent', 'scholarship_discount_max_percent'];

    /**
     * A value for a number column from free text (the AI updater): "1,200+" -> 1200, "AIR 15" -> 15, "62.5%" -> 62.5; no number, or out of range, -> null.
     * Other fields are returned unchanged.
     */
    public static function toColumnValue(string $field, $value)
    {
        $int = in_array($field, self::INT_COLUMNS, true);
        $pct = in_array($field, self::PERCENT_COLUMNS, true);
        if ((!$int && !$pct) || is_array($value) || $value === null || is_bool($value)) return $value;
        if (!preg_match($int ? '/\d+/' : '/\d+(\.\d+)?/', str_replace(',', '', (string) $value), $m)) return null;
        $n = $int ? (int) $m[0] : round((float) $m[0], 2);
        return ($int && $n > 4294967295) || ($pct && $n > 100) ? null : $n;
    }

    public static function appliesTo(string $field, int $typeId): bool
    {
        if (!in_array($typeId, self::TYPES, true)) return false;
        return !isset(self::ONLY[$field]) || in_array($typeId, self::ONLY[$field], true);
    }

    /** Catalogue field names relevant to this organisation type (null input = every type). Types without programmes get an empty list. */
    public static function filter(array $names, int $typeId): array
    {
        return array_values(array_filter($names, fn ($n) => self::appliesTo($n, $typeId)));
    }

    /** A university's or college's course is a master course: its name, level, stream, discipline and duration come from it. */
    private const FROM_MASTER = ['academic_unit_name', 'program_level_id', 'stream_offered_id', 'discipline_id', 'duration'];
    /** Not asked for a university's or college's course: SEO, and the delivery mode (the Mode dropdown covers it). */
    private const NOT_FOR_UNI = ['meta_title', 'meta_description', 'delivery_mode'];

    /** Relevant fields the type's own block does not draw: these are drawn by the extra-fields partial. In catalogue order (order of DEFS). */
    public static function extra(int $typeId): array
    {
        $hand = array_flip(self::HAND_CODED[$typeId] ?? []);
        $out = [];
        foreach (array_keys(self::DEFS) as $f) {
            if (in_array($typeId, [1, 2], true) && (in_array($f, self::FROM_MASTER, true) || in_array($f, self::NOT_FOR_UNI, true))) continue;
            if (self::appliesTo($f, $typeId) && !isset($hand[$f])) $out[] = $f;
        }
        return $out;
    }
}
