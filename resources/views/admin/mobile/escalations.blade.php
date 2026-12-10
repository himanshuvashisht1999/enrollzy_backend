@extends('admin.mobile.layout')
@section('title', 'Escalations · Enrollzy Calling')

{{-- 2 Dec 2026 (owner): escalations as threads on the phone (App\Support\Calling\Escalations) --}}
@section('content')
<header class="top slim">
    <div class="row1">
        <div class="backbar">
            <a href="{{ route('admin.mobile.more') }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
            <h1>Escalations</h1>
        </div>
        <span class="rolepill">{{ $open->count() }} open</span>
    </div>
</header>

<main class="wrap">
    <nav class="seg">
        <a href="{{ route('admin.mobile.escalations') }}" class="{{ $etab === 'open' ? 'on' : '' }}">Open <em>{{ $open->count() }}</em></a>
        <a href="{{ route('admin.mobile.escalations', ['tab' => 'history']) }}" class="{{ $etab === 'history' ? 'on' : '' }}">History</a>
    </nav>

    @if($etab === 'history')
        <form method="GET" class="card" style="margin-bottom:12px">
            <input type="hidden" name="tab" value="history">
            <input type="search" name="q" value="{{ $q }}" class="inp" placeholder="Student name, CRM id or words" style="width:100%;border:1.5px solid var(--line);border-radius:12px;padding:10px 12px;font:inherit;margin-bottom:8px">
            <div style="display:flex;gap:8px;align-items:center">
                <input type="date" name="from" id="m_esc_from" value="{{ $from }}" style="flex:1;border:1.5px solid var(--line);border-radius:12px;padding:9px;font:inherit">
                <span class="muted">→</span>
                <input type="date" name="to" id="m_esc_to" value="{{ $to }}" style="flex:1;border:1.5px solid var(--line);border-radius:12px;padding:9px;font:inherit">
            </div>
            @include('admin.partials._date_quick', ['from' => 'm_esc_from', 'to' => 'm_esc_to'])
            <button class="btn btn-primary" type="submit" style="width:100%;margin-top:10px">Search</button>
        </form>
    @endif

    @php $list = $etab === 'open' ? $open : $history; @endphp
    @if(count($list))
        <div class="list">
            @foreach($list as $e)
                <a href="{{ route('admin.mobile.escalation', $e->id) }}" class="item">
                    <div class="av" style="background:{{ $e->status === 'open' ? '#fff1f2' : '#ecfdf5' }};color:{{ $e->status === 'open' ? '#be123c' : '#047857' }}">@include('admin.mobile._icon', ['i' => $e->status === 'open' ? 'fire' : 'check', 's' => 18])</div>
                    <div class="tx">
                        <b>@if(!empty($unread[$e->id]))<span style="display:inline-block;width:8px;height:8px;border-radius:50%;background:#e11d48;margin-right:5px"></span>@endif{{ \App\Support\CallingApp\MobileData::nice($e->lead) }}</b>
                        <span>{{ $e->raised_by_name ?: 'Caller' }} → {{ $e->team_lead_name ?: 'manager' }} · {{ \Carbon\Carbon::parse($e->last_message_at ?: $e->created_at)->diffForHumans() }}</span>
                        <span>{{ \Illuminate\Support\Str::limit($e->reason, 80) }}</span>
                    </div>
                    <em class="chip {{ $e->status === 'open' ? 'c-warn' : 'c-ok' }}" style="font-style:normal">{{ $e->status === 'open' ? (int) $e->messages . ' 💬' : 'Closed' }}</em>
                </a>
            @endforeach
        </div>
        @if($etab === 'history' && $history->hasMorePages())
            <a href="{{ $history->nextPageUrl() }}" class="btn btn-ghost" style="width:100%;margin-top:12px">Show more</a>
        @endif
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'check', 's' => 34, 'c' => 'muted'])<b>{{ $etab === 'open' ? 'No open escalations' : 'Nothing found' }}</b>{{ $etab === 'open' ? 'Escalate a lead from its Save status page.' : 'Try other words or dates.' }}</div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection
