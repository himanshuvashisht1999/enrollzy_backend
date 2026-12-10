@extends('admin.layouts.master')

@section('title', 'Company Documents')

@include('admin.company_documents._style')

@section('content')
<div class="container-fluid">
    @php
        $q = fn ($extra) => route('admin.company-documents.index', array_filter(array_merge($filters, $extra), fn ($v) => $v !== null && $v !== ''));
        $vw = $filters['view'] ?? '';
        $canAdd = auth()->user()->can('company-documents-add');
    @endphp
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3 cd-head">
        <div>
            <h4 class="mb-0 fw-bold"><i class="fas fa-folder-open text-primary me-1"></i> Company Documents <span class="cd-official ms-2">Official use only</span></h4>
            <div class="text-muted small">Soft copies of every company document and the minutes of every meeting. Files are private; each view and download is recorded.</div>
            @if(\Illuminate\Support\Facades\Route::has('admin.company-documents.lock.now') && session(\App\Http\Middleware\CompanyDocsLock::SESSION_KEY))
                <form method="POST" action="{{ route('admin.company-documents.lock.now') }}" class="small text-muted mt-1">
                    @csrf<i class="fas fa-lock-open text-success me-1"></i>Verified by OTP, open until {{ \Carbon\Carbon::createFromTimestamp(session(\App\Http\Middleware\CompanyDocsLock::SESSION_KEY))->setTimezone(config('app.timezone'))->format('H:i') }}
                    <button class="btn btn-link btn-sm p-0 ms-1 align-baseline">Lock now</button>
                </form>
            @endif
        </div>
        @if($canAdd)
            <div class="d-flex flex-wrap gap-2">
                <a href="{{ route('admin.company-documents.create', ['category' => optional($categories->firstWhere('slug', 'board-meetings'))->id]) }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-users me-1"></i> Record a meeting</a>
                <a href="{{ route('admin.company-documents.create', array_filter(['category' => $category?->id])) }}" class="btn btn-primary btn-sm"><i class="fas fa-plus me-1"></i> Add document</a>
            </div>
        @endif
    </div>
    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-danger py-2">{{ session('error') }}</div>@endif

    <div class="cd-cards mb-3">
        <a class="cd-card {{ $vw === '' && !$category ? 'on' : '' }}" href="{{ route('admin.company-documents.index') }}"><div class="n">{{ $counts['all'] }}</div><div class="t">All documents</div></a>
        <a class="cd-card {{ $vw === 'due' ? 'on' : '' }}" href="{{ $q(['view' => 'due', 'page' => null]) }}"><div class="n text-warning">{{ $counts['due'] }}</div><div class="t">Renewal due soon</div></a>
        <a class="cd-card {{ $vw === 'expired' ? 'on' : '' }}" href="{{ $q(['view' => 'expired', 'page' => null]) }}"><div class="n text-danger">{{ $counts['expired'] }}</div><div class="t">Expired</div></a>
        <div class="cd-card"><div class="n">{{ $counts['files'] }}</div><div class="t">Files stored</div></div>
    </div>

    <div class="cd-wrap">
        <div>
            <div class="card border-0 shadow-sm rounded-4 p-2 cd-folders">
                <a href="{{ $q(['category' => null, 'page' => null]) }}" class="{{ !$category ? 'on' : '' }}"><i class="fas fa-layer-group" style="width:16px"></i> All folders <span class="n">{{ $counts['all'] }}</span></a>
                @foreach($categories as $c)
                    <a href="{{ $q(['category' => $c->id, 'page' => null]) }}" class="{{ $category && $category->id === $c->id ? 'on' : '' }}" title="{{ $c->hint }}"><i class="fas {{ $c->icon ?: 'fa-folder' }}" style="width:16px"></i> {{ $c->name }} <span class="n">{{ $c->documents_count }}</span></a>
                @endforeach
            </div>
            @can('company-documents-edit')
                <div class="mt-2 small"><a href="#cd-newfolder" data-bs-toggle="collapse"><i class="fas fa-folder-plus me-1"></i> Add a folder</a></div>
                <form method="POST" action="{{ route('admin.company-documents.folders.store') }}" class="collapse card border-0 shadow-sm rounded-4 p-3 mt-2" id="cd-newfolder">
                    @csrf
                    <input name="name" class="form-control form-control-sm mb-2" maxlength="120" placeholder="Folder name" required>
                    <div class="form-check small mb-2"><input class="form-check-input" type="checkbox" name="is_meeting" value="1" id="cd-ism"><label class="form-check-label" for="cd-ism">This folder holds meetings (agenda, minutes, attendees)</label></div>
                    <button class="btn btn-primary btn-sm w-100">Add folder</button>
                </form>
            @endcan
        </div>
        <div>
            @if($category)<div class="small text-muted mb-2"><b>{{ $category->name }}:</b> {{ $category->hint }}</div>@endif
            <form method="GET" class="card border-0 shadow-sm rounded-4 p-3 mb-3">
                <div class="row g-2 align-items-end">
                    @if($category)<input type="hidden" name="category" value="{{ $category->id }}">@endif
                    @if($vw)<input type="hidden" name="view" value="{{ $vw }}">@endif
                    <div class="col-md-7"><label class="form-label small fw-bold text-muted">Search</label><input name="q" value="{{ $filters['q'] ?? '' }}" class="form-control form-control-sm" placeholder="Title, reference, issued by, tags, meeting number, decisions, file name"></div>
                    <div class="col-md-3"><label class="form-label small fw-bold text-muted">Financial year</label>
                        <select name="fy" class="form-select form-select-sm"><option value="">All years</option>@foreach($years as $y)<option value="{{ $y }}" @selected(($filters['fy'] ?? '') === $y)>{{ $y }}</option>@endforeach</select></div>
                    <div class="col-md-2"><button class="btn btn-primary btn-sm w-100">Search</button></div>
                </div>
            </form>

            <div class="card border-0 shadow-sm rounded-4">
                <div class="table-responsive">
                    <table class="table table-hover mb-0 cd-table">
                        <thead class="table-light"><tr><th>Document</th><th>Folder</th><th>Date</th><th>Valid until</th><th class="text-center">Files</th></tr></thead>
                        <tbody>
                        @forelse($documents as $d)
                            @php $left = $d->daysLeft(); @endphp
                            <tr>
                                <td><a href="{{ route('admin.company-documents.show', $d->id) }}" class="fw-semibold">{{ $d->title }}</a>
                                    <div class="small text-muted">
                                        @if($d->meeting_type)<span class="cd-badge cd-meeting me-1">{{ $d->meeting_no ?: \App\Models\CompanyDocument::MEETING_TYPES[$d->meeting_type] }}</span>@endif
                                        {{ collect([$d->reference_no ? 'Ref ' . $d->reference_no : null, $d->issued_by])->filter()->implode(' · ') }}</div></td>
                                <td class="small">{{ $d->category->name ?? '—' }}</td>
                                <td class="small text-nowrap">{{ $d->doc_date?->format('d M Y') ?: '—' }}</td>
                                <td class="small text-nowrap">@if($d->valid_until){{ $d->valid_until->format('d M Y') }}
                                    @if($left < 0)<div><span class="cd-badge cd-expired">Expired</span></div>@elseif($left <= $d->remind_days)<div><span class="cd-badge cd-due">{{ $left }} {{ \Illuminate\Support\Str::plural('day', $left) }} left</span></div>@endif
                                    @else — @endif</td>
                                <td class="text-center">{{ $d->files_count }}</td>
                            </tr>
                        @empty
                            <tr><td colspan="5" class="text-center text-muted py-5">{{ ($filters['q'] ?? '') !== '' || $vw || ($filters['fy'] ?? '') ? 'No documents match this search.' : 'No documents in this folder yet.' }}
                                @if($canAdd)<div class="mt-2"><a href="{{ route('admin.company-documents.create', array_filter(['category' => $category?->id])) }}" class="btn btn-primary btn-sm"><i class="fas fa-plus me-1"></i> Add the first one</a></div>@endif</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
                @if($documents->hasPages())<div class="p-3">{{ $documents->links('pagination::bootstrap-5') }}</div>@endif
            </div>
        </div>
    </div>
</div>
@endsection
