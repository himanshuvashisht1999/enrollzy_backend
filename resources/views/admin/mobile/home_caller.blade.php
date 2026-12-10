@extends('admin.mobile.layout')
@section('title', 'My day · Enrollzy Calling')

{{-- telecaller home: today's numbers, the one lead to call now, then the queues --}}
@section('content')
@php
    $h = (int) now()->format('G');
    $greet = $h < 12 ? 'Good morning' : ($h < 17 ? 'Good afternoon' : 'Good evening');
    $first = explode(' ', trim($me->name))[0];
    $pct = $target ? min(100, (int) round($today['calls'] * 100 / $target)) : 0;
@endphp
<header class="top">
    <div class="row1">
        <div class="brandmark"><i>E</i> Enrollzy Calling</div>
        <span class="rolepill">Caller</span>
    </div>
    <div class="hello">
        <small>{{ now()->format('l, d M') }}</small>
        <h1>{{ $greet }}, {{ $first }}</h1>
    </div>
</header>

<main class="wrap">
    @if(\App\Support\Attendance\OfficeCheck::ready())@include('admin.mobile._attendance_card')@endif
    @include('admin.mobile._esc_banner')
    {{-- 7 Dec 2026 (owner): the student whose status must be saved before the next call, with one tap to save it --}}
    @php $pendingPrev = \App\Support\CallingApp\CallingApp::pendingPrevious($me); @endphp
    @if($pendingPrev)
        <div class="card" style="border:2px solid #f59e0b;background:#fffbeb">
            <div class="small" style="font-weight:800;color:#b45309">SAVE STATUS FIRST</div>
            <div style="margin:4px 0 10px">You called <b>{{ $pendingPrev['label'] }}</b> and its call status is not saved yet. Save it to ring the next student.</div>
            <a href="{{ route('admin.mobile.status', $pendingPrev['id']) }}" class="btn btn-primary" style="width:100%">Save status of {{ \Illuminate\Support\Str::limit($pendingPrev['name'], 24) }}</a>
        </div>
    @endif
    @php
        // 3 Dec 2026 (owner): one set of numbers. The home cards use the same counts as "Today's report" below (the phone's
        // call log: students and unknown numbers), so nothing on this screen contradicts anything else.
        $rp = \App\Support\Calling\DailyCallReport::ready() ? \App\Support\Calling\DailyCallReport::mine($me) : null;
        $made = $rp ? (int) $rp['total'] : (int) $today['made'];
        $pct = $target > 0 ? (int) round($made * 100 / $target) : 0;
    @endphp
    <div class="card">
        <div style="display:flex;justify-content:space-between;align-items:flex-end">
            <div>
                <div class="small muted" style="font-weight:700">CALLS MADE TODAY</div>
                <div style="font-size:30px;font-weight:800;line-height:1.1">{{ $made }} <span class="muted" style="font-size:16px;font-weight:700">/ {{ $target }}</span></div>
            </div>
            <span class="chip {{ $pct >= 100 ? 'c-ok' : 'c-brand' }}">{{ $pct >= 100 ? 'Target done' : $pct . '% of target' }}</span>
        </div>
        <div class="prog {{ $pct >= 100 ? 'done' : '' }}"><i style="width:{{ max(3, min(100, $pct)) }}%"></i></div>
    </div>

    <div class="kpis">
        <div class="kpi"><div class="ico t-ok">@include('admin.mobile._icon', ['i' => 'check', 's' => 18])</div><b>{{ $rp ? $rp['talked'] : $today['answered'] }}</b><span>Talked calls</span></div>
        <div class="kpi"><div class="ico t-brand">@include('admin.mobile._icon', ['i' => 'clock', 's' => 18])</div><b>{{ \App\Support\CallingApp\MobileData::talk($rp ? (int) $rp['talk_sec'] : (int) $today['talk']) }}</b><span>Talk time</span></div>
        <div class="kpi"><div class="ico t-warn">@include('admin.mobile._icon', ['i' => 'calendar', 's' => 18])</div><b>{{ $lists['counts']['due_today'] + $lists['counts']['overdue'] }}</b><span>Follow-ups due</span></div>
        <div class="kpi"><div class="ico t-bad">@include('admin.mobile._icon', ['i' => 'missed', 's' => 18])</div><b>{{ count($callbacks) }}</b><span>Called you back</span></div>
    </div>

    {{-- 2 Dec 2026 (owner): one-click daily calls report, shown on the report accounts' CRM dashboards (no e-mail) --}}
    @if(\App\Support\Calling\DailyCallReport::submitReady())
        @php $rpRow = \App\Support\Calling\DailyCallReport::mine($me); $rpSub = \App\Support\Calling\DailyCallReport::submission((int) $me->id); @endphp
        <div class="card" style="margin-top:12px">
            <div style="display:flex;justify-content:space-between;align-items:center;margin-bottom:8px">
                <div class="small muted" style="font-weight:700">TODAY'S REPORT</div>
                <span class="chip {{ $rpSub ? 'c-ok' : 'c-warn' }}">{{ $rpSub ? 'Submitted ' . \Carbon\Carbon::parse($rpSub->submitted_at)->format('g:i A') : 'Not submitted' }}</span>
            </div>
            <div style="display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:5px;text-align:center">
                @foreach(\App\Support\Calling\DailyCallReport::COLS as $k => $label)
                    <div style="background:var(--soft);border-radius:10px;padding:6px 2px"><b style="display:block;font-size:15px">{{ \App\Support\Calling\DailyCallReport::cell($k, $rpRow[$k] ?? 0) }}</b><span style="font-size:10px;line-height:1.15;display:block;color:#64748b">{{ $label }}</span></div>
                @endforeach
            </div>
            <form method="POST" action="{{ route('admin.calling.report.submit') }}" style="margin-top:10px" onsubmit="this.querySelector('button').disabled = true;">
                @csrf
                <button class="btn btn-primary" type="submit">{{ $rpSub ? 'Submit again (update)' : "Submit today's report" }}</button>
            </form>
            <details style="margin-top:10px;font-size:13px"><summary style="font-weight:700;cursor:pointer">What these numbers mean</summary>
                <ul style="margin:8px 0 0;padding-left:18px;color:#475569">
                    <li><b>Total calls</b> (= Calls made today, top card): {{ \App\Support\Calling\DailyCallReport::HELP['total'] }}.</li>
                    <li><b>Talked calls</b> (= Talked calls card): {{ \App\Support\Calling\DailyCallReport::HELP['talked'] }}.</li>
                    <li><b>Incoming calls</b>: {{ \App\Support\Calling\DailyCallReport::HELP['incoming'] }}.</li>
                    <li><b>Do not answer</b>: {{ \App\Support\Calling\DailyCallReport::HELP['dna'] }}.</li>
                    <li><b>Total call duration</b> (= Talk time card): {{ \App\Support\Calling\DailyCallReport::HELP['talk_sec'] }}.</li>
                    <li><b>Follow-ups due</b>: students whose next-call date is today or earlier (from saved statuses).</li>
                    <li><b>Called you back</b>: students who called you or asked for a call back and still need a status.</li>
                </ul></details>
        </div>
    @endif

    <form method="GET" action="{{ route('admin.mobile.leads') }}" style="display:flex;gap:8px;margin-top:14px">
        <input type="search" name="q" placeholder="Find a student: name or last digits" enterkeyhint="search"
            style="flex:1;border:1.5px solid var(--line);border-radius:14px;padding:12px 13px;font:inherit;font-size:15px;background:#fff">
        <button class="btn btn-primary" style="width:auto">Search</button>
    </form>

    @if(\App\Support\Calling\LeadPunch::hasRequests($me))
        {{-- 30 Nov 2026: the caller's Punch lead requests: punched today / waiting --}}
        @php
            $pnDone = \Illuminate\Support\Facades\DB::table('lead_punches')->where('requested_by', $me->id)->where('status', 'done')->where('done_at', '>=', now()->startOfDay())->count();
            $pnWait = \Illuminate\Support\Facades\DB::table('lead_punches')->where('requested_by', $me->id)->where('status', 'open')->count();
        @endphp
        <a href="{{ route('admin.mobile.punches') }}" class="card" style="display:flex;align-items:center;gap:12px;margin:14px 0 0;border:1.5px solid {{ $pnDone ? '#bbf7d0' : 'transparent' }}">
            <div class="av" style="background:{{ $pnDone ? 'var(--oksoft)' : '#f3e8ff' }};color:{{ $pnDone ? 'var(--ok)' : '#7c3aed' }}">@include('admin.mobile._icon', ['i' => $pnDone ? 'check' : 'send', 's' => 20])</div>
            <div style="flex:1"><b>{{ $pnDone }} punched today</b><div class="small muted">{{ $pnWait }} waiting with the punch team</div></div>
            @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
        </a>
    @endif

    <div class="sec"><h2>Call next</h2></div>
    @if($next)
        @php
            $isCb = isset($next->missed_at);
            $isNew = !$isCb && in_array($next->type ?? null, ['new', 'reassigned'], true);
            [$lab, $labCls] = $isCb ? ['Called you back', 'c-bad'] : ([
                'new' => ['New lead', 'c-brand'], 'reassigned' => ['Reassigned lead', 'c-brand'],
                'overdue' => ['Overdue follow-up', 'c-bad'], 'due_today' => ['Follow-up today', 'c-warn'],
            ][$next->type ?? ''] ?? ['Next in your queue', 'c-brand']);
        @endphp
        <div class="hero">
            <span class="lab {{ $labCls }}">@include('admin.mobile._icon', ['i' => $isCb ? 'missed' : ($isNew ? 'spark' : 'calendar'), 's' => 14]) {{ $lab }}</span>
            <h3>{{ \App\Support\CallingApp\MobileData::nice($next->name) }}</h3>
            <div class="meta">{{ implode(' · ', array_filter([$next->category ?? null, $next->city ?? null])) ?: 'Enrollzy lead' }}</div>
            @if(!empty($next->status) || !empty($next->comment))
                <div class="note"><b>{{ $next->status }}</b>{{ !empty($next->comment) ? ' — ' . \Illuminate\Support\Str::limit($next->comment, 90) : '' }}</div>
            @endif
            <div class="acts">
                <button type="button" class="btn btn-call" data-id="{{ $next->id }}" data-name="{{ \App\Support\CallingApp\MobileData::nice($next->name) }}" onclick="ezCall(this)">@include('admin.mobile._icon', ['i' => 'phone', 's' => 20]) Call now</button>
                <a href="{{ route('admin.mobile.lead', $next->id) }}" class="btn btn-ghost">Details</a>
            </div>
        </div>
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'check', 's' => 34, 'c' => 'muted'])<b>All caught up</b>No leads waiting right now.</div>
    @endif

    @if($callbacks)
        <div class="sec"><h2>Students who called you</h2></div>
        <div class="list">@foreach(array_slice($callbacks, 0, 5) as $l)@include('admin.mobile._lead_row', ['l' => $l, 'canCall' => true])@endforeach</div>
    @endif

    @php $rest = array_slice($lists['queue'], $next && !isset($next->missed_at) ? 1 : 0, 6); @endphp
    @if($rest)
        <div class="sec"><h2>My queue <span class="muted small">({{ $lists['counts']['queue'] }})</span></h2><a href="{{ route('admin.mobile.leads', ['tab' => 'queue']) }}">See all</a></div>
        <div class="list">@foreach($rest as $l)@include('admin.mobile._lead_row', ['l' => $l, 'canCall' => true])@endforeach</div>
    @endif
    <div class="sub" style="display:flex;gap:8px;margin-top:12px">
        <a class="btn btn-ghost" style="flex:1" href="{{ route('admin.mobile.leads', ['tab' => 'done']) }}">Completed {{ $lists['counts']['done'] }}</a>
        <a class="btn btn-ghost" style="flex:1" href="{{ route('admin.mobile.leads', ['tab' => 'important']) }}">★ Important</a>
    </div>
    <div style="height:10px"></div>
</main>
@endsection
