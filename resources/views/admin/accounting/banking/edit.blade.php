@extends('admin.layouts.master')

@section('title', 'Edit Bank Account')

@section('content')
{{-- 24 Nov 2026 (Phase 3): bank details can be corrected; balances only change through entries --}}
<div class="container-fluid px-4 py-3">
    <div class="mb-4">
        <a href="{{ route('admin.accounting.banking.show', $bankAccount->id) }}" class="btn btn-outline-secondary btn-sm mb-2">
            <i class="fas fa-arrow-left me-1"></i> Back to Account
        </a>
        <h3 class="fw-bold mb-1">Edit {{ $bankAccount->account_name }}</h3>
        <p class="text-muted small mb-0">Details only. The balance changes only through receipts, payments, transfers and journals.</p>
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
            <form action="{{ route('admin.accounting.banking.update', $bankAccount->id) }}" method="POST">
                @csrf
                @method('PUT')
                <div class="row g-3">
                    <div class="col-md-6">
                        <label class="form-label fw-bold">Account Display Name <span class="text-danger">*</span></label>
                        <input type="text" name="account_name" class="form-control" value="{{ old('account_name', $bankAccount->account_name) }}" required maxlength="255">
                    </div>
                    <div class="col-md-6">
                        <label class="form-label fw-bold">Bank Name / Institution <span class="text-danger">*</span></label>
                        <input type="text" name="bank_name" class="form-control" value="{{ old('bank_name', $bankAccount->bank_name) }}" required maxlength="255">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Account Number / Identifier <span class="text-danger">*</span></label>
                        <input type="text" name="account_number_masked" class="form-control font-monospace" value="{{ old('account_number_masked', $bankAccount->account_number_masked) }}" required maxlength="100">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-bold">IFSC Code</label>
                        <input type="text" name="ifsc" class="form-control font-monospace text-uppercase" value="{{ old('ifsc', $bankAccount->ifsc) }}" maxlength="50">
                    </div>
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Branch Name</label>
                        <input type="text" name="branch" class="form-control" value="{{ old('branch', $bankAccount->branch) }}" maxlength="255">
                    </div>
                    <div class="col-md-6">
                        <div class="form-check form-switch mt-2">
                            <input class="form-check-input" type="checkbox" name="is_active" value="1" id="is_active" {{ old('is_active', $bankAccount->is_active) ? 'checked' : '' }}>
                            <label class="form-check-label fw-bold" for="is_active">Active (can be used for receipts and payments)</label>
                        </div>
                    </div>
                    <div class="col-md-6 text-md-end">
                        <span class="text-muted">Ledger:</span>
                        <strong>{{ optional($bankAccount->ledgerAccount)->account_code }} {{ optional($bankAccount->ledgerAccount)->name }}</strong>
                        <span class="text-muted ms-3">Balance:</span>
                        <strong>₹{{ number_format((float) $bankAccount->current_balance, 2) }}</strong>
                    </div>
                </div>

                <div class="d-flex justify-content-end gap-3 mt-4">
                    <a href="{{ route('admin.accounting.banking.show', $bankAccount->id) }}" class="btn btn-secondary">Cancel</a>
                    <button type="submit" class="btn btn-primary"><i class="fas fa-save me-1"></i> Save Changes</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection
