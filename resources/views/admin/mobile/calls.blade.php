@extends('admin.mobile.layout')
@section('title', 'Calls · Enrollzy Calling')

@section('content')
@php
    $q = fn ($k, $v) => route('admin.mobile.calls', array_filter(array_merge(['type' => $type, 'day' => $day], [$k => $v])));
    $isSms = $type === 'sms';
    $list = $isSms ? $sms : $calls;
@endphp
<header class="top slim">
    <div class="row1">
        <div class="backbar"><h1>{{ $isSms ? ($many ? 'Team SMS' : 'My SMS') : ($many ? 'Team calls' : 'My calls') }}</h1></div>
        <span class="rolepill">{{ method_exists($list, 'total') ? $list->total() : count($list) }}</span>
    </div>
</header>

<main class="wrap">
    <nav class="seg">
        @foreach(['today' => 'Today', 'yesterday' => 'Yesterday', 'all' => 'All'] as $k => $l)
            <a href="{{ $q('day', $k) }}" class="{{ $day === $k ? 'on' : '' }}">{{ $l }}</a>
        @endforeach
    </nav>
    <nav class="seg">
        @foreach(['' => 'All calls', 'outgoing' => 'Made', 'incoming' => 'Student called', 'missed' => 'Missed', 'sms' => 'SMS'] as $k => $l)
            <a href="{{ $q('type', $k) }}" class="{{ (string) $type === $k ? 'on' : '' }}">{{ $l }}</a>
        @endforeach
    </nav>

    @if($isSms)
        {{-- 30 Nov 2026: SMS history (Send details): sent / sending / not sent, and whether the student opened the page --}}
        @if(count($sms))
            <div class="list">
                @foreach($sms as $m)
                    @php
                        [$st, $cls, $ico] = match ($m->status) {
                            'done' => ['Sent', 'c-ok', 'check'], 'pending', 'picked' => ['Sending…', 'c-warn', 'clock'],
                            default => ['Not sent', 'c-bad', 'missed'],
                        };
                        // no SMS job at all: the phone could not take it (old app, not linked, offline or daily limit)
                        if ($m->status === 'none') $m->note = 'SMS not sent from the phone - link only. Update the Calling app and keep it open.';
                        $isMissed = ($m->kind ?? 'details') === 'missed';
                        $items = json_decode((string) $m->items, true) ?: [];
                        $what = trim(implode(' · ', array_filter([
                            $items['org_name'] ?? null,
                            !empty($items['courses']) ? count($items['courses']) . ' course' . (count($items['courses']) > 1 ? 's' : '') : null,
                            !empty($items['scholarships']) ? count($items['scholarships']) . ' scholarship' . (count($items['scholarships']) > 1 ? 's' : '') : null,
                            !empty($items['links']) ? 'link' : null,
                        ])));
                    @endphp
                    <a href="{{ $m->customer_id ? route('admin.mobile.lead', $m->customer_id) : '#' }}" class="item">
                        <div class="av {{ $m->status === 'done' ? 't-ok' : ($cls === 'c-warn' ? 't-warn' : 't-bad') }}">@include('admin.mobile._icon', ['i' => 'send', 's' => 18])</div>
                        <div class="tx">
                            <b>{{ \App\Support\CallingApp\MobileData::nice($m->student) }}</b>
                            <span>{{ $isMissed ? 'Auto SMS after a missed call' : ($what ?: 'Details page') }} · {{ \Carbon\Carbon::parse($m->created_at)->format($day === 'today' ? 'g:i A' : 'd M, g:i A') }}{{ $many && $m->staff ? ' · ' . $m->staff : '' }}</span>
                            <span>
                                @if($isMissed)<small class="muted">{{ \Illuminate\Support\Str::limit(\App\Support\CallingApp\CallingApp::setting('missed_sms_text'), 70) }}</small>
                                @elseif($m->opened_count)<em class="chip c-brand" style="font-style:normal">Opened {{ $m->opened_count }}×</em>@elseif($m->status === 'done')<em class="chip c-grey" style="font-style:normal">Not opened yet</em>@endif
                                @if($m->status !== 'done' && $m->note) <small class="muted">{{ \Illuminate\Support\Str::limit($m->note, 110) }}</small>@endif
                            </span>
                        </div>
                        <em class="chip {{ $cls }}" style="font-style:normal">{{ $st }}</em>
                    </a>
                @endforeach
            </div>
            @if(method_exists($sms, 'hasMorePages') && $sms->hasMorePages())
                <a href="{{ $sms->nextPageUrl() }}" class="btn btn-ghost" style="width:100%;margin-top:12px">Show more</a>
            @endif
        @else
            <div class="card empty">@include('admin.mobile._icon', ['i' => 'send', 's' => 34, 'c' => 'muted'])<b>No SMS</b>Details sent by SMS show here.</div>
        @endif
    @elseif($calls->count())
        <div class="list">@foreach($calls as $c)@include('admin.mobile._call_row', ['c' => $c, 'showStaff' => $many])@endforeach</div>
        @if($calls->hasMorePages())
            <a href="{{ $calls->nextPageUrl() }}" class="btn btn-ghost" style="width:100%;margin-top:12px">Show more</a>
        @endif
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'clock', 's' => 34, 'c' => 'muted'])<b>No calls</b>Calls made from the app show here.</div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection
