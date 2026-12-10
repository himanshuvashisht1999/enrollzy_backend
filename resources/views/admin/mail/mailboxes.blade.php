@extends('admin.layouts.master')

@section('title', 'Staff Mailboxes')

@section('content')
<div class="container-fluid">
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="mb-0 fw-bold"><i class="fas fa-inbox text-warning me-1"></i> Staff Mailboxes</h4>
            <div class="text-muted small">Each employee connects their own Gmail addresses in Mail (one or more). Admins can open any connected mailbox (read only); every visit is recorded below.</div>
        </div>
        <a href="{{ route('admin.mail.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-envelope me-1"></i> My mail</a>
    </div>
    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    <div class="card border-0 shadow-sm rounded-4 mb-3">
        <div class="table-responsive">
            <table class="table table-hover mb-0 align-middle">
                <thead class="table-light"><tr><th>Staff</th><th>Gmail</th><th>Status</th><th>Last checked</th><th class="text-end"></th></tr></thead>
                <tbody>
                @foreach($staff as $s)
                    @php $list = $boxes->get($s->id, collect()); @endphp
                    @forelse($list as $i => $b)
                        <tr>
                            <td>@if($i === 0)<div class="fw-semibold">{{ $s->name }}</div><div class="small text-muted">{{ $s->role }}{{ $list->count() > 1 ? ' · ' . $list->count() . ' mailboxes' : '' }}</div>@endif</td>
                            <td class="small">{{ $b->email }}</td>
                            <td>@if($b->status === 'ok')<span class="badge bg-success">Connected</span>
                                @else<span class="badge bg-danger" title="{{ $b->last_error }}">{{ $b->status === 'login_failed' ? 'Login refused' : 'Problem' }}</span>@endif</td>
                            <td class="small text-muted">{{ $b->last_ok_at?->diffForHumans() ?? '—' }}</td>
                            <td class="text-end text-nowrap">
                                <a href="{{ route('admin.mail.index', ($s->id !== auth()->id() ? ['staff' => $s->id] : []) + ['box' => $b->id]) }}" class="btn btn-outline-primary btn-sm">{{ $s->id !== auth()->id() ? 'Open mailbox' : 'Open' }}</a>
                                <form method="POST" action="{{ route('admin.mail.disconnect') }}" class="d-inline" onsubmit="return confirm('Disconnect {{ $b->email }} of {{ addslashes($s->name) }} from the CRM? The mail stays in Gmail.');">
                                    @csrf<input type="hidden" name="staff" value="{{ $s->id }}"><input type="hidden" name="box" value="{{ $b->id }}"><button class="btn btn-outline-danger btn-sm">Disconnect</button>
                                </form>
                            </td>
                        </tr>
                    @empty
                        <tr>
                            <td><div class="fw-semibold">{{ $s->name }}</div><div class="small text-muted">{{ $s->role }}</div></td>
                            <td class="small">—</td>
                            <td><span class="badge bg-light text-muted border">Not connected</span></td>
                            <td class="small text-muted">—</td>
                            <td></td>
                        </tr>
                    @endforelse
                @endforeach
                </tbody>
            </table>
        </div>
    </div>
    @if($logs->isNotEmpty())
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h6 class="fw-bold mb-2">Admin visits to staff mailboxes</h6>
                <ul class="list-unstyled small mb-0">
                    @foreach($logs as $l)
                        <li class="py-1 border-bottom"><b>{{ $l->viewer ?: 'Staff #' . $l->viewer_id }}</b> {{ $l->action }} of <b>{{ $l->owner ?: 'Staff #' . $l->owner_id }}</b>{{ $l->detail ? " (" . $l->detail . ")" : "" }}
                            <span class="text-muted">· {{ \Carbon\Carbon::parse($l->created_at)->format('d M Y, H:i') }}</span></li>
                    @endforeach
                </ul>
            </div>
        </div>
    @endif
</div>
@endsection
