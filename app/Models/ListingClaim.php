<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A claim of an organisation (campus_id NULL) or one campus by a website account: see App\Support\Listings\Approvals. */
class ListingClaim extends Model
{
    protected $guarded = ['id'];
    protected $casts = ['email_verified_at' => 'datetime', 'reviewed_at' => 'datetime', 'domain_match' => 'boolean', 'leads_access' => 'boolean'];

    public const STATUSES = ['pending' => 'Waiting', 'approved' => 'Approved', 'rejected' => 'Rejected', 'revoked' => 'Access removed', 'withdrawn' => 'Withdrawn'];

    public function organisation()
    {
        return $this->belongsTo(Organisation::class);
    }

    public function campus()
    {
        return $this->belongsTo(Campus::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function reviewer()
    {
        return $this->belongsTo(Admin::class, 'reviewed_by');
    }

    public function changeRequests()
    {
        return $this->hasMany(ListingChangeRequest::class, 'claim_id');
    }

    /** "Chandigarh University" or "Chandigarh University, Mohali campus" */
    public function label(): string
    {
        $o = trim((string) $this->organisation?->name);
        if (!$this->campus_id) return $o;
        $c = trim((string) ($this->campus?->campus_name ?: $this->campus?->city));
        return $o . ($c ? ', ' . $c : ', campus');
    }
}
