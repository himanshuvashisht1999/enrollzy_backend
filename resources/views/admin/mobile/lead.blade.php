@extends('admin.mobile.layout')
@section('title', \App\Support\CallingApp\MobileData::nice($lead->name) . ' · Enrollzy Calling')

{{-- one student: who, owner, and everything that happened (status saves + phone calls) on one timeline --}}
@section('content')
@php
    $phone = \App\Support\CallingApp\CallingApp::numberOf($lead->id);
    $shownPhone = $hideNumbers ? ($phone ? substr($phone, 0, 2) . 'XXXXX' . substr($phone, -3) : 'No number') : ($phone ?: 'No valid number');
    $canCall = $owner && ((int) $owner->id === (int) $me->id || \App\Support\Leads\LeadAccess::isTop($me));
    $events = collect();
    foreach ($history as $h) $events->push(['at' => \Carbon\Carbon::parse($h->created_at), 'kind' => 'status', 'h' => $h]);
    foreach ($calls as $c) $events->push(['at' => $c->started_at, 'kind' => 'call', 'c' => $c]);
    // 30 Nov 2026: details pages sent to this student, with what they did
    $shares = \App\Support\CallingApp\Shares::forLead($lead->id);
    foreach ($shares as $sh) $events->push(['at' => $sh->created_at, 'kind' => 'share', 's' => $sh]);
    $canShare = \App\Support\CallingApp\Shares::ready() && \App\Support\CallingApp\Shares::canShare($me, $lead->id);
    $events = $events->sortByDesc('at')->take(20);
@endphp
<header class="top slim">
    <div class="backbar">
        <a href="javascript:history.length > 1 ? history.back() : location.href='{{ route('admin.mobile.leads') }}'" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
        <h1>Student</h1>
    </div>
</header>

<main class="wrap">
    <div class="card" style="text-align:center;padding-top:22px">
        <div class="av" style="width:64px;height:64px;border-radius:22px;font-size:22px;margin:0 auto">{{ \App\Support\CallingApp\MobileData::initials($lead->name) }}</div>
        <h2 style="font-size:21px;font-weight:800;margin-top:10px">{{ \App\Support\CallingApp\MobileData::nice($lead->name) }}</h2>
        <div class="muted" style="font-family:ui-monospace,monospace;letter-spacing:.5px">{{ $shownPhone }}</div>
        <div style="display:flex;gap:6px;justify-content:center;flex-wrap:wrap;margin-top:10px">
            @if($lead->category)<span class="chip c-brand">{{ $lead->category }}</span>@endif
            @if($quality)<span class="chip {{ stripos($quality, 'hot') !== false ? 'c-bad' : (stripos($quality, 'warm') !== false ? 'c-warn' : 'c-grey') }}">{{ $quality }}</span>@endif
            @if($lead->city)<span class="chip c-grey">{{ $lead->city }}</span>@endif
            @if($isImportant)<span class="chip c-warn">★ Important</span>@endif
        </div>
        <div class="small muted" style="margin-top:10px">Owner: <b style="color:var(--ink)">{{ $owner->name ?? 'Not assigned' }}</b> · Called {{ $attempts }}× today</div>
        <div class="acts" style="display:flex;gap:10px;margin-top:16px">
            @if($canCall && $phone)
                <button type="button" class="btn btn-call" data-id="{{ $lead->id }}" data-name="{{ \App\Support\CallingApp\MobileData::nice($lead->name) }}" onclick="ezCall(this)">@include('admin.mobile._icon', ['i' => 'phone', 's' => 20]) Call</button>
            @endif
            <a href="{{ route('admin.mobile.status', $lead->id) }}" class="btn btn-ghost" style="flex:1">Save status</a>
        </div>
        @if($canShare)
        <div style="margin-top:10px">
            <a href="{{ route('admin.mobile.share', $lead->id) }}" class="btn btn-ghost" style="width:100%;background:#fff4e0;color:#b45309">@include('admin.mobile._icon', ['i' => 'arrowup', 's' => 18]) Send details (SMS with course page)</a>
        </div>
        @endif
        <div style="margin-top:10px">@include('admin.mobile._reference_sheet', ['refFor' => $lead->id])</div>
    </div>

    @php
        // 30 Nov 2026: student references - who referred this student, and the references this student gave
        $refBy = \App\Support\Calling\LeadReferences::referredBy($lead->id);
        $refGiven = \App\Support\Calling\LeadReferences::givenBy($lead->id);
    @endphp
    @if($refBy->count())
        <div class="card" style="background:#ecfdf5;border:1px solid #a7f3d0">
            @foreach($refBy as $rb)
                <div class="small"><b>Referred by @if($rb->referrer_id)<a href="{{ route('admin.mobile.lead', $rb->referrer_id) }}" style="color:#047857;text-decoration:underline">{{ \App\Support\CallingApp\MobileData::nice($rb->referrer_name) ?: 'Lead #' . $rb->referrer_id }}</a>@else{{ \App\Support\CallingApp\MobileData::nice($rb->referrer_name) }}@endif</b> · {{ \Carbon\Carbon::parse($rb->created_at)->format('d M') }} · saved by {{ $rb->staff_name }}</div>
                @if($rb->course_interest || $rb->grad_course || $rb->grad_college)
                    <div class="small muted">{{ collect([$rb->course_interest ? 'Wants ' . $rb->course_interest : null, $rb->grad_course || $rb->grad_college ? 'Graduation: ' . trim($rb->grad_course . ($rb->grad_college ? ' - ' . $rb->grad_college : '')) : null])->filter()->implode(' · ') }}</div>
                @endif
            @endforeach
        </div>
    @endif
    @if($refGiven->count())
        <div class="sec"><h2>References given ({{ $refGiven->count() }})</h2></div>
        <div class="list">
            @foreach($refGiven as $rg)
                @php [$rl, $rk] = \App\Support\Calling\LeadReferences::commissionLabel($rg); @endphp
                @if($rg->customer_id)<a href="{{ route('admin.mobile.lead', $rg->customer_id) }}" class="item">@else<div class="item">@endif
                    <div class="av" style="background:#ecfdf5;color:#047857">@include('admin.mobile._icon', ['i' => 'team', 's' => 18])</div>
                    <div class="tx"><b>{{ $rg->name }}</b>
                        <span>{{ $rg->last_status ?: 'Not called yet' }} · {{ \Carbon\Carbon::parse($rg->created_at)->format('d M') }}{{ $rg->was_existing ? ' · already in CRM' : '' }}</span>
                    </div>
                    <em class="chip c-{{ $rk === 'grey' ? 'grey' : $rk }}" style="font-style:normal">{{ $rl }}</em>
                @if($rg->customer_id)</a>@else</div>@endif
            @endforeach
        </div>
    @endif

    @if($punches->count())
        {{-- 30 Nov 2026: Punch lead requests for this student (no message here: it holds the number) --}}
        <div class="sec"><h2>Punch requests</h2></div>
        <div class="list">
            @foreach($punches as $p)
                <div class="item">
                    <div class="av" style="background:#f3e8ff;color:#7c3aed">@include('admin.mobile._icon', ['i' => 'send', 's' => 18])</div>
                    <div class="tx"><b>Punch at {{ $p->university }}</b>
                        <span>{{ $p->by_name }} → {{ $p->to_name ?? 'team' }} · {{ \Carbon\Carbon::parse($p->created_at)->format('d M, g:i A') }}</span>
                        @if($p->done_note)<span>{{ $p->done_note }}</span>@endif
                    </div>
                    <em class="chip {{ $p->status === 'done' ? 'c-ok' : 'c-warn' }}" style="font-style:normal">{{ $p->status === 'done' ? 'Punched' : 'Waiting' }}</em>
                </div>
            @endforeach
        </div>
    @endif

    <div class="sec"><h2>Timeline</h2></div>
    @if($events->count())
        <div class="list">
            @foreach($events as $e)
                @if($e['kind'] === 'share')
                    @php
                        $sh = $e['s']; $st = $sh->smsState();
                        $ev = $sh->events->groupBy('type');
                        $bits = array_filter([
                            $sh->opened_count ? 'Opened ' . $sh->opened_count . '×' . ($sh->last_opened_at ? ' (last ' . $sh->last_opened_at->format('d M, g:i A') . ')' : '') : 'Not opened yet',
                            isset($ev['callback']) ? 'asked for a call back' : null,
                            isset($ev['whatsapp']) ? 'tapped WhatsApp' : null,
                            isset($ev['course']) || isset($ev['university']) || isset($ev['link']) ? 'looked at the course' : null,
                        ]);
                    @endphp
                    <div class="item" style="align-items:flex-start" data-share="{{ $sh->id }}" data-state="{{ $st }}">
                        <div class="av" style="background:#fff4e0;color:#b45309">@include('admin.mobile._icon', ['i' => 'arrowup', 's' => 18])</div>
                        <div class="tx">
                            <b>Details sent{{ $sh->staff ? ' by ' . $sh->staff->name : '' }}</b>
                            <span>{{ $e['at']->format('d M, g:i A') }} · {{ count($sh->items['courses'] ?? []) }} course(s){{ count($sh->items['scholarships'] ?? []) ? ' · ' . count($sh->items['scholarships']) . ' scholarship(s)' : '' }}</span>
                            <span style="margin-top:4px;white-space:normal">
                                <em class="chip sms-chip {{ $st === 'sent' ? 'c-ok' : ($st === 'failed' ? 'c-bad' : ($st === 'sending' ? 'c-warn' : 'c-grey')) }}" style="font-style:normal">{{ ['sent' => 'SMS sent', 'sending' => 'Sending from phone…', 'failed' => 'SMS not sent', 'link' => 'Link only'][$st] }}</em>
                                <em class="chip {{ $sh->opened_count ? 'c-brand' : 'c-grey' }}" style="font-style:normal">{{ implode(' · ', $bits) }}</em>
                            </span>
                            @if($st === 'failed' && ($sh->request->note ?? null))<span style="white-space:normal;color:var(--bad)">{{ $sh->request->note }}</span>@endif
                        </div>
                    </div>
                @elseif($e['kind'] === 'call')
                    @include('admin.mobile._call_row', ['c' => $e['c'], 'showStaff' => true, 'inLead' => true])
                @else
                    @php $h = $e['h']; @endphp
                    <div class="item" style="align-items:flex-start">
                        <div class="av t-warn">@include('admin.mobile._icon', ['i' => 'list', 's' => 18])</div>
                        <div class="tx">
                            <b>{{ $h->status }}</b>
                            <span>{{ $e['at']->format('d M, g:i A') }}{{ $h->staff ? ' · ' . $h->staff : '' }}{{ $h->action ? ' · ' . $h->action : '' }}</span>
                            @if($h->comment)<span style="white-space:normal;color:#334155;margin-top:4px">{{ $h->comment }}</span>@endif
                            @if($h->date_required && preg_match('/^\d{4}-\d{2}-\d{2}/', $h->date_required))<span style="margin-top:4px"><em class="chip c-warn" style="font-style:normal">Next call {{ \Carbon\Carbon::parse(substr($h->date_required, 0, 10))->format('d M') }}</em></span>@endif
                        </div>
                    </div>
                @endif
            @endforeach
        </div>
    @else
        <div class="card empty"><b>No calls yet</b>This student hasn't been called.</div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection

@push('js')
<script>
@if(session('shareError')) toast(@json(session('shareError')), 'bad'); @endif
(function () {
    var row = document.querySelector('[data-share][data-state="sending"]');
    if (!row) return;
    var url = @json(url('admin/m/share-status')) + '/' + row.dataset.share, n = 0;
    var h = setInterval(function () {
        if (++n > 40) { clearInterval(h); return; }
        fetch(url, {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (d) {
            if (d.state === 'sending') return;
            clearInterval(h);
            var chip = row.querySelector('.sms-chip');
            chip.className = 'chip sms-chip ' + (d.state === 'sent' ? 'c-ok' : 'c-bad');
            chip.textContent = d.state === 'sent' ? 'SMS sent' : 'SMS not sent';
            toast(d.state === 'sent' ? 'Details SMS sent from your phone' : ('SMS not sent: ' + (d.note || 'phone did not send it')), d.state === 'sent' ? 'ok' : 'bad');
        });
    }, 2000);
})();
</script>
@endpush
