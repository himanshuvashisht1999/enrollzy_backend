<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class FilteredPage extends Model
{
    use HasFactory;

    protected $fillable = [
        'title',
        'sub_title',
        'image',
        'slug',
        'category',
        'ownership_type',
        'school_type_id',
        'curriculum',
        'university_type',
        'degree',
        'stream_id',
        'state',
        'city',
        'coaching_category_id',
        'program_type_id',
        'course_id',
        // 26 Nov 2026: a ranking page (ranking_categories.id) and how many of the ranked institutions it shows (empty = all)
        'ranking_category_id',
        'ranking_limit',
    ];

    public function schoolType()
    {
        return $this->belongsTo(CampusTypeNew::class, 'school_type_id');
    }

    public function stream()
    {
        return $this->belongsTo(StreamOffered::class, 'stream_id');
    }

    public function course()
    {
        return $this->belongsTo(Course::class, 'course_id');
    }

    public function coachingCategory()
    {
        return $this->belongsTo(CoachingCategory::class, 'coaching_category_id');
    }

    public function programType()
    {
        return $this->belongsTo(ProgramType::class, 'program_type_id');
    }
}
