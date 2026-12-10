<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** A verified owner's public reply to a review of their listing; shown on the website once approved (Claim your institution). */
class ListingReviewReply extends Model
{
    protected $guarded = ['id'];
    protected $casts = ['reviewed_at' => 'datetime'];

    public const STATUSES = ['pending' => 'Waiting', 'approved' => 'Live', 'rejected' => 'Rejected', 'withdrawn' => 'Withdrawn'];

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

    public function reviewer()
    {
        return $this->belongsTo(Admin::class, 'reviewed_by');
    }
}
