@extends('admin.layouts.master')

@php
    $titles = ['telecalling' => 'Telecalling dashboard', 'work' => 'Work management dashboard', 'hr' => 'HR dashboard'];
    $subs = ['telecalling' => 'Calls, connects, follow-ups and admissions of the calling team, and who is calling right now.',
        'work' => 'Open, overdue and finished tasks, who has not reported their open tasks today, and projects.',
        'hr' => 'Who is in, late or on leave today, hours and breaks, this month per person, and leave requests.'];
    $tone = ['calling' => 'success', 'idle' => 'warning', 'break' => 'info', 'offline' => 'secondary'];
@endphp

@section('title', $titles[$tab])

@push('css')
<style>
    .sd-head { background: linear-gradient(120deg, #0d6efd 0%, #3bc0c3 100%); color: #fff; border-radius: 18px; padding: 20px 24px; margin-bottom: 18px; }
    .sd-head h4 { margin: 0; font-weight: 700; }
    .sd-range { display: inline-flex; background: rgba(255,255,255,.18); border-radius: 999px; padding: 3px; gap: 2px; }
    .sd-range a { color: #fff; text-decoration: none; padding: 5px 12px; border-radius: 999px; font-size: .8rem; font-weight: 600; }
    .sd-range a.on { background: #fff; color: #0d6efd; }
    .sd-tiles { display: grid; grid-template-columns: repeat(4, 1fr); gap: 12px; }
    .sd-tile { display: flex; gap: 12px; align-items: center; background: #fff; border: 1px solid #edf0f3; border-radius: 14px; padding: 14px 16px; text-decoration: none; color: inherit; }
    a.sd-tile:hover { box-shadow: 0 6px 18px rgba(0,0,0,.06); }
    .sd-ic { width: 42px; height: 42px; border-radius: 12px; display: flex; align-items: center; justify-content: center; flex: none; }
    .sd-val { font-size: 1.4rem; font-weight: 700; line-height: 1.1; }
    .sd-lbl { font-size: .8rem; color: #6c757d; }
    .sd-sub { font-size: .72rem; color: #98a2b3; }
    .sd-card { background: #fff; border: 1px solid #edf0f3; border-radius: 16px; padding: 16px 18px; margin-top: 16px; }
    .sd-card h6 { font-weight: 700; margin: 0 0 12px; }
    .sd-grid { display: grid; grid-template-columns: 2fr 1fr; gap: 16px; }
    .sd-grid > .sd-card { margin-top: 16px; }
    .sd-table { width: 100%; font-size: .85rem; }
    .sd-table th { font-size: .72rem; text-transform: uppercase; letter-spacing: .04em; color: #6c757d; font-weight: 700; padding: 8px 6px; border-bottom: 1px solid #edf0f3; white-space: nowrap; }
    .sd-table td { padding: 9px 6px; border-bottom: 1px solid #f3f4f6; vertical-align: middle; }
    .sd-table tr:last-child td { border-bottom: 0; }
    .sd-num { text-align: right; font-variant-numeric: tabular-nums; }
    .sd-muted { color: #98a2b3; font-size: .76rem; }
    .sd-bar { height: 8px; background: #eef2f7; border-radius: 99px; overflow: hidden; }
    .sd-bar > span { display: block; height: 100%; background: #0d6efd; border-radius: 99px; }
    .sd-list { list-style: none; margin: 0; padding: 0; }
    .sd-list li { display: flex; justify-content: space-between; gap: 10px; padding: 8px 0; border-bottom: 1px solid #f3f4f6; font-size: .86rem; }
    .sd-list li:last-child { border-bottom: 0; }
    .sd-wrap { overflow-x: auto; }
    @media (max-width: 1199px) { .sd-grid { grid-template-columns: 1fr; } }
    @media (max-width: 991px) { .sd-tiles { grid-template-columns: repeat(2, 1fr); } }
    @media (max-width: 576px) { .sd-tile { flex-direction: column; text-align: center; } .sd-head { text-align: center; } }
</style>
@endpush

@section('content')
<div class="container-fluid">
    @include('admin.dashboard._tabs')

    <div class="sd-head d-flex flex-wrap justify-content-between align-items-center gap-3">
        <div>
            <h4>{{ $titles[$tab] }}</h4>
            <div class="small opacity-75">{{ $subs[$tab] }} · {{ now()->format('l, d F Y, g:i A') }}</div>
        </div>
        @if($tab !== 'hr')
            <div class="sd-range">
                @foreach(\App\Support\Dashboard\StaffDashboards::RANGES as $k => $label)
                    <a href="{{ route('admin.dashboard.staff', [$tab, 'range' => $k]) }}" class="{{ $range === $k ? 'on' : '' }}">{{ $label }}</a>
                @endforeach
            </div>
        @endif
    </div>

    <div class="sd-tiles">
        @foreach($d['kpis'] as $k)
            @php $tag = !empty($k['url']) ? 'a' : 'div'; @endphp
            <{{ $tag }} class="sd-tile" @if(!empty($k['url'])) href="{{ $k['url'] }}" @endif>
                <div class="sd-ic bg-{{ $k['tone'] }}-subtle text-{{ $k['tone'] }}"><i class="fas {{ $k['icon'] }}"></i></div>
                <div>
                    <div class="sd-val">{{ $k['value'] }}</div>
                    <div class="sd-lbl">{{ $k['label'] }}</div>
                    @if(!empty($k['sub']))<div class="sd-sub">{{ $k['sub'] }}</div>@endif
                </div>
            </{{ $tag }}>
        @endforeach
    </div>

    {{-- ================================================================ TELECALLING --}}
    @if($tab === 'telecalling')
        <div class="sd-grid">
            <div class="sd-card">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-2">
                    <h6 class="mb-0"><i class="fas fa-headset me-2 text-primary"></i>Calling team ({{ $d['people'] }})</h6>
                    <div class="d-flex gap-2 flex-wrap small">
                        @foreach($d['state'] as $s => $n)<span class="badge rounded-pill bg-{{ $tone[$s] }}-subtle text-{{ $tone[$s] }}">{{ ucfirst($s) }}: {{ $n }}</span>@endforeach
                        @if($d['monitorUrl'])<a href="{{ $d['monitorUrl'] }}" class="text-decoration-none">Live monitor <i class="fas fa-arrow-right"></i></a>@endif
                    </div>
                </div>
                <div class="sd-wrap">
                    <table class="sd-table">
                        <thead><tr><th>Caller</th><th>Now</th><th>In at</th><th class="sd-num">Calls</th><th class="sd-num">Connected</th><th class="sd-num">Follow-ups</th><th class="sd-num">Apps</th><th class="sd-num">Admissions</th><th class="sd-num" title="Follow-ups overdue / due today / leads not called">Queue</th></tr></thead>
                        <tbody>
                        @forelse($d['rows'] as $r)
                            <tr>
                                <td><div class="fw-semibold">{{ $r['name'] }}</div><div class="sd-muted">{{ $r['role'] }}</div></td>
                                <td><span class="badge rounded-pill bg-{{ $tone[$r['status']] ?? 'secondary' }}-subtle text-{{ $tone[$r['status']] ?? 'secondary' }}">{{ $r['status_label'] }}</span>
                                    @if($r['last'])<div class="sd-muted">Last: {{ $r['last']['lead'] }} · {{ $r['last']['status'] }}</div>@endif</td>
                                <td>{{ $r['in'] ?? '—' }} @if($r['late'])<span class="badge bg-danger-subtle text-danger">Late</span>@endif</td>
                                <td class="sd-num fw-bold">{{ $r['calls'] }}</td>
                                <td class="sd-num">{{ $r['conn'] }} <span class="sd-muted">{{ $r['pct'] }}%</span></td>
                                <td class="sd-num">{{ $r['fups'] }}</td>
                                <td class="sd-num">{{ $r['apps'] }}</td>
                                <td class="sd-num">{{ $r['adm'] }}</td>
                                <td class="sd-num"><span class="{{ $r['overdue'] ? 'text-danger fw-bold' : '' }}">{{ $r['overdue'] }}</span> / {{ $r['due'] }} / {{ $r['fresh'] }}</td>
                            </tr>
                        @empty
                            <tr><td colspan="9" class="text-center text-muted py-4">No calling team members yet.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            <div class="sd-card">
                <h6><i class="fas fa-chart-pie me-2 text-primary"></i>Call results</h6>
                @php $tot = max(1, array_sum(array_column($d['disposition'], 1))); @endphp
                @forelse($d['disposition'] as [$label, $n])
                    <div class="mb-2">
                        <div class="d-flex justify-content-between small"><span>{{ $label }}</span><span class="fw-semibold">{{ $n }} <span class="sd-muted">{{ round($n * 100 / $tot) }}%</span></span></div>
                        <div class="sd-bar"><span style="width: {{ round($n * 100 / $tot) }}%"></span></div>
                    </div>
                @empty
                    <div class="text-muted small">No calls in this period.</div>
                @endforelse
                @if($d['performanceUrl'])<div class="mt-3 small"><a href="{{ $d['performanceUrl'] }}" class="text-decoration-none">Team performance <i class="fas fa-arrow-right"></i></a></div>@endif
            </div>
        </div>
    @endif

    {{-- ================================================================ WORK --}}
    @if($tab === 'work')
        <div class="sd-grid">
            <div class="sd-card">
                <h6><i class="fas fa-users me-2 text-primary"></i>Tasks by person</h6>
                <div class="sd-wrap">
                    <table class="sd-table">
                        <thead><tr><th>Staff</th><th class="sd-num">Open</th><th class="sd-num">Overdue</th><th class="sd-num">Due today</th><th class="sd-num">Done ({{ strtolower(\App\Support\Dashboard\StaffDashboards::RANGES[$range]) }})</th><th>Reported today</th></tr></thead>
                        <tbody>
                        @forelse($d['people'] as $p)
                            <tr>
                                <td><div class="fw-semibold">{{ $p['name'] }}</div><div class="sd-muted">{{ $p['role'] }}</div></td>
                                <td class="sd-num fw-bold">{{ $p['open'] }}</td>
                                <td class="sd-num {{ $p['overdue'] ? 'text-danger fw-bold' : '' }}">{{ $p['overdue'] }}</td>
                                <td class="sd-num">{{ $p['due'] }}</td>
                                <td class="sd-num">{{ $p['done'] }}</td>
                                <td>
                                    @if(!$p['toReport'])<span class="sd-muted">No open tasks</span>
                                    @elseif($p['reported'] >= $p['toReport'])<span class="badge bg-success-subtle text-success">All {{ $p['toReport'] }} reported</span>
                                    @else<span class="badge bg-danger-subtle text-danger">{{ $p['reported'] }} of {{ $p['toReport'] }}</span>@endif
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="6" class="text-center text-muted py-4">No tasks yet.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            <div>
                <div class="sd-card">
                    <h6><i class="fas fa-layer-group me-2 text-primary"></i>Open tasks by status</h6>
                    @php $tot = max(1, array_sum(array_column($d['status'], 1))); @endphp
                    @forelse($d['status'] as [$label, $n])
                        <div class="mb-2"><div class="d-flex justify-content-between small"><span>{{ $label }}</span><span class="fw-semibold">{{ $n }}</span></div>
                            <div class="sd-bar"><span style="width: {{ round($n * 100 / $tot) }}%"></span></div></div>
                    @empty
                        <div class="text-muted small">No open tasks.</div>
                    @endforelse
                </div>
                <div class="sd-card">
                    <h6><i class="fas fa-diagram-project me-2 text-primary"></i>Projects</h6>
                    @forelse($d['projects'] as $p)
                        <div class="mb-3">
                            <div class="d-flex justify-content-between small gap-2">
                                @if($p['url'])<a href="{{ $p['url'] }}" class="fw-semibold text-decoration-none">{{ $p['name'] }}</a>@else<span class="fw-semibold">{{ $p['name'] }}</span>@endif
                                <span>{{ $p['pct'] }}%</span>
                            </div>
                            <div class="sd-bar"><span style="width: {{ $p['pct'] }}%"></span></div>
                            <div class="sd-muted">{{ $p['n'] }} tasks @if($p['end'])· due {{ $p['end'] }}@endif</div>
                        </div>
                    @empty
                        <div class="text-muted small">No active projects.</div>
                    @endforelse
                </div>
            </div>
        </div>
        <div class="sd-card">
            <h6><i class="fas fa-hourglass-end me-2 text-danger"></i>Overdue tasks</h6>
            <div class="sd-wrap">
                <table class="sd-table">
                    <thead><tr><th>Task</th><th>With</th><th>Status</th><th>Due</th><th class="sd-num">Days late</th></tr></thead>
                    <tbody>
                    @forelse($d['overdue'] as $t)
                        <tr>
                            <td>@if($t['url'])<a href="{{ $t['url'] }}" class="fw-semibold text-decoration-none">{{ $t['title'] }}</a>@else{{ $t['title'] }}@endif</td>
                            <td>{{ $t['who'] }}</td><td>{{ $t['status'] }}</td><td>{{ $t['due'] }}</td><td class="sd-num text-danger fw-bold">{{ $t['late'] }}</td>
                        </tr>
                    @empty
                        <tr><td colspan="5" class="text-center text-muted py-4">Nothing is overdue.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    @endif

    {{-- ================================================================ HR --}}
    @if($tab === 'hr')
        <div class="sd-grid">
            <div class="sd-card">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-2">
                    <h6 class="mb-0"><i class="fas fa-user-clock me-2 text-primary"></i>Today @if($d['holiday'])<span class="badge bg-info-subtle text-info ms-1">{{ $d['holiday'] }}</span>@endif</h6>
                    @if($d['attendanceUrl'])<a href="{{ $d['attendanceUrl'] }}" class="small text-decoration-none">Attendance <i class="fas fa-arrow-right"></i></a>@endif
                </div>
                <div class="sd-wrap">
                    <table class="sd-table">
                        <thead><tr><th>Staff</th><th>Status</th><th>In</th><th>Out</th><th>From</th><th class="sd-num">Worked</th><th>Breaks</th></tr></thead>
                        <tbody>
                        @forelse($d['rows'] as $r)
                            <tr>
                                <td><div class="fw-semibold">{{ $r['name'] }}</div><div class="sd-muted">{{ $r['role'] }}</div></td>
                                <td><span class="badge rounded-pill bg-{{ $r['status'][1] }}-subtle text-{{ $r['status'][1] === 'dark' ? 'dark' : $r['status'][1] }}">{{ $r['status'][0] }}</span></td>
                                <td>{{ $r['in'] ?? '—' }} @if($r['late'])<span class="badge bg-danger-subtle text-danger">Late</span>@endif</td>
                                <td>{{ $r['out'] ?? '—' }}</td>
                                <td>{{ $r['from'] ? ucfirst($r['from']) : '—' }}</td>
                                <td class="sd-num">{{ $r['in'] ? $r['hours'] : '—' }}</td>
                                <td>{{ $r['breaks'] }}</td>
                            </tr>
                        @empty
                            <tr><td colspan="7" class="text-center text-muted py-4">No staff yet.</td></tr>
                        @endforelse
                        </tbody>
                    </table>
                </div>
            </div>
            <div>
                <div class="sd-card">
                    <div class="d-flex justify-content-between align-items-center mb-2"><h6 class="mb-0"><i class="fas fa-envelope-open-text me-2 text-danger"></i>Leave requests waiting</h6>
                        @if($d['leavesUrl'])<a href="{{ $d['leavesUrl'] }}" class="small text-decoration-none">Leaves <i class="fas fa-arrow-right"></i></a>@endif</div>
                    <ul class="sd-list">
                        @forelse($d['leaves'] as $l)
                            <li><div><div class="fw-semibold">{{ $l['name'] }}</div><div class="sd-muted">{{ $l['what'] }}</div></div><div class="text-end small">{{ $l['dates'] }}<div class="sd-muted">{{ $l['days'] }} day{{ $l['days'] > 1 ? 's' : '' }}</div></div></li>
                        @empty
                            <li class="text-muted">No requests waiting.</li>
                        @endforelse
                    </ul>
                </div>
                <div class="sd-card">
                    <h6><i class="fas fa-plane-departure me-2 text-primary"></i>Leave in the next 2 weeks</h6>
                    <ul class="sd-list">
                        @forelse($d['upcomingLeave'] as $l)<li><span>{{ $l['name'] }}</span><span class="small">{{ $l['dates'] }}</span></li>
                        @empty<li class="text-muted">No leave booked.</li>@endforelse
                    </ul>
                </div>
                <div class="sd-card">
                    <h6><i class="fas fa-calendar-day me-2 text-primary"></i>Coming holidays</h6>
                    <ul class="sd-list">
                        @forelse($d['holidays'] as $h)<li><span>{{ $h['name'] }}</span><span class="small">{{ $h['date'] }}</span></li>
                        @empty<li class="text-muted">No holidays declared.</li>@endforelse
                    </ul>
                </div>
            </div>
        </div>
        <div class="sd-card">
            <h6><i class="fas fa-calendar-alt me-2 text-primary"></i>{{ now()->format('F') }} so far</h6>
            <div class="sd-wrap">
                <table class="sd-table">
                    <thead><tr><th>Staff</th><th class="sd-num">Days present</th><th class="sd-num">Late</th><th class="sd-num">On leave</th><th class="sd-num">Absent</th></tr></thead>
                    <tbody>
                    @forelse($d['month'] as $m)
                        <tr><td class="fw-semibold">{{ $m['name'] }}</td><td class="sd-num">{{ $m['present'] }}</td><td class="sd-num {{ $m['late'] ? 'text-warning fw-bold' : '' }}">{{ $m['late'] }}</td>
                            <td class="sd-num">{{ $m['leave'] }}</td><td class="sd-num {{ $m['absent'] ? 'text-danger fw-bold' : '' }}">{{ $m['absent'] }}</td></tr>
                    @empty
                        <tr><td colspan="5" class="text-center text-muted py-4">No attendance this month.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    @endif
</div>
@endsection
