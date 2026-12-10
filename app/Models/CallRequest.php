<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

/** 29 Nov 2026: a "Ring on my phone" click in the CRM; the Calling App picks it up and dials from the phone's SIM. */
class CallRequest extends Model
{
    protected $fillable = ['admin_id', 'customer_id', 'device_id', 'kind', 'payload', 'status', 'note', 'picked_at'];

    protected $casts = ['picked_at' => 'datetime'];
}
