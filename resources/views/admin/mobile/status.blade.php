@extends('admin.mobile.layout')
@section('title', 'Call status · Enrollzy Calling')

{{-- after a call: one tap for the status, next-call date, remarks, student details, programme of interest (opens on a
     tap), important / escalate, then Save status or Punch lead. Saves through the calling module's own store route
     (CallingController::store), so the laptop's rules apply: escalations, important flag, punch requests. --}}
@push('css')
<style>
.grp{font-size:12px;font-weight:800;letter-spacing:.5px;color:var(--muted);text-transform:uppercase;margin:4px 2px 8px}
.pills{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:14px}
.pill{border:1.5px solid var(--line);background:#fff;border-radius:999px;padding:9px 14px;font:inherit;font-size:14px;font-weight:700;color:#334155;cursor:pointer}
.pill.on{background:var(--brand);border-color:var(--brand);color:#fff;box-shadow:0 4px 12px rgba(15,89,199,.25)}
.pill.ok.on{background:var(--ok);border-color:var(--ok)}
.pill.bad.on{background:#475569;border-color:#475569}
.field{margin-bottom:14px;position:relative}
.field label{display:block;font-size:13px;font-weight:800;margin-bottom:6px}
.field label em{color:var(--bad);font-style:normal}
.field label small{font-weight:600;color:var(--muted)}
.inp{width:100%;border:1.5px solid var(--line);border-radius:14px;padding:12px 13px;font:inherit;font-size:15px;background:#fff;color:var(--ink)}
.inp:focus{outline:none;border-color:var(--brand)}
textarea.inp{min-height:90px;resize:vertical}
.two{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.banner{display:flex;align-items:center;gap:10px;border-radius:16px;padding:12px 14px;margin-bottom:14px;font-weight:700}
.savebar{position:sticky;bottom:calc(76px + env(safe-area-inset-bottom));padding:10px 0 4px;background:linear-gradient(transparent,var(--bg) 30%)}
.savebar .row{display:grid;grid-template-columns:1fr 1fr;gap:10px}
.btn-punch{background:#7c3aed;color:#fff;width:100%;box-shadow:0 6px 16px rgba(124,58,237,.3)}
.hide{display:none}
.more-link{display:flex;align-items:center;justify-content:space-between;width:100%;border:1.5px dashed #c7d6f3;background:var(--soft);color:var(--brand);border-radius:14px;padding:12px 14px;font:inherit;font-weight:800;margin-bottom:14px;cursor:pointer}
.more-link span{font-size:12px;font-weight:700;color:var(--muted)}
.box{border:1.5px solid var(--line);border-radius:16px;padding:14px 14px 2px;margin-bottom:14px;background:#fbfdff}
.sugg{position:absolute;left:0;right:0;top:100%;background:#fff;border:1.5px solid var(--line);border-radius:14px;box-shadow:var(--sh);z-index:30;max-height:240px;overflow:auto;margin-top:4px}
.sugg button{display:block;width:100%;text-align:left;border:0;border-bottom:1px solid var(--line);background:#fff;padding:11px 13px;font:inherit;font-size:14px;color:var(--ink)}
.sugg button:last-child{border-bottom:0}
.flag{display:flex;align-items:center;justify-content:space-between;gap:10px;padding:12px 0;border-top:1px solid var(--line);font-weight:700}
.flag input[type=checkbox]{width:22px;height:22px;flex:0 0 auto}
.flag small{display:block;font-weight:600;color:var(--muted);font-size:12px}
</style>
@endpush

@section('content')
@php
    $conn = $statuses->where('is_connected', 1);
    $notConn = $statuses->where('is_connected', '!=', 1);
    $hasProg = $prog['level'] !== '' || $prog['course'] !== '' || $prog['uni'] !== '';
@endphp
<header class="top slim">
    <div class="backbar">
        <a href="{{ route('admin.mobile.lead', $lead->id) }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
        <h1>{{ \Illuminate\Support\Str::limit(\App\Support\CallingApp\MobileData::nice($lead->name), 24) }}</h1>
    </div>
</header>

<main class="wrap">
    @if($lastCall)
        <div class="banner {{ $lastCall->duration_sec ? 't-ok' : 't-warn' }}">
            @include('admin.mobile._icon', ['i' => $lastCall->duration_sec ? 'check' : 'missed', 's' => 20])
            {{ $lastCall->duration_sec ? 'Call ended · talked ' . $lastCall->durationLabel() : 'Call not answered' }}
            <span class="small" style="margin-left:auto;opacity:.8">{{ $lastCall->started_at->format('g:i A') }}</span>
        </div>
    @elseif($afterCall)
        <div class="banner t-brand">@include('admin.mobile._icon', ['i' => 'phone', 's' => 20]) How did the call go?</div>
    @endif
    @if(!empty($mustSave))
        {{-- 2 Dec 2026: the next student shows only after this call's status is saved --}}
        <div class="banner t-warn">@include('admin.mobile._icon', ['i' => 'clock', 's' => 20])
            <span>@if(!empty($justSaved))<b>Your last status was saved.</b> @endif You also called <b>{{ \App\Support\CallingApp\MobileData::nice($lead->name) }}</b> from the app{{ !empty($mustAt) ? ' at ' . $mustAt->format('g:i A') : '' }}: save that call's status too. The next student shows after you save.</span></div>
    @endif

    @php $stRefBy = \App\Support\Calling\LeadReferences::referredBy($lead->id); @endphp
    @if($stRefBy->count())
        {{-- 3 Dec 2026 (owner): who referred this student, with a link to that student's lead --}}
        <div class="card" style="background:#ecfdf5;border:1px solid #a7f3d0;margin-bottom:12px">
            @foreach($stRefBy as $rb)
                <div class="small">Referred by @if($rb->referrer_id)<a href="{{ route('admin.mobile.lead', $rb->referrer_id) }}" style="color:#047857;font-weight:800;text-decoration:underline">{{ \App\Support\CallingApp\MobileData::nice($rb->referrer_name) ?: 'Lead #' . $rb->referrer_id }}</a>@else<b>{{ \App\Support\CallingApp\MobileData::nice($rb->referrer_name) }}</b>@endif · {{ \Carbon\Carbon::parse($rb->created_at)->format('d M') }}{{ $rb->course_interest ? ' · wants ' . $rb->course_interest : '' }}</div>
            @endforeach
        </div>
    @endif
    {{-- 30 Nov 2026: references the student gives on this call (a sheet: the status form stays as typed) --}}
    <div style="margin-bottom:12px">@include('admin.mobile._reference_sheet', ['refFor' => $lead->id])</div>

    <form id="st" class="card" onsubmit="return saveStatus(event)" autocomplete="off">
        <input type="hidden" name="customer_id" value="{{ $lead->id }}">
        <input type="hidden" name="status_id" id="status_id">
        <input type="hidden" name="punch_lead" id="punch_lead" value="0">

        @if($conn->count())
            <div class="grp">Talked to the student</div>
            <div class="pills">
                @foreach($conn as $s)
                    <button type="button" class="pill ok" data-id="{{ $s->id }}" data-date="{{ $s->date_require }}" data-comment="{{ $s->comment_require }}" data-more="{{ $s->is_more_details }}" data-action="{{ $s->calling_action_id }}">{{ ucwords(strtolower($s->name)) }}</button>
                @endforeach
            </div>
        @endif
        <div class="grp">Didn't connect</div>
        <div class="pills">
            @foreach($notConn as $s)
                <button type="button" class="pill bad" data-id="{{ $s->id }}" data-date="{{ $s->date_require }}" data-comment="{{ $s->comment_require }}" data-more="{{ $s->is_more_details }}" data-action="{{ $s->calling_action_id }}">{{ ucwords(strtolower($s->name)) }}</button>
            @endforeach
        </div>

        <div class="field hide" id="f_date">
            <label>Next call <em>*</em></label>
            <div class="pills" id="quick" style="margin-bottom:8px">
                @foreach(['0' => 'Today', '1' => 'Tomorrow', '2' => 'In 2 days', '7' => 'Next week'] as $d => $l)
                    <button type="button" class="pill" data-days="{{ $d }}">{{ $l }}</button>
                @endforeach
            </div>
            <input type="date" class="inp" name="next_call_date" id="next_call_date" min="{{ now()->toDateString() }}">
        </div>

        <div class="field">
            <label>Conversation remarks &amp; notes <em class="hide" id="c_req">*</em></label>
            <textarea class="inp" name="remark" id="remark" placeholder="What did the student say? Work experience, budget, questions…"></textarea>
        </div>

        <div class="grp" style="margin-top:6px">Student details</div>
        <div class="field">
            <label>Email <small>(optional)</small></label>
            <input class="inp" type="email" name="email" value="{{ $lead->email }}" placeholder="student@example.com" inputmode="email">
        </div>
        <div class="two">
            <div class="field">
                <label>City <small>(optional)</small></label>
                <input class="inp" name="city" value="{{ $lead->city }}" placeholder="City" maxlength="100">
            </div>
            <div class="field">
                <label>D.o.b <small>(optional)</small></label>
                <input class="inp" type="date" name="dob" value="{{ $lead->dob ? substr((string) $lead->dob, 0, 10) : '' }}" max="{{ now()->subYears(10)->toDateString() }}">
            </div>
        </div>

        <button type="button" class="more-link" id="progBtn" aria-expanded="false">
            <b>+ Programme of interest</b>
            <span>{{ $hasProg ? \Illuminate\Support\Str::limit(trim(($prog['course_name'] ?: '') . ($prog['uni_name'] ? ' · ' . $prog['uni_name'] : ''), ' ·'), 34) : 'level, course, university…' }}</span>
        </button>
        <div class="box hide" id="prog">
            <div class="field">
                <label>Program level</label>
                <select class="inp" name="program_level_id" id="program_level_id">
                    <option value="">Select level</option>
                    <option value="Not decided yet" @selected($prog['level'] === 'Not decided yet')>Not decided yet</option>
                    @foreach($levels as $pl)<option value="{{ $pl->id }}" data-school="{{ stripos($pl->title, 'school') !== false ? 1 : 0 }}" @selected($prog['level'] === (string) $pl->id)>{{ $pl->title }}</option>@endforeach
                </select>
            </div>
            <div class="field">
                <label>Interested course</label>
                <input class="inp srch" data-type="course" data-target="course_input" value="{{ $prog['course_name'] }}" placeholder="Type to search, e.g. MBA">
                <input type="hidden" name="course_input" id="course_input" value="{{ $prog['course'] }}">
            </div>
            <div class="field">
                <label>University / institute <small>(punch at)</small></label>
                <input class="inp srch" data-type="university" data-target="university_input" id="uni_text" value="{{ $prog['uni_name'] }}" placeholder="Type to search, e.g. LPU">
                <input type="hidden" name="university_input" id="university_input" value="{{ $prog['uni'] }}">
            </div>
            <div class="two">
                <div class="field">
                    <label>Session</label>
                    <select class="inp" name="session">
                        <option value="">Select</option>
                        @foreach($sessions as $se)<option value="{{ $se->id }}" @selected($prog['session'] === (string) $se->id)>{{ $se->name }}</option>@endforeach
                    </select>
                </div>
                <div class="field" id="f_mode">
                    <label>Program mode</label>
                    <select class="inp" name="course_type">
                        <option value="">Select</option>
                        <option value="Not decided yet" @selected($prog['mode'] === 'Not decided yet')>Not decided yet</option>
                        @foreach($modes as $m)<option value="{{ $m->title }}" @selected(strcasecmp($prog['mode'], $m->title) === 0)>{{ $m->title }}</option>@endforeach
                    </select>
                </div>
                <div class="field hide" id="f_school">
                    <label>School type</label>
                    <select class="inp" name="school_type">
                        <option value="">Select</option>
                        @foreach($schoolTypes as $t)<option value="{{ $t->id }}" @selected($prog['school_type'] === (string) $t->id)>{{ $t->title }}</option>@endforeach
                    </select>
                </div>
            </div>
        </div>

        <div class="field">
            <label>Next action</label>
            <select class="inp" name="action_id" id="action_id">
                <option value="">— None —</option>
                @foreach($actions as $a)<option value="{{ $a->id }}">{{ ucwords(strtolower($a->name)) }}</option>@endforeach
            </select>
        </div>

        @if($qualities->count())
            <div class="field">
                <label>Lead quality</label>
                <div class="pills" id="qual">
                    @foreach($qualities as $q)
                        <button type="button" class="pill {{ (int) $lead->lead_quality_id === (int) $q->id ? 'on' : '' }}" data-id="{{ $q->id }}">{{ $q->name }}</button>
                    @endforeach
                </div>
                <input type="hidden" name="lead_quality_id" id="lead_quality_id" value="{{ $lead->lead_quality_id }}">
            </div>
        @endif

        @if(\App\Support\Calling\Escalations::ready())
            {{-- 3 Dec 2026 (owner): this student's escalation history (every escalation the viewer may see, open and closed) --}}
            @php $ehN = \Illuminate\Support\Facades\DB::table('lead_escalations')->where('customer_id', $lead->id)->count(); @endphp
            <a class="flag" href="{{ route('admin.mobile.escalations', ['tab' => 'history', 'q' => $lead->id, 'from' => '2024-01-01']) }}" style="text-decoration:none;color:inherit">
                <span>Escalation history<small>{{ $ehN ? $ehN . ' escalation' . ($ehN > 1 ? 's' : '') . ' for this student: open and closed, with the full threads' : 'No escalation for this student yet' }}</small></span>
                <span style="font-weight:800;color:var(--brand)">View ›</span></a>
        @endif
        {{-- the laptop form's flags (LeadFlags::afterCall) --}}
        <input type="hidden" name="lead_important" value="0">
        <label class="flag"><span><span style="color:#f59e0b">★</span> Mark as important<small>Shows in Important for you and your team lead</small></span>
            <input type="checkbox" name="lead_important" value="1" @checked($flags['important'])></label>
        @if($flags['escalation'])
            <div class="flag" style="color:var(--bad)"><span>Escalated to {{ $flags['escalation']['to'] }}<small>by {{ $flags['escalation']['by'] }}, {{ $flags['escalation']['at'] }}: {{ $flags['escalation']['reason'] }}</small></span></div>
        @else
            <label class="flag"><span>Escalate to my team lead{{ $manager ? ' (' . $manager . ')' : '' }}<small>When a senior needs to step in</small></span>
                <input type="checkbox" name="lead_escalate" value="1" id="esc"></label>
            <div class="field hide" id="f_esc">
                <textarea class="inp" name="escalation_reason" id="esc_reason" maxlength="500" style="min-height:70px" placeholder="Why? e.g. parent wants to talk to a senior, fee discount asked"></textarea>
            </div>
        @endif

        <div class="savebar">
            <div class="row">
                <button class="btn btn-primary" id="saveBtn" type="submit">@include('admin.mobile._icon', ['i' => 'check', 's' => 20]) Save status</button>
                @if($punchTo)
                    <button class="btn btn-punch" id="punchBtn" type="button" onclick="punchLead()">@include('admin.mobile._icon', ['i' => 'send', 's' => 18]) Punch lead</button>
                @endif
            </div>
        </div>
        <div>
            @if(\App\Support\CallingApp\Shares::ready() && \App\Support\CallingApp\Shares::canShare($me, $lead->id))
                <button class="btn" type="submit" onclick="window.ezThenShare=1" style="width:100%;margin-top:8px;background:#fff4e0;color:#b45309">Save &amp; send details</button>
            @endif
            @if($punchTo)
                <p class="small muted" style="text-align:center;margin-top:6px">Punch lead saves the status and sends the lead to {{ $punchTo->name }} in the CRM.</p>
            @endif
        </div>
    </form>
</main>
@endsection

@push('js')
<script>
(function () {
    var cur = null;
    var $ = function (id) { return document.getElementById(id); };
    function pick(group, btn) { group.querySelectorAll('.pill').forEach(function (b) { b.classList.toggle('on', b === btn); }); }
    function openProg(open) { $('prog').classList.toggle('hide', !open); $('progBtn').setAttribute('aria-expanded', open ? 'true' : 'false'); $('progBtn').querySelector('b').textContent = (open ? '− ' : '+ ') + 'Programme of interest'; }
    $('progBtn').addEventListener('click', function () { openProg($('prog').classList.contains('hide')); });
    document.querySelectorAll('#st .pills').forEach(function (g) {
        if (g.id === 'quick' || g.id === 'qual') return;
        g.addEventListener('click', function (e) {
            var b = e.target.closest('.pill'); if (!b) return;
            document.querySelectorAll('#st .pill.ok, #st .pill.bad').forEach(function (x) { x.classList.toggle('on', x === b); });
            cur = b;
            $('status_id').value = b.dataset.id;
            $('f_date').classList.toggle('hide', b.dataset.date !== 'yes');
            // 4 Dec 2026: a status without a next call date (e.g. Not Interested) drops the date picked for an earlier tap
            if (b.dataset.date !== 'yes') { $('next_call_date').value = ''; document.querySelectorAll('#quick .pill').forEach(function (x) { x.classList.remove('on'); }); }
            $('c_req').classList.toggle('hide', b.dataset.comment !== 'yes');
            if (b.dataset.more === 'yes') openProg(true);
            if (b.dataset.action) $('action_id').value = b.dataset.action;
            if (b.dataset.date === 'yes' && !$('next_call_date').value) {
                var t = new Date(); t.setDate(t.getDate() + (b.classList.contains('bad') ? 0 : 1)); setDate(t);
            }
        });
    });
    function setDate(t) {
        var p = function (n) { return (n < 10 ? '0' : '') + n; };
        $('next_call_date').value = t.getFullYear() + '-' + p(t.getMonth() + 1) + '-' + p(t.getDate());
    }
    $('quick').addEventListener('click', function (e) {
        var b = e.target.closest('.pill'); if (!b) return;
        pick(this, b); var t = new Date(); t.setDate(t.getDate() + parseInt(b.dataset.days, 10)); setDate(t);
    });
    var q = $('qual');
    if (q) q.addEventListener('click', function (e) {
        var b = e.target.closest('.pill'); if (!b) return;
        pick(this, b); $('lead_quality_id').value = b.dataset.id;
    });
    // school level: school type instead of program mode (as on the laptop)
    function lvl() { var o = $('program_level_id').selectedOptions[0]; var sch = o && o.dataset.school === '1'; $('f_school').classList.toggle('hide', !sch); $('f_mode').classList.toggle('hide', sch); }
    $('program_level_id').addEventListener('change', lvl); lvl();
    var esc = $('esc');
    if (esc) esc.addEventListener('change', function () { $('f_esc').classList.toggle('hide', !this.checked); if (this.checked) $('esc_reason').focus(); });

    // course / university search: pick from the list (saved as the CRM record) or keep the typed text
    document.querySelectorAll('.srch').forEach(function (inp) {
        var timer, box = document.createElement('div'); box.className = 'sugg hide'; inp.parentNode.appendChild(box);
        var hidden = $(inp.dataset.target);
        inp.addEventListener('input', function () {
            hidden.value = inp.value.trim();
            clearTimeout(timer);
            if (inp.value.trim().length < 2) { box.classList.add('hide'); return; }
            timer = setTimeout(function () {
                fetch(@json(route('admin.mobile.options')) + '?type=' + inp.dataset.type + '&q=' + encodeURIComponent(inp.value.trim()), {headers: {'Accept': 'application/json'}})
                    .then(function (r) { return r.json(); })
                    .then(function (rows) {
                        box.innerHTML = '';
                        rows.forEach(function (r) {
                            var b = document.createElement('button'); b.type = 'button'; b.textContent = r.name;
                            b.addEventListener('click', function () { inp.value = r.name; hidden.value = r.id; box.classList.add('hide'); });
                            box.appendChild(b);
                        });
                        box.classList.toggle('hide', !rows.length);
                    }).catch(function () {});
            }, 250);
        });
        inp.addEventListener('blur', function () { setTimeout(function () { box.classList.add('hide'); }, 200); });
    });

    window.punchLead = function () {
        if (!$('university_input').value.trim()) {
            openProg(true); $('uni_text').focus();
            toast('Pick the university to punch this lead at.', 'bad'); return;
        }
        $('punch_lead').value = '1';
        if (saveStatus(null) === 'invalid') $('punch_lead').value = '0';
    };
    window.saveStatus = function (e) {
        if (e) e.preventDefault();
        if (!cur) { toast('Tap how the call went first.', 'bad'); return 'invalid'; }
        if (cur.dataset.date === 'yes' && !$('next_call_date').value) { toast('Pick the next call date.', 'bad'); return 'invalid'; }
        if (cur.dataset.comment === 'yes' && !$('remark').value.trim()) { toast('A remark is needed for this status.', 'bad'); return 'invalid'; }
        if (esc && esc.checked && !$('esc_reason').value.trim()) { toast('Write why you are escalating.', 'bad'); $('esc_reason').focus(); return 'invalid'; }
        var btns = document.querySelectorAll('.savebar .btn'); btns.forEach(function (b) { b.disabled = true; });
        var punching = $('punch_lead').value === '1';
        fetch(@json(route('admin.students-crm.calling-module.store')), {method: 'POST', headers: {'X-CSRF-TOKEN': EZ.csrf, 'Accept': 'application/json'}, body: new FormData($('st'))})
            .then(function (r) { return r.json(); })
            .then(function (d) {
                if (d.status == 1) {
                    location.href = window.ezThenShare ? @json(route('admin.mobile.share', $lead->id)) : @json(route('admin.mobile.home')) + '?saved=1&note=' + encodeURIComponent(d.message || '');
                } else {
                    btns.forEach(function (b) { b.disabled = false; }); $('punch_lead').value = '0';
                    toast(d.message || 'Could not save.', 'bad');
                }
            })
            .catch(function () { btns.forEach(function (b) { b.disabled = false; }); $('punch_lead').value = '0'; toast('No internet. Try again.', 'bad'); });
        return false;
    };
})();
</script>
@endpush
