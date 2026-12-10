{{-- 4 Dec 2026: MOU / agreement fields (add + edit). $agreement: the record or null. --}}
@php $a = $agreement ?? null; $v = fn ($k, $d = null) => old($k, $a ? ($a->$k instanceof \Carbon\Carbon ? $a->$k->format('Y-m-d') : $a->$k) : $d); @endphp
<div class="row g-3">
    <div class="col-md-3">
        <label class="form-label small fw-bold">Type <span class="text-danger">*</span></label>
        <select name="agreement_type" class="form-select" required>
            @foreach(\App\Models\OrganisationAgreement::TYPES as $k => $label)<option value="{{ $k }}" @selected($v('agreement_type', 'mou') === $k)>{{ $label }}</option>@endforeach
        </select>
    </div>
    <div class="col-md-6">
        <label class="form-label small fw-bold">Title <span class="text-danger">*</span></label>
        <input name="title" class="form-control" value="{{ $v('title') }}" required maxlength="255" placeholder="e.g. Online admissions partnership MOU 2026-27">
    </div>
    <div class="col-md-3">
        <label class="form-label small fw-bold">Reference no.</label>
        <input name="reference_no" class="form-control" value="{{ $v('reference_no') }}" maxlength="120" placeholder="Their / our reference">
    </div>
    <div class="col-md-3">
        <label class="form-label small fw-bold">Status <span class="text-danger">*</span></label>
        <select name="status" class="form-select" required>
            @foreach(\App\Models\OrganisationAgreement::STATUSES as $k => $label)<option value="{{ $k }}" @selected($v('status', 'active') === $k)>{{ $label }}</option>@endforeach
        </select>
    </div>
    <div class="col-md-3"><label class="form-label small fw-bold">Signed on</label><input type="date" name="signed_on" class="form-control" value="{{ $v('signed_on') }}"></div>
    <div class="col-md-3"><label class="form-label small fw-bold">Valid from</label><input type="date" name="valid_from" class="form-control" value="{{ $v('valid_from') }}"></div>
    <div class="col-md-3"><label class="form-label small fw-bold">Valid until</label><input type="date" name="valid_until" class="form-control" value="{{ $v('valid_until') }}"><div class="form-text">Leave empty if it has no end date.</div></div>
    <div class="col-md-3">
        <label class="form-label small fw-bold">Notice period (days)</label>
        <input type="number" min="0" max="3650" name="notice_days" class="form-control" value="{{ $v('notice_days') }}" placeholder="e.g. 30">
    </div>
    <div class="col-md-3 d-flex align-items-end">
        <div class="form-check mb-2">
            <input type="hidden" name="auto_renew" value="0">
            <input class="form-check-input" type="checkbox" name="auto_renew" value="1" id="ag_auto" @checked($v('auto_renew'))>
            <label class="form-check-label small" for="ag_auto">Renews automatically</label>
        </div>
    </div>
    <div class="col-md-3"><label class="form-label small fw-bold">Signed by (their side)</label><input name="partner_signatory" class="form-control" value="{{ $v('partner_signatory') }}" maxlength="190" placeholder="Name, designation"></div>
    <div class="col-md-3"><label class="form-label small fw-bold">Signed by (Enrollzy)</label><input name="our_signatory" class="form-control" value="{{ $v('our_signatory') }}" maxlength="190" placeholder="Name, designation"></div>
    <div class="col-md-6">
        <label class="form-label small fw-bold">Commercial terms</label>
        <textarea name="commercial_terms" class="form-control" rows="3" maxlength="5000" placeholder="Commission / fee share, payout cycle, targets, exclusivity ...">{{ $v('commercial_terms') }}</textarea>
    </div>
    <div class="col-md-6">
        <label class="form-label small fw-bold">Notes</label>
        <textarea name="notes" class="form-control" rows="3" maxlength="5000" placeholder="Anything else the team should know">{{ $v('notes') }}</textarea>
    </div>
    <div class="col-md-6">
        <label class="form-label small fw-bold">Signed file @if(!$a)<span class="text-danger">*</span>@endif</label>
        <input type="file" name="file" class="form-control" accept=".pdf,.doc,.docx,.jpg,.jpeg,.png" @if(!$a) required @endif>
        <div class="form-text">PDF, Word or a JPG / PNG scan, up to 20 MB. Kept in the CRM's private folder: it opens only for staff with permission.
            @if($a && $a->file_name)<br>Current file: <b>{{ $a->file_name }}</b> ({{ $a->sizeLabel() }}). Choose a new file only to replace it (the earlier file is kept).@endif</div>
    </div>
</div>
