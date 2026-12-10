<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 30 Nov 2026: "Send details" - a student's personal details page (enrollzy.com/d/{code}), sent by SMS from the caller's phone. */
class LeadShare extends Model
{
    protected $fillable = ['code', 'customer_id', 'admin_id', 'items', 'note', 'first_name', 'sender_name', 'call_request_id',
        'opened_count', 'first_opened_at', 'last_opened_at', 'expires_at'];

    protected $casts = ['items' => 'array', 'first_opened_at' => 'datetime', 'last_opened_at' => 'datetime', 'expires_at' => 'datetime'];

    public function events()
    {
        return $this->hasMany(LeadShareEvent::class, 'share_id');
    }

    public function staff()
    {
        return $this->belongsTo(Admin::class, 'admin_id');
    }

    public function request()
    {
        return $this->belongsTo(CallRequest::class, 'call_request_id');
    }

    public function url(): string
    {
        return rtrim((string) config('cns.frontend_url'), '/') . '/d/' . $this->code;
    }

    /** sent / waiting / not sent, from the phone's SMS job */
    public function smsState(): string
    {
        $s = $this->request->status ?? null;
        return match ($s) { 'done' => 'sent', 'pending', 'picked' => 'sending', 'refused', 'expired' => 'failed', default => 'link' };
    }
}
