@extends('admin.layouts.master')

@section('title', 'Punch requests')

{{-- 30 Nov 2026: "Punch lead" requests from the call form (App\Support\Calling\LeadPunch). Punch person + admins. --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-paper-plane me-2" style="color:#7c3aed"></i>Punch requests</h3>
            <p class="text-muted small mb-0">Callers press <b>Punch lead</b> on the call form. Copy the message, punch the lead at the university, then mark it punched. Requests go to <b>{{ $to->name ?? 'the punch person' }}</b> (CRM &gt; Calling App &gt; Settings).</p>
        </div>
        <div class="btn-group">
            <a href="{{ route('admin.calling-app.punches') }}" class="btn btn-sm {{ $status === 'open' ? 'btn-primary' : 'btn-outline-primary' }}">Waiting ({{ $openCount }})</a>
            <a href="{{ route('admin.calling-app.punches', ['status' => 'done']) }}" class="btn btn-sm {{ $status === 'done' ? 'btn-primary' : 'btn-outline-primary' }}">Punched</a>
        </div>
    </div>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-warning py-2">{{ session('error') }}</div>@endif

    <div class="row g-3">
        @forelse($rows as $p)
            <div class="col-xl-4 col-lg-6">
                <div class="card border-0 shadow-sm rounded-3 h-100">
                    <div class="card-body d-flex flex-column">
                        <div class="d-flex justify-content-between gap-2">
                            <div>
                                <div class="fw-bold">{{ $p->student }}</div>
                                <div class="small text-muted">Punch at <b>{{ $p->university }}</b> · by {{ $p->caller }} · {{ \Carbon\Carbon::parse($p->created_at)->format('d M, h:i A') }}</div>
                            </div>
                            <span class="badge {{ $p->status === 'done' ? 'bg-success' : 'bg-warning text-dark' }} align-self-start">{{ $p->status === 'done' ? 'Punched' : 'Waiting' }}</span>
                        </div>
                        <pre class="bg-light rounded-3 p-3 small my-3 flex-grow-1" style="white-space:pre-wrap;font-family:inherit">{{ $p->message }}</pre>
                        @if($p->status === 'open')
                            <form method="POST" action="{{ route('admin.calling-app.punches.done', $p->id) }}" class="d-flex gap-2">
                                @csrf
                                <button type="button" class="btn btn-outline-secondary btn-sm ez-copy" data-text="{{ $p->message }}"><i class="far fa-copy me-1"></i>Copy</button>
                                <input type="text" name="note" class="form-control form-control-sm" maxlength="300" placeholder="Note (optional), e.g. application no.">
                                <button class="btn btn-success btn-sm text-nowrap"><i class="fas fa-check me-1"></i>Punched</button>
                            </form>
                        @else
                            <div class="small text-muted">Punched by {{ $p->done_name }} · {{ \Carbon\Carbon::parse($p->done_at)->format('d M, h:i A') }}{{ $p->done_note ? ' · ' . $p->done_note : '' }}</div>
                        @endif
                    </div>
                </div>
            </div>
        @empty
            <div class="col-12"><div class="card border-0 shadow-sm rounded-3"><div class="card-body text-center text-muted py-5">{{ $status === 'open' ? 'Nothing waiting. New punch requests show here and in the bell.' : 'No punched requests yet.' }}</div></div></div>
        @endforelse
    </div>
</div>
@endsection

@push('js')
<script>
document.addEventListener('click', function (e) {
    var b = e.target.closest('.ez-copy'); if (!b) return;
    navigator.clipboard.writeText(b.dataset.text).then(function () { if (window.toastr) toastr.success('Message copied'); });
});
</script>
@endpush
