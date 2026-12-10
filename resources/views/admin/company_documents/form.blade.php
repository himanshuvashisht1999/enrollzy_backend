@extends('admin.layouts.master')

@section('title', $doc->exists ? 'Edit: ' . $doc->title : 'Add company document')

@include('admin.company_documents._style')

@section('content')
<div class="container-fluid">
    @php
        $isMeeting = (bool) (optional($categories->firstWhere('id', (int) old('category_id', $doc->category_id)))->is_meeting) || old('meeting_type', $doc->meeting_type);
        $d = fn ($k) => old($k, $doc->{$k} instanceof \Carbon\CarbonInterface ? $doc->{$k}->format('Y-m-d') : $doc->{$k});
    @endphp
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3 cd-head">
        <h4 class="mb-0 fw-bold">{{ $doc->exists ? 'Edit document' : 'Add company document' }} <span class="cd-official ms-2">Official use only</span></h4>
        <a href="{{ $doc->exists ? route('admin.company-documents.show', $doc->id) : route('admin.company-documents.index', array_filter(['category' => $doc->category_id])) }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-arrow-left me-1"></i> Back</a>
    </div>
    @if ($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    <form method="POST" action="{{ $doc->exists ? route('admin.company-documents.update', $doc->id) : route('admin.company-documents.store') }}" enctype="multipart/form-data" id="cd-form">
        @csrf
        @if($doc->exists) @method('PUT') @endif
        <div class="row g-3">
            <div class="col-lg-7">
                <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
                    <div class="row g-2">
                        <div class="col-md-6"><label class="form-label small fw-bold">Folder</label>
                            <select name="category_id" id="cd-cat" class="form-select" required>
                                <option value="">Choose a folder</option>
                                @foreach($categories as $c)<option value="{{ $c->id }}" data-meeting="{{ $c->is_meeting ? 1 : 0 }}" data-slug="{{ $c->slug }}" title="{{ $c->hint }}" @selected((int) old('category_id', $doc->category_id) === $c->id)>{{ $c->name }}</option>@endforeach
                            </select>
                            <div class="form-text" id="cd-hint"></div></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Date of the document / meeting</label>
                            <input type="date" name="doc_date" class="form-control" value="{{ $d('doc_date') }}"></div>
                        <div class="col-12"><label class="form-label small fw-bold">Title</label>
                            <input name="title" class="form-control" value="{{ $d('title') }}" maxlength="255" required placeholder="e.g. Certificate of incorporation · GST registration certificate · Board meeting: appointment of first auditor"></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Reference / number</label>
                            <input name="reference_no" class="form-control" value="{{ $d('reference_no') }}" maxlength="120" placeholder="CIN, GSTIN, SRN, ARN, policy no. ..."></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Issued by / other party</label>
                            <input name="issued_by" class="form-control" value="{{ $d('issued_by') }}" maxlength="190" placeholder="MCA, GST department, bank, landlord ..."></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Valid until / renewal date (if any)</label>
                            <input type="date" name="valid_until" class="form-control" value="{{ $d('valid_until') }}"></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Show "renewal due" this many days before</label>
                            <input type="number" name="remind_days" class="form-control" value="{{ $d('remind_days') ?? 30 }}" min="0" max="3650"></div>
                        <div class="col-12"><label class="form-label small fw-bold">Tags (optional)</label>
                            <input name="tags" class="form-control" value="{{ $d('tags') }}" maxlength="255" placeholder="e.g. auditor, loan, director, FY 2026-27"></div>
                        <div class="col-12"><label class="form-label small fw-bold">Notes</label>
                            <textarea name="notes" class="form-control" rows="3" maxlength="10000">{{ $d('notes') }}</textarea></div>
                    </div>
                </div></div>
            </div>
            <div class="col-lg-5">
                <div class="card border-0 shadow-sm rounded-4 mb-3" id="cd-meeting" style="{{ $isMeeting ? '' : 'display:none' }}"><div class="card-body">
                    <h6 class="fw-bold mb-2"><i class="fas fa-users text-primary me-1"></i> Meeting details</h6>
                    <div class="row g-2">
                        <div class="col-md-6"><label class="form-label small fw-bold">Type of meeting</label>
                            <select name="meeting_type" id="cd-mtype" class="form-select form-select-sm">
                                <option value="">—</option>
                                @foreach(\App\Models\CompanyDocument::MEETING_TYPES as $k => $label)<option value="{{ $k }}" @selected($d('meeting_type') === $k)>{{ $label }}</option>@endforeach
                            </select></div>
                        <div class="col-md-6"><label class="form-label small fw-bold">Meeting number</label>
                            <input name="meeting_no" id="cd-mno" class="form-control form-control-sm" value="{{ $d('meeting_no') }}" maxlength="60" placeholder="BM 1/2026-27"></div>
                        <div class="col-12"><label class="form-label small fw-bold">Place (or "video call")</label>
                            <input name="meeting_venue" class="form-control form-control-sm" value="{{ $d('meeting_venue') }}" maxlength="190"></div>
                        <div class="col-12"><label class="form-label small fw-bold">Present</label>
                            <textarea name="attendees" class="form-control form-control-sm" rows="2" maxlength="5000" placeholder="Directors and others present, one per line">{{ $d('attendees') }}</textarea></div>
                        <div class="col-12"><label class="form-label small fw-bold">Agenda</label>
                            <textarea name="agenda" class="form-control form-control-sm" rows="3" maxlength="20000" placeholder="1. ...&#10;2. ...">{{ $d('agenda') }}</textarea></div>
                        <div class="col-12"><label class="form-label small fw-bold">Decisions / resolutions passed</label>
                            <textarea name="decisions" class="form-control form-control-sm" rows="4" maxlength="20000" placeholder="RESOLVED THAT ...">{{ $d('decisions') }}</textarea></div>
                    </div>
                    <div class="form-text">Attach the signed minutes, notice, agenda and attendance sheet below (choose the file type for each upload).</div>
                </div></div>
                <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
                    <h6 class="fw-bold mb-2"><i class="fas fa-paperclip me-1"></i> {{ $doc->exists ? 'Add more files (optional)' : 'Files' }}</h6>
                    <label class="form-label small fw-bold">These files are</label>
                    <select name="file_kind" class="form-select form-select-sm mb-2">
                        @foreach(\App\Models\CompanyDocumentFile::KINDS as $k => $label)<option value="{{ $k }}" @selected(old('file_kind', $isMeeting ? 'minutes' : 'document') === $k)>{{ $label }}</option>@endforeach
                    </select>
                    <input type="file" name="files[]" class="form-control form-control-sm" multiple accept=".pdf,.doc,.docx,.xls,.xlsx,.csv,.jpg,.jpeg,.png">
                    <div class="form-text">PDF, Word, Excel or a JPG / PNG scan; up to 10 files, 20 MB each. Stored privately (not on any web address).</div>
                </div></div>
            </div>
        </div>
        <div class="mt-3 d-flex justify-content-end gap-2">
            <button class="btn btn-primary px-4" id="cd-save"><i class="fas fa-save me-1"></i> Save</button>
        </div>
    </form>
</div>
@endsection

@push('js')
<script>
    (function () {
        var cat = document.getElementById('cd-cat'), box = document.getElementById('cd-meeting'), type = document.getElementById('cd-mtype'),
            no = document.getElementById('cd-mno'), hint = document.getElementById('cd-hint'), next = @json($nextNos), auto = no.value === '';
        function sync() {
            var o = cat.options[cat.selectedIndex]; hint.textContent = o ? (o.title || '') : '';
            var meeting = o && o.dataset.meeting === '1';
            if (meeting) { box.style.display = ''; if (!type.value) type.value = o.dataset.slug === 'general-meetings' ? 'agm' : 'board'; }
            else if (!type.value) box.style.display = 'none';
            if (auto && type.value && next[type.value]) no.value = next[type.value];
        }
        cat.addEventListener('change', sync);
        type.addEventListener('change', function () { if (auto || no.value === '') { auto = true; no.value = next[type.value] || ''; } });
        no.addEventListener('input', function () { auto = false; });
        sync();
        document.getElementById('cd-form').addEventListener('submit', function (e) {
            if (this.dataset.sending === '1') { e.preventDefault(); return; }
            this.dataset.sending = '1'; var b = document.getElementById('cd-save'); b.disabled = true; b.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Saving...';
        });
    })();
</script>
@endpush
