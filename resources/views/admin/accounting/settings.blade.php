@extends('admin.layouts.master')

@section('title', 'Accounting Settings')

@section('content')
{{-- 24 Nov 2026 (Phase 3): company GST state (CGST+SGST vs IGST) and period lock. Admins only. --}}
<div class="container-fluid px-4 py-3">
    <div class="mb-4">
        <a href="{{ route('admin.accounting.dashboard') }}" class="btn btn-outline-secondary btn-sm mb-2">
            <i class="fas fa-arrow-left me-1"></i> Back to Accounting
        </a>
        <h3 class="fw-bold mb-1">Accounting Settings</h3>
        <p class="text-muted small mb-0">Only admins can change these.</p>
    </div>

    @if(session('success'))
        <div class="alert alert-success"><i class="fas fa-check-circle me-1"></i> {{ session('success') }}</div>
    @endif
    @if(session('error'))
        <div class="alert alert-danger"><i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}</div>
    @endif
    @if($errors->any())
        <div class="alert alert-danger">
            <ul class="mb-0">@foreach($errors->all() as $error)<li>{{ $error }}</li>@endforeach</ul>
        </div>
    @endif

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body p-4">
            <form action="{{ route('admin.accounting.settings.update') }}" method="POST">
                @csrf
                <div class="row g-4">
                    <div class="col-md-6">
                        <label class="form-label fw-bold">Company GST state <span class="text-danger">*</span></label>
                        <select name="company_state_code" class="form-select" required>
                            @foreach($states as $code => $name)
                                <option value="{{ $code }}" {{ old('company_state_code', $stateCode) === $code ? 'selected' : '' }}>{{ $code }} - {{ $name }}</option>
                            @endforeach
                        </select>
                        <small class="text-muted d-block mt-1">
                            Same state as the customer / supplier: CGST + SGST. Another state: IGST.
                            @if(!$stateSaved && $stateCode) Currently taken from the company GSTIN in Settings ({{ $stateCode }}). @endif
                        </small>
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-bold">Books locked up to</label>
                        <input type="date" name="lock_date" class="form-control" value="{{ old('lock_date', $lockDate) }}" max="{{ now()->toDateString() }}">
                        <small class="text-muted d-block mt-1">
                            No new entry, payment, cancellation or approval can be dated on or before this date (for example after a month or year is closed and filed). Leave empty for no lock.
                        </small>
                    </div>
                </div>

                {{-- 28 Nov 2026 (Phase 4): books start date + links from other CRM modules --}}
                <hr class="my-4">
                <h5 class="fw-bold mb-1">Books start date and links from other modules</h5>
                <p class="text-muted small">Switch a module on and its records are posted to the books automatically (checked every few minutes when Accounting pages open, or with "Sync now"). A changed record is reversed and posted again; a cancelled or deleted one is reversed. Records dated before the start date are left out: enter what was owed / held on that day in <a href="{{ route('admin.accounting.opening_balances.index') }}">Opening Balances</a>. Switching a module off later leaves its entries as they are.</p>
                <div class="row g-4">
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Books start date</label>
                        <input type="date" name="books_start_date" class="form-control" value="{{ old('books_start_date', $booksStart) }}">
                        <small class="text-muted">Usually 1 April of the year you start keeping books here.</small>
                    </div>
                </div>

                <div class="row g-4 mt-1">
                    <div class="col-lg-4">
                        <div class="border rounded-3 p-3 h-100">
                            <div class="form-check form-switch mb-2">
                                <input type="hidden" name="links[enabled_billing]" value="0">
                                <input class="form-check-input" type="checkbox" role="switch" id="lkBilling" name="links[enabled_billing]" value="1" {{ old('links.enabled_billing', $links['enabled_billing'] ?? false) ? 'checked' : '' }}>
                                <label class="form-check-label fw-bold" for="lkBilling">{{ $modules['billing'] }}</label>
                            </div>
                            <p class="small text-muted">Invoices: customer owes us, income, output GST. Payments: money into the bank (a "TDS" payment goes to TDS Receivable).</p>
                            <label class="form-label small fw-bold">Payments go into</label>
                            <select name="links[billing_bank_id]" class="form-select form-select-sm mb-2">
                                <option value="">Select bank</option>
                                @foreach($banks as $b)<option value="{{ $b->id }}" {{ (string) old('links.billing_bank_id', $links['billing_bank_id'] ?? '') === (string) $b->id ? 'selected' : '' }}>{{ $b->account_name }}</option>@endforeach
                            </select>
                            <label class="form-label small fw-bold">Cash payments go into (optional)</label>
                            <select name="links[billing_cash_bank_id]" class="form-select form-select-sm mb-2">
                                <option value="">Same as above</option>
                                @foreach($banks as $b)<option value="{{ $b->id }}" {{ (string) old('links.billing_cash_bank_id', $links['billing_cash_bank_id'] ?? '') === (string) $b->id ? 'selected' : '' }}>{{ $b->account_name }}</option>@endforeach
                            </select>
                            <label class="form-label small fw-bold">Income account (default)</label>
                            <select name="links[billing_revenue_account_id]" class="form-select form-select-sm mb-2">
                                <option value="">Select</option>
                                @foreach($incomeAccounts as $a)<option value="{{ $a->id }}" {{ (string) old('links.billing_revenue_account_id', $links['billing_revenue_account_id'] ?? '') === (string) $a->id ? 'selected' : '' }}>{{ $a->account_code }} {{ $a->name }}</option>@endforeach
                            </select>
                            @if($services->count())
                                <label class="form-label small fw-bold">Income account per Billing service</label>
                                @foreach($services as $sv)
                                    <div class="input-group input-group-sm mb-1">
                                        <span class="input-group-text text-truncate" style="max-width:45%">{{ $sv->name }}</span>
                                        <select name="links[billing_service_accounts][{{ $sv->id }}]" class="form-select form-select-sm">
                                            <option value="">Default</option>
                                            @foreach($incomeAccounts as $a)<option value="{{ $a->id }}" {{ (string) old('links.billing_service_accounts.' . $sv->id, $links['billing_service_accounts'][$sv->id] ?? '') === (string) $a->id ? 'selected' : '' }}>{{ $a->account_code }} {{ $a->name }}</option>@endforeach
                                        </select>
                                    </div>
                                @endforeach
                            @endif
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="border rounded-3 p-3 h-100">
                            <div class="form-check form-switch mb-2">
                                <input type="hidden" name="links[enabled_payroll]" value="0">
                                <input class="form-check-input" type="checkbox" role="switch" id="lkPayroll" name="links[enabled_payroll]" value="1" {{ old('links.enabled_payroll', $links['enabled_payroll'] ?? false) ? 'checked' : '' }}>
                                <label class="form-check-label fw-bold" for="lkPayroll">{{ $modules['payroll'] }}</label>
                            </div>
                            <p class="small text-muted">Each salary paid in HR &gt; Payroll: Staff Salaries expense, paid from the bank below (bank charges too). Director salary for founders goes through Founder Payouts instead.</p>
                            <label class="form-label small fw-bold">Salaries are paid from</label>
                            <select name="links[payroll_bank_id]" class="form-select form-select-sm mb-2">
                                <option value="">Select bank</option>
                                @foreach($banks as $b)<option value="{{ $b->id }}" {{ (string) old('links.payroll_bank_id', $links['payroll_bank_id'] ?? '') === (string) $b->id ? 'selected' : '' }}>{{ $b->account_name }}</option>@endforeach
                            </select>
                        </div>
                    </div>
                    <div class="col-lg-4">
                        <div class="border rounded-3 p-3 h-100">
                            <div class="form-check form-switch mb-2">
                                <input type="hidden" name="links[enabled_experts]" value="0">
                                <input class="form-check-input" type="checkbox" role="switch" id="lkExperts" name="links[enabled_experts]" value="1" {{ old('links.enabled_experts', $links['enabled_experts'] ?? false) ? 'checked' : '' }}>
                                <label class="form-check-label fw-bold" for="lkExperts">{{ $modules['experts'] }}</label>
                            </div>
                            <p class="small text-muted">Paid sessions: money in, the expert's share kept as "Expert Fees Payable", our share as Advisory &amp; Consultation income. Paid expert payouts clear the expert's share.</p>
                            <label class="form-label small fw-bold">Session money comes into / payouts go from</label>
                            <select name="links[experts_bank_id]" class="form-select form-select-sm mb-2">
                                <option value="">Select bank</option>
                                @foreach($banks as $b)<option value="{{ $b->id }}" {{ (string) old('links.experts_bank_id', $links['experts_bank_id'] ?? '') === (string) $b->id ? 'selected' : '' }}>{{ $b->account_name }}</option>@endforeach
                            </select>
                        </div>
                    </div>
                </div>
                <div class="d-flex justify-content-end gap-3 mt-4">
                    <a href="{{ route('admin.accounting.dashboard') }}" class="btn btn-secondary">Cancel</a>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-save me-1"></i> Save Settings</button>
                </div>
            </form>
        </div>
    </div>
    {{-- 28 Nov 2026 (Phase 4) --}}
    <div class="card border-0 shadow-sm rounded-3 mt-4">
        <div class="card-body p-4">
            <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
                <h6 class="fw-bold mb-0">Links: last check</h6>
                <form method="POST" action="{{ route('admin.accounting.links.sync') }}">@csrf<button class="btn btn-outline-primary btn-sm"><i class="fas fa-sync me-1"></i> Sync now</button></form>
            </div>
            @if($lastRun)
                <p class="small mb-2">{{ \Carbon\Carbon::parse($lastRun['at'])->format('d M Y, h:i A') }}: {{ $lastRun['posted'] }} posted, {{ $lastRun['reversed'] }} reversed, {{ $lastRun['problem_count'] ?? count($lastRun['problems']) }} need attention.</p>
                @if(!empty($lastRun['problems']))
                    <ul class="small text-danger mb-0">
                        @foreach($lastRun['problems'] as $p)<li><strong>{{ $p['label'] }}</strong>: {{ $p['message'] }}</li>@endforeach
                    </ul>
                @endif
            @else
                <p class="small text-muted mb-0">Not run yet. Switch a module on, save, then press Sync now.</p>
            @endif
        </div>
    </div>
</div>
@endsection
