<?php

namespace App\Http\Controllers\Admin\Accounting;

use App\Http\Controllers\Controller;
use App\Models\Accounting\VendorType;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

/**
 * 29 Nov 2026: Vendor Types master (CRM > Accounting > Vendor Types): the list a vendor's type is picked from.
 * Access: same permissions as Parties (AccountingAccess maps vendor_types to parties-*).
 */
class VendorTypeController extends Controller
{
    public function index(Request $request)
    {
        $types = VendorType::withCount('vendors')->orderBy('sort_order')->orderBy('name')->get();
        $editing = $request->filled('edit') ? $types->firstWhere('id', (int) $request->input('edit')) : null;

        return view('admin.accounting.vendor_types.index', compact('types', 'editing'));
    }

    public function store(Request $request)
    {
        VendorType::create($this->validated($request));

        return redirect()->route('admin.accounting.vendor_types.index')->with('success', 'Vendor type added.');
    }

    public function edit(VendorType $vendorType)
    {
        return redirect()->route('admin.accounting.vendor_types.index', ['edit' => $vendorType->id]);
    }

    public function update(Request $request, VendorType $vendorType)
    {
        $vendorType->update($this->validated($request, $vendorType->id));

        return redirect()->route('admin.accounting.vendor_types.index')->with('success', "{$vendorType->name} saved.");
    }

    public function destroy(VendorType $vendorType)
    {
        // a type that vendors use can only be switched off, so those vendors keep their type
        $used = $vendorType->vendors()->withTrashed()->count();
        if ($used) {
            return back()->with('error', "{$vendorType->name} is used by {$used} " . ($used === 1 ? 'vendor' : 'vendors') . '. Switch it off instead of deleting it.');
        }
        $vendorType->delete();

        return redirect()->route('admin.accounting.vendor_types.index')->with('success', "{$vendorType->name} deleted.");
    }

    private function validated(Request $request, ?int $ignoreId = null): array
    {
        $data = $request->validate([
            'name' => ['required', 'string', 'max:100', Rule::unique('vendor_types', 'name')->ignore($ignoreId)],
            'description' => 'nullable|string|max:255',
            'sort_order' => 'nullable|integer|min:0|max:9999',
        ], ['name.unique' => 'This vendor type already exists.']);
        $data['name'] = trim($data['name']);
        $data['sort_order'] = (int) ($data['sort_order'] ?? 0);
        $data['status'] = $request->boolean('status');

        return $data;
    }
}
