<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 29 Nov 2026: a staff member's phone paired with the Enrollzy Calling App (token kept as a SHA-256 hash only). */
class CallingDevice extends Model
{
    protected $fillable = ['admin_id', 'name', 'token_hash', 'sims', 'app_version', 'last_seen_at', 'revoked_at'];

    protected $hidden = ['token_hash'];

    protected $casts = ['sims' => 'array', 'last_seen_at' => 'datetime', 'revoked_at' => 'datetime'];

    public function staff()
    {
        return $this->belongsTo(Admin::class, 'admin_id');
    }

    public function isOnline(): bool
    {
        return !$this->revoked_at && $this->last_seen_at && $this->last_seen_at->gt(now()->subSeconds(45));
    }
}
