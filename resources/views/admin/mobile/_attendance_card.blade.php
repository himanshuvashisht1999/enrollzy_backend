{{-- 1 Dec 2026 (owner): punch in / break / punch out from the app. The app (1.2) reads the phone's location and Wi-Fi and
     sends them to the CRM with the phone's token (EzApp.attendance); the CRM decides whether the punch is at the office. --}}
@php
    $att = \App\Http\Controllers\Api\V1\AttendanceAppController::state($me);
@endphp
<div class="card" id="ezAtt" style="text-align:center">
    <div style="display:flex;align-items:center;justify-content:center;gap:8px;margin-bottom:6px">
        @include('admin.mobile._icon', ['i' => 'clock', 's' => 18])
        <b style="font-size:15px">Attendance</b>
    </div>
    <div class="small muted" id="ezAttLine">
        @if($att['punched_in'])
            Punched in at <b style="color:var(--ink)">{{ $att['since'] }}</b>{{ $att['office'] ? ' · ' . $att['office'] : '' }}{{ $att['method'] && $att['method'] !== 'Not checked' ? ' · ' . $att['method'] : '' }}
            @if($att['on_break'])<br><span class="chip c-warn" style="margin-top:6px;display:inline-block">On {{ $att['break_type'] }} break</span>@endif
        @elseif($att['punched_out'])
            You have punched out for today.
        @else
            Not punched in yet.{{ $att['office_check'] && !$att['anywhere'] ? ' Punch in when you reach the office.' : '' }}
        @endif
    </div>
    <div style="display:flex;gap:8px;justify-content:center;flex-wrap:wrap;margin-top:12px">
        @if(!$att['punched_in'] && !$att['punched_out'])
            <button type="button" class="btn" style="background:var(--ok);color:#fff;flex:1;max-width:260px" onclick="ezAtt('in', this)">Punch in</button>
        @elseif($att['punched_in'])
            @if($att['on_break'])
                <button type="button" class="btn btn-ghost" style="flex:1" onclick="ezAtt('break_end', this)">End break</button>
            @else
                <button type="button" class="btn btn-ghost" style="flex:1" onclick="ezAttBreak(this)">Take a break</button>
            @endif
            <button type="button" class="btn" style="background:var(--bad);color:#fff;flex:1" onclick="ezAtt('out', this)">Punch out</button>
        @endif
    </div>
    <p class="small muted" id="ezAttNote" style="margin:8px 0 0;display:none"></p>
</div>

@push('js')
<script>
(function () {
    var me = {{ (int) $me->id }};
    function note(t) { var n = document.getElementById('ezAttNote'); n.textContent = t; n.style.display = t ? 'block' : 'none'; }
    function busy(b, on) { document.querySelectorAll('#ezAtt button').forEach(function (x) { x.disabled = on; }); if (b) b.dataset.t = b.dataset.t || b.textContent; if (b && on) b.textContent = 'Please wait…'; else if (b) b.textContent = b.dataset.t; }
    var current = null;
    window.ezAttendanceDone = function (r) {
        busy(current, false);
        if (typeof r === 'string') { try { r = JSON.parse(r); } catch (e) { r = {ok: false, message: r}; } }
        toast(r.message || (r.ok ? 'Done' : 'Not saved'), r.ok ? 'ok' : 'bad');
        if (r.ok) setTimeout(function () { location.reload(); }, 900); else note(r.message || '');
    };
    window.ezAtt = function (action, b) {
        if (!window.EzApp || typeof EzApp.attendance !== 'function') {
            note(window.EzApp ? 'Update the Enrollzy Calling app to version 1.2 to mark attendance from the phone (CRM > Calling App > Download the app).' : 'Open the Enrollzy Calling app on your phone to mark attendance.');
            return;
        }
        if (action === 'out' && !confirm('Punch out for today?')) return;
        current = b; busy(b, true); note(action === 'in' ? 'Checking your location and Wi-Fi…' : '');
        EzApp.attendance(action, JSON.stringify({crm_admin_id: me, break_for: b && b.dataset.break || ''}));
    };
    window.ezAttBreak = function (b) {
        var t = prompt('Break for? (tea / lunch / other)', 'tea'); if (t === null) return;
        b.dataset.break = (t || 'tea').trim().slice(0, 30); ezAtt('break_start', b);
    };
})();
</script>
@endpush
