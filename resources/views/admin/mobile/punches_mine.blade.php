@extends('admin.mobile.layout')
@section('title', 'My punch requests · Enrollzy Calling')

{{-- 30 Nov 2026: a caller's own Punch lead requests: waiting or punched (with who punched it and the note) --}}
@section('content')
@php $waiting = $rows->where('status', 'open')->count(); @endphp
<header class="top slim">
    <div class="backbar">
        <a href="{{ route('admin.mobile.more') }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
        <h1>My punch requests</h1>
    </div>
</header>
<main class="wrap">
    <div class="kpis" style="margin-bottom:14px">
        <div class="kpi"><div class="ico t-warn">@include('admin.mobile._icon', ['i' => 'clock', 's' => 18])</div><b>{{ $waiting }}</b><span>Waiting</span></div>
        <div class="kpi"><div class="ico t-ok">@include('admin.mobile._icon', ['i' => 'check', 's' => 18])</div><b>{{ $rows->count() - $waiting }}</b><span>Punched</span></div>
    </div>
    @if($rows->count())
        <div class="list">
            @foreach($rows as $p)
                <a href="{{ route('admin.mobile.lead', $p->customer_id) }}" class="item">
                    <div class="av" style="background:{{ $p->status === 'done' ? 'var(--oksoft)' : '#f3e8ff' }};color:{{ $p->status === 'done' ? 'var(--ok)' : '#7c3aed' }}">@include('admin.mobile._icon', ['i' => $p->status === 'done' ? 'check' : 'send', 's' => 18])</div>
                    <div class="tx">
                        <b>{{ \App\Support\CallingApp\MobileData::nice($p->student) }}</b>
                        <span>Punch at {{ $p->university }} · asked {{ \Carbon\Carbon::parse($p->created_at)->format('d M, g:i A') }}</span>
                        @if($p->status === 'done')
                            <span style="color:var(--ok);font-weight:700">Punched by {{ $p->done_name }} · {{ \Carbon\Carbon::parse($p->done_at)->format('d M, g:i A') }}</span>
                            @if($p->done_note)<span>{{ $p->done_note }}</span>@endif
                        @endif
                    </div>
                    <em class="chip {{ $p->status === 'done' ? 'c-ok' : 'c-warn' }}" style="font-style:normal">{{ $p->status === 'done' ? 'Punched' : 'Waiting' }}</em>
                </a>
            @endforeach
        </div>
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'send', 's' => 34, 'c' => 'muted'])<b>No punch requests yet</b>Use Punch lead on the call status form.</div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection
