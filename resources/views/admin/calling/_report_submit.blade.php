{{-- 2 Dec 2026 (owner): today's calls report, one click submits it to the report accounts' CRM dashboards (no e-mail) --}}
@php
    $rmMe = auth()->user();
    $rmRow = \App\Support\Calling\DailyCallReport::mine($rmMe);
    $rmSub = \App\Support\Calling\DailyCallReport::submission((int) $rmMe->id);
    $rmTo = \App\Support\Calling\DailyCallReport::recipients()->pluck('name')->implode(' & ');
@endphp
<div class="card">
    <div class="hd"><h3>📊 Today's calls report</h3><div class="grow"></div>
        @if($rmSub)<span class="pill st-ok"><span class="dot"></span>Submitted {{ \Carbon\Carbon::parse($rmSub->submitted_at)->format('g:i A') }}</span>@else<span class="pill st-warn"><span class="dot"></span>Not submitted</span>@endif
    </div>
    <div class="bd">
        <div style="display:grid;grid-template-columns:repeat(5,minmax(0,1fr));gap:8px">
            @foreach(\App\Support\Calling\DailyCallReport::COLS as $k => $label)
                <div style="border:1px solid var(--line);border-radius:8px;padding:7px 9px;text-align:center" title="{{ \App\Support\Calling\DailyCallReport::HELP[$k] ?? '' }}">
                    <div class="xs muted">{{ $label }}</div>
                    <div style="font-weight:700;font-size:16px">{{ \App\Support\Calling\DailyCallReport::cell($k, $rmRow[$k] ?? 0) }}</div>
                </div>
            @endforeach
        </div>
        <form method="POST" action="{{ route('admin.calling.report.submit') }}" style="margin-top:10px;text-align:center" onsubmit="this.querySelector('button').disabled = true;">
            @csrf
            <button class="btn pri" type="submit">{{ $rmSub ? 'Submit again (update)' : "Submit today's report" }}</button>
            <div class="xs muted" style="margin-top:4px">Goes to {{ $rmTo ?: 'the report accounts' }} on their CRM dashboard. Numbers are from the Calling App.</div>
        </form>
    </div>
</div>
