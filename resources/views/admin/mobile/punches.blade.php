@extends('admin.mobile.layout')
@section('title', 'Punch requests · Enrollzy Calling')

{{-- 30 Nov 2026: the punch person's requests (LeadPunch): copy the ready message, then mark punched --}}
@push('css')
<style>
.pmsg{white-space:pre-wrap;background:var(--bg);border-radius:12px;padding:12px;font-size:13.5px;line-height:1.5;margin:10px 0;font-family:inherit}
.pacts{display:grid;grid-template-columns:1fr 1fr;gap:8px}
</style>
@endpush

@section('content')
<header class="top slim">
    <div class="backbar">
        <a href="{{ route('admin.mobile.more') }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
        <h1>Punch requests</h1>
    </div>
</header>
<main class="wrap">
    <nav class="seg">
        <a href="{{ route('admin.mobile.punches') }}" class="{{ $status === 'open' ? 'on' : '' }}">Waiting <em>{{ $openCount }}</em></a>
        <a href="{{ route('admin.mobile.punches', ['status' => 'done']) }}" class="{{ $status === 'done' ? 'on' : '' }}">Punched</a>
    </nav>
    @forelse($rows as $p)
        <div class="card" id="p{{ $p->id }}">
            <div style="display:flex;justify-content:space-between;gap:10px;align-items:flex-start">
                <div><b style="font-size:16px">{{ \App\Support\CallingApp\MobileData::nice($p->student) }}</b>
                    <div class="small muted">Punch at {{ $p->university }} · by {{ $p->caller }} · {{ \Carbon\Carbon::parse($p->created_at)->diffForHumans() }}</div></div>
                <em class="chip {{ $p->status === 'done' ? 'c-ok' : 'c-warn' }}" style="font-style:normal">{{ $p->status === 'done' ? 'Punched' : 'Waiting' }}</em>
            </div>
            <pre class="pmsg">{{ $p->message }}</pre>
            @if($p->status === 'open')
                <div class="pacts">
                    <button type="button" class="btn btn-ghost" onclick="ezCopy(this)" data-text="{{ $p->message }}">Copy message</button>
                    <button type="button" class="btn btn-primary" onclick="ezPunched({{ $p->id }}, this)">@include('admin.mobile._icon', ['i' => 'check', 's' => 18]) Punched</button>
                </div>
            @else
                <div class="small muted">Punched by {{ $p->done_name }} · {{ \Carbon\Carbon::parse($p->done_at)->format('d M, g:i A') }}{{ $p->done_note ? ' · ' . $p->done_note : '' }}</div>
            @endif
        </div>
    @empty
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'check', 's' => 34, 'c' => 'muted'])<b>Nothing waiting</b>New punch requests from callers show here.</div>
    @endforelse
    <div style="height:10px"></div>
</main>
@endsection

@push('js')
<script>
window.ezCopy = function (btn) {
    var t = btn.dataset.text, done = function () { toast('Message copied', 'ok'); };
    if (navigator.clipboard && window.isSecureContext) { navigator.clipboard.writeText(t).then(done, fallback); } else { fallback(); }
    function fallback() { var a = document.createElement('textarea'); a.value = t; document.body.appendChild(a); a.select(); try { document.execCommand('copy'); done(); } catch (e) { toast('Could not copy', 'bad'); } a.remove(); }
};
window.ezPunched = function (id, btn) {
    btn.disabled = true;
    fetch(@json(route('admin.calling-app.punches.done', ['punch' => '__ID__'])).replace('__ID__', id), {method: 'POST', headers: {'X-CSRF-TOKEN': EZ.csrf, 'Accept': 'application/json'}})
        .then(function (r) { return r.json(); })
        .then(function (d) { toast(d.ok ? 'Marked as punched' : 'Already closed', d.ok ? 'ok' : 'bad'); var c = document.getElementById('p' + id); if (c) c.remove(); })
        .catch(function () { btn.disabled = false; toast('No internet. Try again.', 'bad'); });
};
</script>
@endpush
