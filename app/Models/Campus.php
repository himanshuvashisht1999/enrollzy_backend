<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;
use Illuminate\Support\Str;

class Campus extends Model
{
    use HasFactory, SoftDeletes, \App\Models\Quality\Concerns\HasQualityRecords;

    protected $keyType = 'string';
    public $incrementing = false;

    protected $guarded = [];

    protected $casts = [
        'established_year' => 'integer',
        'smart_classrooms' => 'boolean',
        'library_available' => 'boolean',
        'digital_library_access' => 'boolean',
        'hostel_available' => 'boolean',
        'medical_facility_available' => 'boolean',
        'transport_available' => 'boolean',
        'parking_available' => 'boolean',
        'cctv_coverage' => 'boolean',
        'fire_safety_certified' => 'boolean',
        'disaster_management_plan' => 'boolean',
        'verification_status' => 'boolean',
        'status' => 'boolean',
        'sports_facilities' => 'array',
        'campus_contact_numbers' => 'array',
        'last_updated_on' => 'datetime',
        'brand_compliance_verified' => 'boolean',
        'science_labs_available' => 'boolean',
        'computer_labs_available' => 'boolean',
        'playground_available' => 'boolean',
        'gps_enabled_buses' => 'boolean',
        'visitor_management_system' => 'boolean',
        'bus_routes' => 'array',
        'exams_prepared_for' => 'array',
        'target_classes' => 'array',
        'class_profile' => 'array',
        'facilities' => 'array',
        'campus_type_new_id' => 'array',
        'coaching_category_ids' => 'array',
        'total_appointed_teachers' => 'integer',
        'male_staff' => 'integer',
        'female_staff' => 'integer',
        'total_enrolled_students' => 'integer',
        'enrolled_boys' => 'integer',
        'enrolled_girls' => 'integer',
        'school_classes' => 'array',
        'reviews' => 'array',
        'events_and_activities' => 'array',
        'notable_alumni' => 'array',
        'clubs_and_committees' => 'array',
        'faqs' => 'array',
        // coaching branch details (InstituteFields)
        'working_days' => 'array',
        'nearby_accommodations' => 'array',
        'reading_room_available' => 'boolean',
        'test_centre_available' => 'boolean',
        'average_rating' => 'decimal:2',
    ];

    /** this branch's photos and videos (organisation_media rows with its id) */
    public function media()
    {
        return $this->hasMany(OrganisationMedia::class, 'campus_id', 'id')->orderBy('sort_order')->orderBy('id');
    }

    /**
     * A readable, unique URL slug for a campus (it shows in /campus-detail/{slug}, /university-detail/{org}/campuses/{slug} and
     * ?campus=): the campus name, then name + city when the name is taken, then a number. No random characters.
     * Soft-deleted campuses count as taken (the unique index covers them).
     */
    public static function uniqueSlug(string $name, ?string $city = null, ?string $ignoreId = null, ?string $orgName = null, ?string $orgShort = null): string
    {
        $base = self::slugBase($name, $orgName, $orgShort);
        $citySlug = Str::slug((string) $city);
        $taken = fn (string $s) => static::withTrashed()->where('slug', $s)->when($ignoreId, fn ($q) => $q->where('id', '<>', $ignoreId))->exists();
        $tries = [$base];
        if ($citySlug !== '' && !Str::contains($base, $citySlug)) $tries[] = $base . '-' . $citySlug;
        foreach ($tries as $s) if (!$taken($s)) return $s;
        $stem = end($tries);
        for ($n = 2; ; $n++) if (!$taken("$stem-$n")) return "$stem-$n";
    }

    /**
     * The readable part of a campus slug. A campus name that does not say whose campus it is ("Hyderabad Campus", "Main
     * Campus") gets the institute's short name in front (tiss-hyderabad-campus), since /campus-detail/{slug} has no other
     * context; a name that is only the short name ("PW") becomes the full institute name.
     */
    public static function slugBase(string $name, ?string $orgName = null, ?string $orgShort = null): string
    {
        $base = Str::slug(Str::limit(trim($name), 90, ''));
        $short = Str::slug((string) $orgShort);
        $full = Str::slug((string) $orgName);
        if ($full === '' && $short === '') return $base ?: 'campus';
        if ($base === '' || $base === $short) return $full ?: $short;
        $generic = ['main', 'campus', 'campuses', 'branch', 'centre', 'center', 'head', 'office', 'ho', 'city', 'the', 'and', 'of', 'new', 'old',
            'north', 'south', 'east', 'west', 'university', 'college', 'school', 'institute', 'academy', 'public', 'international', 'deemed', 'be', 'to'];
        $words = fn (string $s) => array_values(array_filter(explode('-', $s), fn ($w) => strlen($w) > 1 && !in_array($w, $generic, true)));
        $own = $words($base);
        $orgWords = array_merge($words($full), $words($short), [str_replace('-', '', $short)]);
        if ($own && array_intersect($own, $orgWords)) return $base;
        return Str::slug(($short !== '' ? $short : $full) . '-' . $base);
    }

    protected static function boot()
    {
        parent::boot();
        static::creating(function ($model) {
            if (empty($model->id)) {
                $model->id = (string) Str::uuid();
            }
            if (empty($model->slug)) {
                $org = $model->organisation_id ? \Illuminate\Support\Facades\DB::table('organisations')->where('id', $model->organisation_id)->first(['name', 'short_name']) : null;
                $model->slug = self::uniqueSlug((string) $model->campus_name, $model->city, null, $org->name ?? null, $org->short_name ?? null);
            }
        });

        static::saving(function ($campus) {
            // Basic verification logic if needed
        });

        static::deleting(function ($campus) {
            if ($campus->isForceDeleting()) {
                $campus->departments()->withTrashed()->get()->each(function ($department) {
                    $department->forceDelete();
                });
            } else {
                $campus->departments()->get()->each(function ($department) {
                    $department->delete();
                });
            }
            $campus->organisationCourses()->delete();

            if (\Illuminate\Support\Facades\Schema::hasTable('organisation_school_courses')) {
                \Illuminate\Support\Facades\DB::table('organisation_school_courses')
                    ->where('campus_id', $campus->id)
                    ->delete();
            }

            if (method_exists($campus, 'documents')) {
                $campus->documents->each(function ($doc) {
                    if ($doc->file_path && file_exists(public_path($doc->file_path))) {
                        @unlink(public_path($doc->file_path));
                    }
                });
                $campus->documents()->delete();
            }
        });
    }

    public function documents()
    {
        return $this->hasMany(CampusDocument::class)->orderBy('sort_order', 'asc');
    }

    public function scopeOrdered($query)
    {
        return $query->orderBy('sort_order', 'asc')->orderBy('campus_name', 'asc');
    }

    public function departments()
    {
        return $this->hasMany(Department::class)->orderBy('sort_order', 'asc')->orderBy('department_name', 'asc');
    }

    public function organisation()
    {
        return $this->belongsTo(Organisation::class);
    }

    public function courses()
    {
        return $this->hasMany(OrganisationCourse::class)->orderBy('sort_order', 'asc');
    }

    public function organisationCourses()
    {
        return $this->hasMany(OrganisationCourse::class)->orderBy('sort_order', 'asc');
    }

    public function facultyMappings()
    {
        return $this->hasMany(FacultyDepartmentMapping::class, 'campus_id');
    }

    public function faculties()
    {
        return $this->belongsToMany(FacultyProfile::class, 'faculty_department_mapping', 'campus_id', 'faculty_id')
                    ->withPivot('designation_id', 'department_id', 'is_primary_department', 'status');
    }
}

