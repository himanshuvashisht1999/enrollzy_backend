<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** An owner's requested changes for an organisation or one campus (+ its programmes): see App\Support\Listings\Approvals. */
class ListingChangeRequest extends Model
{
    protected $guarded = ['id'];
    protected $casts = ['changes' => 'array', 'previous' => 'array', 'attachments' => 'array', 'applied' => 'array', 'reviewed_at' => 'datetime'];

    public const STATUSES = ['pending' => 'Waiting', 'approved' => 'Approved', 'partly' => 'Partly approved', 'rejected' => 'Rejected', 'withdrawn' => 'Withdrawn'];

    public function claim()
    {
        return $this->belongsTo(ListingClaim::class, 'claim_id');
    }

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
}
