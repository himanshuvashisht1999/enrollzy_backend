@extends('admin.layouts.master')

@section('title', 'Lead Hub · ' . ($student->name ?: 'Student'))

@push('css')
<style>
    .lh-tl { list-style: none; padding: 0; margin: 0; }
    .lh-tl li { display: grid; grid-template-columns: 34px 1fr; gap: 12px; padding: 12px 0; border-bottom: 1px solid #f1f3f5; }
    .lh-tl .ic { width: 34px; height: 34px; border-radius: 50%; display: flex; align-items: center; justify-content: center; font-size: .85rem; }
    .lh-tl .enquiry .ic { background: #e7f1ff; color: #0b5ed7; } .lh-tl .call .ic { background: #e6f6ec; color: #18794e; } .lh-tl .log .ic { background: #f1f3f5; color: #495057; }
    .lh-tl .d { white-space: pre-line; color: #495057; font-size: .86rem; }
    .lh-tl .m { font-size: .78rem; color: #6c757d; }
</style>
@endpush

@section('content')
<div class="container-fluid">
    <a href="{{ url()->previous() !== url()->current() ? url()->previous() : route('admin.lead-hub.index') }}" class="small text-decoration-none"><i class="fas fa-arrow-left me-1"></i> Back</a>
    <div class="row g-3 mt-1">
        <div class="col-lg-4">
            <div class="card border-0 shadow-sm rounded-4 p-3">
                <h5 class="fw-bold mb-1">{{ $student->name ?: 'Name not given' }}</h5>
                <div class="mb-2">{{ $student->mobile ?: $student->phone }} @if($student->email)<span class="text-muted">· {{ $student->email }}</span>@endif</div>
                <table class="table table-sm mb-0 small">
                    <tr><th class="text-muted fw-normal">Lead source pool</th><td>{{ $pool }}</td></tr>
                    <tr><th class="text-muted fw-normal">First came from</th><td>{{ $student->source ?: 'CRM / import' }}</td></tr>
                    <tr><th class="text-muted fw-normal">Student since</th><td>{{ $student->created_at ? \Carbon\Carbon::parse($student->created_at)->format('d M Y') : '—' }}</td></tr>
                    <tr><th class="text-muted fw-normal">Assigned to</th><td>{{ $assignment->staff ?? 'Not assigned' }}@if($assignment)<div class="text-muted">since {{ \Carbon\Carbon::parse($assignment->created_at)->format('d M Y') }}</div>@endif</td></tr>
                    <tr><th class="text-muted fw-normal">Enquiries</th><td>{{ $leadCount }}</td></tr>
                    <tr><th class="text-muted fw-normal">Calls</th><td>{{ $callCount }}</td></tr>
                    @if($student->city || $student->state)<tr><th class="text-muted fw-normal">Place</th><td>{{ trim($student->city . ', ' . $student->state, ', ') }}</td></tr>@endif
                    <tr><th class="text-muted fw-normal">Website account</th><td>{{ $student->password ? 'Yes' : 'No' }}</td></tr>
                </table>
            </div>
        </div>
        <div class="col-lg-8">
            <div class="card border-0 shadow-sm rounded-4 p-3">
                <h6 class="fw-bold mb-2">Timeline</h6>
                <ul class="lh-tl">
                    @forelse($events as $e)
                        <li class="{{ $e['kind'] }}">
                            <div class="ic"><i class="fas {{ $e['icon'] }}"></i></div>
                            <div>
                                <div class="fw-semibold">{{ $e['title'] }}</div>
                                <div class="m">{{ \Carbon\Carbon::parse($e['at'])->format('d M Y, H:i') }} · {{ \Carbon\Carbon::parse($e['at'])->diffForHumans() }}</div>
                                @if($e['detail'])<div class="d mt-1">{{ $e['detail'] }}</div>@endif
                                @foreach($e['meta'] as $k => $v)<div class="m">{{ $k }}: {{ $v }}</div>@endforeach
                                @if($e['url'])<a class="m" href="{{ $e['url'] }}" target="_blank" rel="noopener">{{ preg_replace('#^https?://[^/]+#', '', $e['url']) ?: '/' }}</a>@endif
                            </div>
                        </li>
                    @empty
                        <li><div></div><div class="text-muted">Nothing recorded yet.</div></li>
                    @endforelse
                </ul>
            </div>
        </div>
    </div>
</div>
@endsection
