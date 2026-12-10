@extends('admin.layouts.master')

@section('title', $doc->title)

@include('admin.company_documents._style')

@section('content')
<div class="container-fluid">
    @php $left = $doc->daysLeft(); @endphp
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3 cd-head">
        <div>
            <div class="small text-muted"><a href="{{ route('admin.company-documents.index', ['category' => $doc->category_id]) }}"><i class="fas {{ $doc->category->icon ?? 'fa-folder' }} me-1"></i>{{ $doc->category->name ?? 'Folder' }}</a></div>
            <h4 class="mb-0 fw-bold">{{ $doc->title }} <span class="cd-official ms-2">Official use only</span></h4>
        </div>
        <div class="d-flex flex-wrap gap-2">
            <a href="{{ route('admin.company-documents.index', ['category' => $doc->category_id]) }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-arrow-left me-1"></i> Back</a>
            @can('company-documents-edit')<a href="{{ route('admin.company-documents.edit', $doc->id) }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-pen me-1"></i> Edit</a>@endcan
            @can('company-documents-delete')
                <form method="POST" action="{{ route('admin.company-documents.destroy', $doc->id) }}" onsubmit="return confirm('Remove this document from the list? The record and its files are kept and can be brought back.');">
                    @csrf @method('DELETE')<button class="btn btn-outline-danger btn-sm"><i class="fas fa-trash me-1"></i> Remove</button>
                </form>
            @endcan
        </div>
    </div>
    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if ($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    <div class="row g-3">
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
                <div class="row g-3 small">
                    <div class="col-sm-6"><div class="text-muted">Date</div><div class="fw-semibold">{{ $doc->doc_date?->format('d M Y') ?: '—' }} @if($doc->doc_date)<span class="text-muted fw-normal">(FY {{ \App\Models\CompanyDocument::financialYear($doc->doc_date) }})</span>@endif</div></div>
                    <div class="col-sm-6"><div class="text-muted">Reference / number</div><div class="fw-semibold">{{ $doc->reference_no ?: '—' }}</div></div>
                    <div class="col-sm-6"><div class="text-muted">Issued by / other party</div><div class="fw-semibold">{{ $doc->issued_by ?: '—' }}</div></div>
                    <div class="col-sm-6"><div class="text-muted">Valid until</div><div class="fw-semibold">
                        @if($doc->valid_until){{ $doc->valid_until->format('d M Y') }}
                            @if($left < 0)<span class="cd-badge cd-expired ms-1">Expired</span>@elseif($left <= $doc->remind_days)<span class="cd-badge cd-due ms-1">{{ $left }} {{ \Illuminate\Support\Str::plural('day', $left) }} left</span>@else<span class="cd-badge cd-ok ms-1">Valid</span>@endif
                        @else — @endif</div></div>
                    @if($doc->tags)<div class="col-12"><div class="text-muted">Tags</div>@foreach(array_filter(array_map('trim', explode(',', $doc->tags))) as $t)<span class="badge bg-light text-dark border me-1">{{ $t }}</span>@endforeach</div>@endif
                    @if($doc->notes)<div class="col-12"><div class="text-muted">Notes</div><p class="cd-pre">{{ $doc->notes }}</p></div>@endif
                    <div class="col-12 text-muted">Added by {{ $doc->creator->name ?? 'staff' }} on {{ $doc->created_at?->format('d M Y, H:i') }}</div>
                </div>
            </div></div>

            @if($doc->meeting_type || $doc->attendees || $doc->agenda || $doc->decisions)
                <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
                    <h6 class="fw-bold mb-3"><i class="fas fa-users text-primary me-1"></i> {{ \App\Models\CompanyDocument::MEETING_TYPES[$doc->meeting_type] ?? 'Meeting' }} {{ $doc->meeting_no ? '· ' . $doc->meeting_no : '' }}</h6>
                    @if($doc->meeting_venue)<div class="small mb-2"><span class="text-muted">Place:</span> {{ $doc->meeting_venue }}</div>@endif
                    @if($doc->attendees)<div class="small text-muted">Present</div><p class="cd-pre mb-3">{{ $doc->attendees }}</p>@endif
                    @if($doc->agenda)<div class="small text-muted">Agenda</div><p class="cd-pre mb-3">{{ $doc->agenda }}</p>@endif
                    @if($doc->decisions)<div class="small text-muted">Decisions / resolutions passed</div><p class="cd-pre">{{ $doc->decisions }}</p>@endif
                </div></div>
            @endif
        </div>

        <div class="col-lg-5">
            <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
                <h6 class="fw-bold mb-2"><i class="fas fa-paperclip me-1"></i> Files ({{ $doc->files->count() }})</h6>
                @forelse($doc->files as $f)
                    <div class="d-flex align-items-start gap-2 py-2 border-bottom">
                        <i class="fas {{ str_contains((string) $f->mime, 'pdf') ? 'fa-file-pdf text-danger' : (str_starts_with((string) $f->mime, 'image/') ? 'fa-file-image text-success' : 'fa-file-alt text-secondary') }} mt-1"></i>
                        <div class="flex-grow-1 small">
                            <div class="fw-semibold text-break">{{ $f->original_name }}</div>
                            <div class="text-muted">{{ $f->kindLabel() }} · {{ $f->sizeLabel() }} · {{ $f->created_at?->format('d M Y') }}{{ $f->uploader ? ' · ' . $f->uploader->name : '' }}</div>
                        </div>
                        <div class="text-nowrap">
                            @if($f->viewable())<a href="{{ route('admin.company-documents.file', $f->id) }}" target="_blank" rel="noopener" class="btn btn-light btn-sm border" title="Open"><i class="fas fa-eye"></i></a>@endif
                            <a href="{{ route('admin.company-documents.file', [$f->id, 'download' => 1]) }}" class="btn btn-light btn-sm border" title="Download"><i class="fas fa-download"></i></a>
                            @can('company-documents-delete')
                                <form method="POST" action="{{ route('admin.company-documents.files.destroy', $f->id) }}" class="d-inline" onsubmit="return confirm('Remove {{ addslashes($f->original_name) }} from the list? The file is kept.');">
                                    @csrf @method('DELETE')<button class="btn btn-light btn-sm border text-danger" title="Remove"><i class="fas fa-times"></i></button>
                                </form>
                            @endcan
                        </div>
                    </div>
                @empty
                    <div class="text-muted small">No files yet.</div>
                @endforelse

                @can('company-documents-add')
                    <form method="POST" action="{{ route('admin.company-documents.files.store', $doc->id) }}" enctype="multipart/form-data" class="mt-3" id="cd-add">
                        @csrf
                        <div class="row g-2">
                            <div class="col-sm-5"><select name="file_kind" class="form-select form-select-sm">
                                @foreach(\App\Models\CompanyDocumentFile::KINDS as $k => $label)<option value="{{ $k }}" @selected(($doc->meeting_type ? 'minutes' : 'document') === $k)>{{ $label }}</option>@endforeach
                            </select></div>
                            <div class="col-sm-7"><input type="file" name="files[]" class="form-control form-control-sm" multiple required accept=".pdf,.doc,.docx,.xls,.xlsx,.csv,.jpg,.jpeg,.png"></div>
                        </div>
                        <button class="btn btn-primary btn-sm mt-2 w-100" id="cd-add-btn"><i class="fas fa-upload me-1"></i> Add files</button>
                    </form>
                @endcan
            </div></div>

            @if($logs->isNotEmpty())
                <div class="card border-0 shadow-sm rounded-4"><div class="card-body">
                    <h6 class="fw-bold mb-2"><i class="fas fa-history me-1"></i> Activity</h6>
                    <ul class="list-unstyled small mb-0">
                        @foreach($logs as $l)
                            <li class="py-1 border-bottom"><b>{{ $l->staff_name ?: 'Staff #' . $l->admin_id }}</b> {{ $l->action }}{{ $l->detail ? ': ' . $l->detail : '' }}
                                <span class="text-muted">· {{ \Carbon\Carbon::parse($l->created_at)->format('d M Y, H:i') }}</span></li>
                        @endforeach
                    </ul>
                </div></div>
            @endif
        </div>
    </div>
</div>
@endsection

@push('js')
<script>
    (function () { var f = document.getElementById('cd-add'); if (!f) return;
        f.addEventListener('submit', function (e) { if (this.dataset.sending === '1') { e.preventDefault(); return; } this.dataset.sending = '1';
            var b = document.getElementById('cd-add-btn'); b.disabled = true; b.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Uploading...'; }); })();
</script>
@endpush
