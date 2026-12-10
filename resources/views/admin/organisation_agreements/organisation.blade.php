@extends('admin.layouts.master')

@section('title', 'Agreements & MOUs: ' . $organisation->name)

@push('css')
<style>
    .ag-badge { font-size: .72rem; font-weight: 600; padding: 3px 9px; border-radius: 20px; white-space: nowrap; }
    .ag-active { background: #e6f6ec; color: #18794e; } .ag-draft, .ag-sent { background: #fff4e5; color: #9a5b00; }
    .ag-expired, .ag-terminated { background: #fde8e8; color: #b42318; }
    .ag-official { background: #1f2a44; color: #fff; font-size: .7rem; letter-spacing: .04em; padding: 3px 8px; border-radius: 6px; text-transform: uppercase; }
    .ag-table td { vertical-align: top; font-size: .88rem; }
</style>
@endpush

@section('content')
<div class="container-fluid">
    @include('admin.partials.org_breadcrumb', ['bcOrg' => $organisation, 'bcHere' => 'agreements'])
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="mb-0 fw-bold">Agreements &amp; MOUs <span class="ag-official ms-2">Official use only</span></h4>
            <div class="text-muted small">{{ $organisation->name }}. Signed copies are kept in the CRM's private folder and open only for staff with permission; every upload and open is recorded.</div>
        </div>
        <div class="d-flex gap-2">
            <a href="{{ route('admin.agreements.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-list me-1"></i> All agreements</a>
            <a href="{{ route('admin.organisations.edit', $organisation->id) }}" class="btn btn-secondary btn-sm">Back to {{ \Illuminate\Support\Str::limit($organisation->name, 30) }}</a>
        </div>
    </div>

    @if ($errors->any())
        <div class="alert alert-danger"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>
    @endif

    <div class="card border-0 shadow-sm rounded-4 mb-3">
        <div class="table-responsive">
            <table class="table table-hover mb-0 ag-table">
                <thead class="table-light"><tr><th>Agreement</th><th>Status</th><th>Signed</th><th>Valid</th><th>Signed by</th><th>File</th><th></th></tr></thead>
                <tbody>
                @forelse($agreements as $a)
                    @php $st = $a->shownStatus(); $left = $a->daysLeft(); @endphp
                    <tr>
                        <td><div class="fw-semibold">{{ $a->title }}</div><div class="small text-muted">{{ $a->typeLabel() }}{{ $a->reference_no ? ' · Ref ' . $a->reference_no : '' }}</div>
                            @if($a->commercial_terms)<div class="small mt-1" style="white-space:pre-line">{{ \Illuminate\Support\Str::limit($a->commercial_terms, 160) }}</div>@endif</td>
                        <td><span class="ag-badge ag-{{ $st }}">{{ \App\Models\OrganisationAgreement::STATUSES[$st] ?? ucfirst($st) }}</span>
                            @if($st === 'active' && $left !== null && $left <= 60)<div class="small text-danger fw-semibold mt-1">Ends in {{ $left }} {{ \Illuminate\Support\Str::plural('day', $left) }}</div>@endif
                            @if($a->auto_renew)<div class="small text-muted mt-1">Renews automatically</div>@endif</td>
                        <td class="text-nowrap small">{{ $a->signed_on?->format('d M Y') ?: '—' }}</td>
                        <td class="text-nowrap small">{{ $a->valid_from?->format('d M Y') ?: '—' }} – {{ $a->valid_until?->format('d M Y') ?: 'no end date' }}
                            @if($a->notice_days)<div class="text-muted">Notice {{ $a->notice_days }} days</div>@endif</td>
                        <td class="small">@if($a->partner_signatory)<div>{{ $a->partner_signatory }}</div>@endif @if($a->our_signatory)<div class="text-muted">Enrollzy: {{ $a->our_signatory }}</div>@endif</td>
                        <td class="small text-nowrap">
                            @if($a->file_path)
                                <a href="{{ route('admin.agreements.file', $a->id) }}" target="_blank" rel="noopener"><i class="fas fa-file-alt me-1"></i>Open</a>
                                · <a href="{{ route('admin.agreements.file', [$a->id, 'download' => 1]) }}">Download</a>
                                <div class="text-muted">{{ $a->sizeLabel() }}</div>
                            @else — @endif
                        </td>
                        <td class="text-end text-nowrap">
                            @can('organisation-agreements-edit')<a href="{{ route('admin.agreements.edit', $a->id) }}" class="btn btn-outline-primary btn-sm">Edit</a>@endcan
                            @can('organisation-agreements-delete')
                                <form method="POST" action="{{ route('admin.agreements.destroy', $a->id) }}" class="d-inline" onsubmit="return confirm('Remove this agreement from the list? The record and its file are kept and can be brought back.');">
                                    @csrf @method('DELETE')<button class="btn btn-outline-danger btn-sm">Remove</button>
                                </form>
                            @endcan
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="7" class="text-center text-muted py-4">No MOU or agreement saved for {{ $organisation->name }} yet.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>

    @can('organisation-agreements-add')
        <div class="card border-0 shadow-sm rounded-4 mb-3">
            <div class="card-body">
                <h5 class="fw-bold mb-3"><i class="fas fa-file-signature me-1 text-primary"></i> Add an MOU / agreement</h5>
                <form method="POST" action="{{ route('admin.agreements.store', $organisation->id) }}" enctype="multipart/form-data">
                    @csrf
                    @include('admin.organisation_agreements._form', ['agreement' => null])
                    <div class="mt-3"><button class="btn btn-primary"><i class="fas fa-save me-1"></i> Save agreement</button></div>
                </form>
            </div>
        </div>
    @endcan

    @if($logs->isNotEmpty())
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h6 class="fw-bold mb-2">Activity (who uploaded, opened or changed these files)</h6>
                <ul class="list-unstyled small mb-0">
                    @foreach($logs as $l)
                        <li class="py-1 border-bottom"><b>{{ $l->staff_name ?: 'Staff #' . $l->admin_id }}</b> {{ $l->action }} <i>{{ $l->title }}</i>{{ $l->detail && $l->action !== 'removed' ? ' (' . $l->detail . ')' : '' }}
                            <span class="text-muted">· {{ \Carbon\Carbon::parse($l->created_at)->format('d M Y, H:i') }}</span></li>
                    @endforeach
                </ul>
            </div>
        </div>
    @endif
</div>
@endsection
