@extends('admin.layouts.master')

@section('title', 'My punch requests')

{{-- 30 Nov 2026: a caller's own "Punch lead" requests and whether they are punched (no message: it holds the number) --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="mb-4">
        <h3 class="fw-bold mb-1"><i class="fas fa-paper-plane me-2" style="color:#7c3aed"></i>My punch requests</h3>
        <p class="text-muted small mb-0">Leads you sent to <b>{{ $to->name ?? 'the punch person' }}</b> with <b>Punch lead</b> on the call form. You get a pop-up here when one is punched.</p>
    </div>
    <div class="card border-0 shadow-sm rounded-3">
        <div class="table-responsive">
            <table class="table align-middle mb-0">
                <thead class="table-light"><tr><th>Student</th><th>Punch at</th><th>Asked</th><th>Status</th><th>Note</th></tr></thead>
                <tbody>
                @forelse($rows as $p)
                    <tr>
                        <td class="fw-semibold">{{ $p->student }}</td>
                        <td>{{ $p->university }}</td>
                        <td class="small text-muted">{{ \Carbon\Carbon::parse($p->created_at)->format('d M, h:i A') }}</td>
                        <td>
                            @if($p->status === 'done')
                                <span class="badge bg-success">Punched</span>
                                <div class="small text-muted">by {{ $p->done_name }} · {{ \Carbon\Carbon::parse($p->done_at)->format('d M, h:i A') }}</div>
                            @else
                                <span class="badge bg-warning text-dark">Waiting</span>
                            @endif
                        </td>
                        <td class="small">{{ $p->done_note }}</td>
                    </tr>
                @empty
                    <tr><td colspan="5" class="text-center text-muted py-5">No punch requests yet. Use <b>Punch lead</b> on the call form.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>
</div>
@endsection
