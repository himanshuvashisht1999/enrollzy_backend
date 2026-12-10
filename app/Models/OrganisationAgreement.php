<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/**
 * 4 Dec 2026 (owner): an MOU / agreement with a university or institution, for official use only.
 * The signed file is on the private disk ('local' = storage/app/.private/agreements/{organisation}/...), opened only through
 * OrganisationAgreementController::file after the "organisation-agreements-browse" permission check.
 */
class OrganisationAgreement extends Model
{
    use SoftDeletes;

    public const TYPES = [
        'mou' => 'MOU', 'agreement' => 'Agreement', 'addendum' => 'Addendum', 'renewal' => 'Renewal',
        'loi' => 'Letter of intent', 'nda' => 'NDA', 'other' => 'Other',
    ];

    public const STATUSES = [
        'draft' => 'Draft', 'sent' => 'Sent for signature', 'active' => 'Active', 'expired' => 'Expired', 'terminated' => 'Terminated',
    ];

    protected $fillable = [
        'organisation_id', 'agreement_type', 'title', 'reference_no', 'status', 'signed_on', 'valid_from', 'valid_until',
        'auto_renew', 'notice_days', 'partner_signatory', 'our_signatory', 'commercial_terms', 'notes',
        'file_path', 'file_name', 'file_mime', 'file_size', 'created_by', 'updated_by',
    ];

    protected $casts = [
        'signed_on' => 'date', 'valid_from' => 'date', 'valid_until' => 'date', 'auto_renew' => 'boolean',
    ];

    public function organisation()
    {
        return $this->belongsTo(Organisation::class);
    }

    public function creator()
    {
        return $this->belongsTo(Admin::class, 'created_by');
    }

    public function typeLabel(): string
    {
        return self::TYPES[$this->agreement_type] ?? ucfirst((string) $this->agreement_type);
    }

    /** The status to show: an active agreement past its end date (and not renewing itself) shows as expired. */
    public function shownStatus(): string
    {
        if ($this->status === 'active' && $this->valid_until && $this->valid_until->isPast() && !$this->valid_until->isToday() && !$this->auto_renew) return 'expired';
        return $this->status;
    }

    /** Days until the end date (negative = ended), or null without an end date. */
    public function daysLeft(): ?int
    {
        return $this->valid_until ? (int) now()->startOfDay()->diffInDays($this->valid_until->copy()->startOfDay(), false) : null;
    }

    public function sizeLabel(): string
    {
        $b = (int) $this->file_size;
        return $b >= 1048576 ? number_format($b / 1048576, 1) . ' MB' : max(1, (int) round($b / 1024)) . ' KB';
    }
}
