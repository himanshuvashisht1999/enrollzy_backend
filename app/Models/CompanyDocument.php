<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * 6 Dec 2026 (owner): a company document or a meeting record (board meeting, AGM / EGM) in CRM > Company Documents.
 * Its files are CompanyDocumentFile rows on the private disk, opened only through CompanyDocumentController::file.
 */
class CompanyDocument extends Model
{
    use SoftDeletes;

    public const MEETING_TYPES = [
        'board' => 'Board meeting', 'agm' => 'Annual general meeting (AGM)', 'egm' => 'Extraordinary general meeting (EGM)',
        'committee' => 'Committee meeting', 'partners' => 'Founders / partners meeting', 'other' => 'Other meeting',
    ];

    protected $fillable = [
        'category_id', 'title', 'doc_date', 'reference_no', 'issued_by', 'valid_until', 'remind_days', 'tags', 'notes',
        'meeting_type', 'meeting_no', 'meeting_venue', 'attendees', 'agenda', 'decisions', 'created_by', 'updated_by',
    ];

    protected $casts = ['doc_date' => 'date', 'valid_until' => 'date'];

    public function category()
    {
        return $this->belongsTo(CompanyDocumentCategory::class, 'category_id');
    }

    public function files()
    {
        return $this->hasMany(CompanyDocumentFile::class, 'document_id')->orderBy('id');
    }

    public function creator()
    {
        return $this->belongsTo(Admin::class, 'created_by');
    }

    public function isMeeting(): bool
    {
        return (bool) ($this->category->is_meeting ?? false) || $this->meeting_type;
    }

    /** Days until the renewal / expiry date (negative = expired), or null without one. */
    public function daysLeft(): ?int
    {
        return $this->valid_until ? (int) now()->startOfDay()->diffInDays($this->valid_until->copy()->startOfDay(), false) : null;
    }

    /** "2026-27" for a date (Indian financial year, April to March). */
    public static function financialYear(?\Carbon\CarbonInterface $d): ?string
    {
        if (!$d) return null;
        $start = $d->month >= 4 ? $d->year : $d->year - 1;
        return $start . '-' . substr((string) ($start + 1), -2);
    }
}
