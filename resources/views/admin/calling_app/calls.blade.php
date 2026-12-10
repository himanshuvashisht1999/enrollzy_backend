@extends('admin.layouts.master')

@section('title', 'Calls log')

{{-- 29 Nov 2026: calls reported by the Enrollzy Calling App (callers: their own; admins: everyone's) --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-list text-primary me-2"></i>Calls log</h3>
            <p class="text-muted small mb-0">Calls made from, and student calls received on, the phones linked to the Calling App. Personal calls are never recorded here.</p>
        </div>
        <a href="{{ route('admin.calling-app.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-mobile-alt me-1"></i> Calling App</a>
    </div>

    <div class="card border-0 shadow-sm rounded-3 mb-4">
        <div class="card-body">
            <form method="GET" class="row g-3 align-items-end">
                <div class="col-md-3">
                    <label class="form-label small fw-bold">Type</label>
                    <select name="type" class="form-select">
                        <option value="">All calls</option>
                        @foreach(['outgoing' => 'Made', 'incoming' => 'Students called (answered)', 'missed' => 'Missed / rejected'] as $v => $l)
                            <option value="{{ $v }}" {{ request('type') === $v ? 'selected' : '' }}>{{ $l }}</option>
                        @endforeach
                    </select>
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-bold">Date</label>
                    <input type="date" name="date" class="form-control" value="{{ request('date') }}">
                </div>
                @if($top)
                    <div class="col-md-3">
                        <label class="form-label small fw-bold">Staff</label>
                        <select name="staff" class="form-select">
                            <option value="">Everyone</option>
                            @foreach($staff as $s)
                                <option value="{{ $s->id }}" {{ (string) request('staff') === (string) $s->id ? 'selected' : '' }}>{{ $s->name }}</option>
                            @endforeach
                        </select>
                    </div>
                @endif
                <div class="col-md-3 d-flex gap-2">
                    <button class="btn btn-primary w-100"><i class="fas fa-filter me-1"></i> Filter</button>
                    <a href="{{ route('admin.calling-app.calls') }}" class="btn btn-outline-secondary"><i class="fas fa-redo"></i></a>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body p-0">
            <div class="table-responsive">
                <table class="table table-hover align-middle mb-0">
                    <thead class="table-light small text-uppercase">
                        <tr><th class="ps-3">When</th><th>Student</th><th>Call</th><th>Duration</th><th>SIM</th>@if($top)<th>Staff</th>@endif<th>Recording</th></tr>
                    </thead>
                    <tbody>
                        @forelse($calls as $c)
                            @php
                                $dir = ['outgoing' => ['Made', 'bg-primary-subtle text-primary', 'fa-arrow-up'], 'incoming' => ['Student called', 'bg-success-subtle text-success', 'fa-arrow-down'],
                                        'missed' => ['Missed', 'bg-danger-subtle text-danger', 'fa-phone-slash'], 'rejected' => ['Rejected', 'bg-danger-subtle text-danger', 'fa-ban']][$c->direction] ?? [$c->direction, 'bg-light text-dark', 'fa-phone'];
                            @endphp
                            <tr>
                                <td class="ps-3 small">{{ $c->started_at->format('d M, h:i A') }}</td>
                                <td>
                                    <div class="fw-bold">{{ $c->customer->name ?? 'Student' }}</div>
                                    <div class="small text-muted font-monospace">{{ $showNumbers ? $c->phone : $c->maskedPhone() }}</div>
                                </td>
                                <td><span class="badge {{ $dir[1] }}"><i class="fas {{ $dir[2] }} me-1"></i>{{ $dir[0] }}</span>
                                    @if($c->direction === 'outgoing' && !$c->duration_sec)<div class="small text-muted">not answered</div>@endif
                                </td>
                                <td class="small">{{ $c->duration_sec ? $c->durationLabel() : '—' }}</td>
                                <td class="small">{{ $c->sim_slot !== null ? 'SIM ' . ($c->sim_slot + 1) : '—' }}{{ $c->sim_label ? ' · ' . $c->sim_label : '' }}</td>
                                @if($top)<td class="small">{{ $c->staff->name ?? '—' }}</td>@endif
                                <td>
                                    @if($c->recording_path)
                                        <audio controls preload="none" style="height:32px;max-width:220px" src="{{ route('admin.calling-app.recording', $c->id) }}"></audio>
                                    @else
                                        <span class="small text-muted">—</span>
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="{{ $top ? 7 : 6 }}" class="text-center text-muted py-5">No calls yet.</td></tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
        @if($calls->hasPages())
            <div class="card-footer bg-white">{{ $calls->links() }}</div>
        @endif
    </div>
</div>
@endsection
