@extends('admin.mobile.layout')
@section('title', ($role === 'admin' ? 'Overview' : 'Team today') . ' · Enrollzy Calling')

{{-- calling manager / admin home: the team's numbers today, who is doing what, students waiting for a call back --}}
@section('content')
@php
    $connPct = $today['calls'] ? (int) round($today['conn'] * 100 / $today['calls']) : 0;
    $first = explode(' ', trim($me->name))[0];
    $dot = ['calling' => '#16a34a', 'idle' => '#d97706', 'break' => '#0f59c7', 'offline' => '#94a3b8'];
    $stLabel = ['calling' => 'On calls', 'idle' => 'Idle', 'break' => 'On break', 'offline' => 'Offline'];
@endphp
<header class="top">
    <div class="row1">
        <div class="brandmark"><i>E</i> Enrollzy Calling</div>
        <span class="rolepill">{{ $role === 'admin' ? 'Admin' : 'Calling manager' }}</span>
    </div>
    <div class="hello">
        <small>{{ now()->format('l, d M') }} · Hi {{ $first }}</small>
        <h1>{{ $role === 'admin' ? 'Business overview' : 'Your team today' }}</h1>
    </div>
</header>

<main class="wrap">
    @include('admin.mobile._esc_banner')
    @if(\App\Support\Attendance\OfficeCheck::ready())@include('admin.mobile._attendance_card')@endif
    <div class="kpis">
        <div class="kpi"><div class="ico t-brand">@include('admin.mobile._icon', ['i' => 'phone', 's' => 18])</div><b>{{ $today['calls'] }}</b><span>Calls saved today</span></div>
        <div class="kpi"><div class="ico t-ok">@include('admin.mobile._icon', ['i' => 'check', 's' => 18])</div><b>{{ $connPct }}%</b><span>Connected ({{ $today['conn'] }})</span></div>
        <div class="kpi"><div class="ico t-brand">@include('admin.mobile._icon', ['i' => 'clock', 's' => 18])</div><b>{{ \App\Support\CallingApp\MobileData::talk($today['talk']) }}</b><span>Talk time (app)</span></div>
        <div class="kpi"><div class="ico t-bad">@include('admin.mobile._icon', ['i' => 'missed', 's' => 18])</div><b>{{ count($callbacks) }}</b><span>Waiting for call back</span></div>
    </div>

    @php $punchOpen = \App\Support\Calling\LeadPunch::canHandle($me) ? \Illuminate\Support\Facades\DB::table('lead_punches')->where('status', 'open')->count() : null; @endphp
    @if($punchOpen !== null)
        {{-- 30 Nov 2026: Punch lead requests waiting for the punch person --}}
        <a href="{{ route('admin.mobile.punches') }}" class="card" style="display:flex;align-items:center;gap:14px;margin-top:14px;border:1.5px solid {{ $punchOpen ? '#ddd6fe' : 'transparent' }}">
            <div class="av" style="width:48px;height:48px;border-radius:16px;background:#f3e8ff;color:#7c3aed">@include('admin.mobile._icon', ['i' => 'send', 's' => 22])</div>
            <div style="flex:1"><b style="font-size:16px">{{ $punchOpen }} punch request{{ $punchOpen === 1 ? '' : 's' }} waiting</b><div class="small muted">Copy the message, punch, then tap Punched</div></div>
            @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
        </a>
    @endif

    @if($role === 'admin')
        @php
            $ready = collect($team)->where('phone', 'online')->count();
            $linked = collect($team)->where('phone', '!=', 'none')->count();
            $cfg = $appReady ? \App\Support\CallingApp\CallingApp::appConfig() : null;
        @endphp
        <div class="card" style="display:flex;align-items:center;gap:14px;margin-top:14px">
            <div class="av t-ok" style="width:48px;height:48px;border-radius:16px">@include('admin.mobile._icon', ['i' => 'phone', 's' => 22])</div>
            <div style="flex:1">
                <b style="font-size:16px">{{ $ready }} of {{ count($team) }} phones taking calls</b>
                <div class="small muted">{{ $linked }} linked{{ $cfg ? ' · ' . $cfg['sim_daily_limit'] . ' calls per SIM · ' . ($cfg['secure_mode'] ? 'secure mode' : ($cfg['hide_numbers'] ? 'numbers covered' : 'numbers visible')) : '' }}</div>
            </div>
            <a href="{{ route('admin.calling-app.index') }}" class="round" style="background:var(--soft);color:var(--brand)" aria-label="Calling App settings">@include('admin.mobile._icon', ['i' => 'gear', 's' => 20])</a>
        </div>
    @endif

    <div class="sec"><h2>Team</h2><span class="small muted">{{ count($team) }} people</span></div>
    @if($team)
        <div class="list">
            @foreach($team as $p)
                @php
                    $st = $p->live['status'] ?? 'offline';
                    $pct = $p->target ? min(100, (int) round($p->m['calls'] * 100 / $p->target)) : 0;
                @endphp
                <a href="{{ route('admin.mobile.leads', ['staff' => $p->id]) }}" class="item" style="align-items:flex-start">
                    <div class="av" style="position:relative">{{ \App\Support\CallingApp\MobileData::initials($p->name) }}
                        <i style="position:absolute;right:-2px;bottom:-2px;width:12px;height:12px;border-radius:50%;border:2px solid #fff;background:{{ $dot[$st] ?? '#94a3b8' }}"></i>
                    </div>
                    <div class="tx">
                        <div style="display:flex;justify-content:space-between;gap:8px;align-items:center">
                            <b>{{ $p->name }}{!! $p->id === $me->id ? ' <span class="muted small">(you)</span>' : '' !!}</b>
                            <span class="chip {{ $st === 'calling' ? 'c-ok' : ($st === 'idle' ? 'c-warn' : ($st === 'break' ? 'c-brand' : 'c-grey')) }}" style="display:inline-flex">{{ $stLabel[$st] ?? 'Offline' }}</span>
                        </div>
                        <span>{{ $p->m['calls'] }} calls · {{ $p->m['conn'] }} connected · {{ \App\Support\CallingApp\MobileData::talk($p->talk) }} talk</span>
                        <div class="prog {{ $pct >= 100 ? 'done' : '' }}" style="height:7px;margin-top:8px"><i style="width:{{ max(3, $pct) }}%"></i></div>
                        <span style="margin-top:7px;display:flex;gap:6px;flex-wrap:wrap">
                            @if($p->q['overdue'])<em class="chip c-bad" style="font-style:normal">{{ $p->q['overdue'] }} overdue</em>@endif
                            @if($p->q['today'])<em class="chip c-warn" style="font-style:normal">{{ $p->q['today'] }} due today</em>@endif
                            @if($p->q['fresh'])<em class="chip c-brand" style="font-style:normal">{{ $p->q['fresh'] }} new</em>@endif
                            <em class="chip {{ $p->phone === 'online' ? 'c-ok' : 'c-grey' }}" style="font-style:normal">Phone {{ $p->phone === 'online' ? 'ready' : ($p->phone === 'none' ? 'not linked' : 'offline') }}</em>
                        </span>
                    </div>
                </a>
            @endforeach
        </div>
    @else
        <div class="card empty"><b>No team members yet</b>People under you in the calling team show here.</div>
    @endif

    @if($callbacks)
        <div class="sec"><h2>Students waiting for a call back</h2></div>
        <div class="list">@foreach($callbacks as $l)@include('admin.mobile._lead_row', ['l' => $l, 'canCall' => $role !== 'admin'])@endforeach</div>
    @endif

    @if(!empty($recent) && $recent->count())
        <div class="sec"><h2>Latest calls</h2><a href="{{ route('admin.mobile.calls') }}">All calls</a></div>
        <div class="list">
            @foreach($recent as $c)
                @include('admin.mobile._call_row', ['c' => $c, 'showStaff' => true])
            @endforeach
        </div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection
