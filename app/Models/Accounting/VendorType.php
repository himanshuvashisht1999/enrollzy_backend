<?php

namespace App\Models\Accounting;

use Illuminate\Database\Eloquent\Model;

/** 29 Nov 2026: Vendor Types master (CRM > Accounting > Vendor Types), picked on each vendor (parties.vendor_type_id). */
class VendorType extends Model
{
    protected $table = 'vendor_types';

    protected $fillable = ['name', 'description', 'status', 'sort_order'];

    protected $casts = ['status' => 'boolean', 'sort_order' => 'integer'];

    public function vendors()
    {
        return $this->hasMany(Party::class, 'vendor_type_id');
    }

    /** active types for the vendor form / filter, in the order set on the master */
    public static function options()
    {
        return static::where('status', true)->orderBy('sort_order')->orderBy('name')->get(['id', 'name']);
    }
}
