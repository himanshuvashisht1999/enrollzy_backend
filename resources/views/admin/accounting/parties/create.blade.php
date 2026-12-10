@extends('admin.layouts.master')

@section('title', 'Add New Party')

@section('content')
<div class="container-fluid px-4 py-3">
    <div class="mb-4">
        @php $toVendors = old('return', request('return')) === 'vendors'; @endphp
        <a href="{{ $toVendors ? route('admin.accounting.parties.index', ['type' => 'vendor']) : route('admin.accounting.parties.index') }}" class="btn btn-outline-secondary btn-sm mb-2">
            <i class="fas fa-arrow-left me-1"></i> {{ $toVendors ? 'Back to Vendors' : 'Back to Parties' }}
        </a>
        <h3 class="fw-bold mb-1">{{ $toVendors ? 'Add Vendor' : 'Add New Entity / Party' }}</h3>
        <p class="text-muted small mb-0">Create a customer, vendor, founder, or investor profile with statutory details.</p>
    </div>

    @if($errors->any())
        <div class="alert alert-danger">
            <ul class="mb-0">
                @foreach($errors->all() as $error)
                    <li>{{ $error }}</li>
                @endforeach
            </ul>
        </div>
    @endif

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body p-4">
            <form action="{{ route('admin.accounting.parties.store') }}" method="POST">
                @csrf
                {{-- 29 Nov 2026: opened from the bill / expense form: go back there with this party picked --}}
                @if(in_array(old('return', request('return')), ['bill', 'expense', 'vendors'], true))<input type="hidden" name="return" value="{{ old('return', request('return')) }}">@endif
                @if($toVendors)
                    <div class="alert alert-info small py-2"><i class="fas fa-info-circle me-1"></i>
                        Add only suppliers we pay (agencies, contractors, software, freelancers). Universities, colleges, schools and other institutes are already in the CRM (Organisations), and Billing → Invoices takes their details from there.
                    </div>
                @endif
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label fw-bold">Primary Display Name <span class="text-danger">*</span></label>
                        <input type="text" name="name" class="form-control" placeholder="{{ $toVendors ? 'e.g. AWS India / Print Hub Agency / Rahul Sharma (freelancer)' : 'e.g. Oxford University / AWS India / John Doe' }}" value="{{ old('name') }}" required>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">Legal Business Name (for Invoices)</label>
                        <input type="text" name="legal_name" class="form-control" placeholder="{{ $toVendors ? 'e.g. Amazon Web Services India Pvt Ltd' : 'e.g. Oxford International Education Ltd' }}" value="{{ old('legal_name') }}">
                    </div>

                    @if($toVendors)
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Party Type</label>
                        <input type="text" class="form-control bg-light" value="Vendor (supplier / contractor / agency)" readonly>
                        <input type="hidden" name="party_type" value="vendor">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Vendor Type</label>
                        <select name="vendor_type_id" class="form-select">
                            <option value="">— Not set —</option>
                            @foreach($vendorTypes as $vt)
                                <option value="{{ $vt->id }}" {{ (string) old('vendor_type_id', '') === (string) $vt->id ? 'selected' : '' }}>{{ $vt->name }}</option>
                            @endforeach
                            {{-- a type switched off on the master still shows on the vendor that has it --}}
                            @if(isset($party) && $party->vendorType && !$vendorTypes->contains('id', $party->vendor_type_id))
                                <option value="{{ $party->vendor_type_id }}" selected>{{ $party->vendorType->name }} (off)</option>
                            @endif
                        </select>
                        <div class="form-text small"><a href="{{ route('admin.accounting.vendor_types.index') }}" target="_blank">Manage vendor types</a></div>
                    </div>
                    @else
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Primary Party Type <span class="text-danger">*</span></label>
                        <select name="party_type" class="form-select" required>
                            <option value="customer" {{ old('party_type', request('type')) == 'customer' ? 'selected' : '' }}>Customer (University/Student)</option>
                            <option value="vendor" {{ old('party_type', request('type')) == 'vendor' ? 'selected' : '' }}>Vendor (Supplier/Contractor)</option>
                            <option value="founder" {{ old('party_type', request('type')) == 'founder' ? 'selected' : '' }}>Founder (shareholder)</option>
                            <option value="investor" {{ old('party_type', request('type')) == 'investor' ? 'selected' : '' }}>Investor (shareholder)</option>
                            <option value="employee" {{ old('party_type', request('type')) == 'employee' ? 'selected' : '' }}>Employee / director without shares</option>
                        </select>
                    </div>
                    @endif

                    <div class="col-md-4">
                        <label class="form-label fw-bold">Email Address</label>
                        <input type="email" name="email" class="form-control" placeholder="accounts@example.com" value="{{ old('email') }}">
                    </div>

                    <div class="col-md-4">
                        <label class="form-label fw-bold">Phone Number</label>
                        <input type="text" name="phone" class="form-control" placeholder="+91 98765 43210" value="{{ old('phone') }}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">GSTIN (15 Digits)</label>
                        <input type="text" name="gstin" class="form-control text-uppercase font-monospace" placeholder="07AAAAA0000A1Z5" value="{{ old('gstin') }}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">PAN Number (10 Digits)</label>
                        <input type="text" name="pan" class="form-control text-uppercase font-monospace" placeholder="AAAAA0000A" value="{{ old('pan') }}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">State / Province</label>
                        <input type="text" name="state" class="form-control" placeholder="e.g. Delhi, Maharashtra, Karnataka" value="{{ old('state') }}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">GST State Code</label>
                        <input type="text" name="state_code" class="form-control font-monospace" placeholder="e.g. 07 (Delhi), 27 (Maharashtra)" value="{{ old('state_code') }}">
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">Billing Address</label>
                        <textarea name="billing_address" class="form-control" rows="3" placeholder="Full postal billing address...">{{ old('billing_address') }}</textarea>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">Shipping / Operating Address</label>
                        <textarea name="shipping_address" class="form-control" rows="3" placeholder="Shipping or office branch address...">{{ old('shipping_address') }}</textarea>
                    </div>

                    <div class="col-md-6">
                        <label class="form-label fw-bold">Opening Balance (₹)</label>
                        <input type="number" step="0.01" name="opening_balance" class="form-control" value="{{ old('opening_balance', '0.00') }}">
                    </div>

                    @if($toVendors)
                    <input type="hidden" name="is_vendor" value="1">
                    @else
                    <div class="col-12 mt-3">
                        <label class="form-label fw-bold d-block">Applicable Multi-Roles</label>
                        <div class="d-flex gap-4">
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" name="is_customer" value="1" id="is_cust" {{ old('is_customer') ? 'checked' : '' }}>
                                <label class="form-check-label" for="is_cust">Is Customer</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" name="is_vendor" value="1" id="is_vend" {{ old('is_vendor') ? 'checked' : '' }}>
                                <label class="form-check-label" for="is_vend">Is Vendor</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" name="is_founder" value="1" id="is_fnd" {{ old('is_founder') ? 'checked' : '' }}>
                                <label class="form-check-label" for="is_fnd">Is Founder (shareholder)</label>
                            </div>
                            <div class="form-check">
                                <input class="form-check-input" type="checkbox" name="is_investor" value="1" id="is_inv" {{ old('is_investor') ? 'checked' : '' }}>
                                <label class="form-check-label" for="is_inv">Is Investor (shareholder)</label>
                            </div>
                        </div>
                    </div>
                    @endif
                </div>

                <div class="d-flex justify-content-end gap-2 mt-4">
                    <a href="{{ $toVendors ? route('admin.accounting.parties.index', ['type' => 'vendor']) : route('admin.accounting.parties.index') }}" class="btn btn-secondary">Cancel</a>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-save me-1"></i> {{ $toVendors ? 'Save Vendor' : 'Save Party' }}</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection
