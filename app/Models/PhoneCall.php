<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 29 Nov 2026: one call reported by the Enrollzy Calling App (made from, or received on, the caller's own SIM). */
class PhoneCall extends Model
{
    protected $fillable = ['admin_id', 'device_id', 'customer_id', 'call_request_id', 'phone', 'direction', 'sim_slot',
        'sim_label', 'started_at', 'duration_sec', 'device_call_key', 'recording_path', 'recording_size'];

    protected $casts = ['started_at' => 'datetime'];

    public function staff()
    {
        return $this->belongsTo(Admin::class, 'admin_id');
    }

    public function customer()
    {
        return $this->belongsTo(Customer::class, 'customer_id');
    }

    public function device()
    {
        return $this->belongsTo(CallingDevice::class, 'device_id');
    }

    /** 98XXXXX210 style, for lists shown to callers when numbers are hidden */
    public function maskedPhone(): string
    {
        $p = (string) $this->phone;
        return strlen($p) >= 6 ? substr($p, 0, 2) . str_repeat('X', strlen($p) - 5) . substr($p, -3) : $p;
    }

    public function durationLabel(): string
    {
        $s = (int) $this->duration_sec;
        return $s >= 60 ? intdiv($s, 60) . 'm ' . ($s % 60) . 's' : $s . 's';
    }
}
