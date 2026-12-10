@extends('admin.mobile.layout')
@section('title', 'Send details · Enrollzy Calling')

{{-- 30 Nov 2026: Send details - pick what to share; the student gets one SMS (from the caller's phone) with their own page --}}
@push('css')
<style>
.grp{font-size:12px;font-weight:800;letter-spacing:.5px;color:var(--muted);text-transform:uppercase;margin:4px 2px 8px}
.inp{width:100%;border:1.5px solid var(--line);border-radius:14px;padding:12px 13px;font:inherit;font-size:15px;background:#fff;color:var(--ink)}
.inp:focus{outline:none;border-color:var(--brand)}
.opt{display:flex;align-items:center;gap:12px;padding:12px 14px;border-bottom:1px solid var(--line);cursor:pointer}
.opt:last-child{border-bottom:0}
.opt input{width:22px;height:22px;accent-color:var(--brand);flex:0 0 auto}
.opt .tx{flex:1;min-width:0}
.opt b{display:block;font-size:14.5px}
.opt span{display:block;font-size:12.5px;color:var(--muted)}
.opt em{font-style:normal;font-weight:800;color:var(--ink);font-size:13px;white-space:nowrap}
.picked{display:flex;flex-wrap:wrap;gap:6px;margin:8px 0 2px}
.picked .chip{cursor:pointer}
.smsbox{background:#e9f7ee;border-radius:16px 16px 16px 4px;padding:12px 14px;font-size:14px;color:#14532d}
.pills{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:14px}
.pill{border:1.5px solid var(--line);background:#fff;border-radius:999px;padding:9px 14px;font:inherit;font-size:14px;font-weight:700;color:#334155;cursor:pointer}
.pill.on{background:var(--brand);border-color:var(--brand);color:#fff}
.pill.na{opacity:.45}
.sugg{position:absolute;left:12px;right:12px;top:62px;z-index:30;max-height:300px;overflow:auto;box-shadow:0 10px 30px rgba(13,27,42,.18)}
.sugg button{display:block;width:100%;text-align:left;border:0;border-bottom:1px solid var(--line);background:#fff;padding:12px 14px;font:inherit;font-size:14.5px;color:var(--ink)}
.sugg button small{display:block;color:var(--muted);font-size:12px}
.savebar{position:sticky;bottom:calc(76px + env(safe-area-inset-bottom));padding:10px 0 4px;background:linear-gradient(transparent,var(--bg) 30%)}
</style>
@endpush

@section('content')
<header class="top slim">
    <div class="backbar">
        <a href="{{ route('admin.mobile.lead', $lead->id) }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
        <h1>Send details · {{ \Illuminate\Support\Str::limit(\App\Support\CallingApp\MobileData::nice($lead->name), 18) }}</h1>
    </div>
</header>

<main class="wrap">
    @if(!$canSend)
        <div class="card" style="background:var(--warnsoft);color:#92400e;font-weight:600">{{ $whyNot }}</div>
    @endif
    @if($errors->any())
        <div class="card" style="background:var(--badsoft);color:var(--bad);font-weight:600">{{ $errors->first() }}</div>
    @endif

    <form method="POST" action="{{ route('admin.mobile.share.store', $lead->id) }}" id="sf">
        @csrf
        {{-- 30 Nov 2026 (owner): organisation type -> organisation -> campus -> department -> course(s) -> details --}}
        <input type="hidden" name="org_id" id="org_id">
        <input type="hidden" name="campus_id" id="campus_id">
        <div class="grp">1. Organisation type</div>
        <div class="pills" id="types">
            @foreach($types as $t)
                <button type="button" class="pill {{ ($startOrg ? (int) $startOrg->organisation_type_id === $t['id'] : $t['id'] === 1) ? 'on' : '' }}" data-type="{{ $t['id'] }}">{{ $t['title'] }}</button>
            @endforeach
        </div>

        <div class="grp">2. Organisation</div>
        <div class="card" style="padding:12px;position:relative">
            <input class="inp" id="oq" placeholder="Type to filter, e.g. Chandigarh" autocomplete="off" value="{{ $startOrg->name ?? '' }}">
            <div class="list sugg" id="oList" style="display:none"></div>
        </div>

        {{-- 30 Nov 2026 (owner): no department step; campus and course are searched by typing --}}
        <div id="stCampus" style="display:none">
            <div class="grp">3. Campus</div>
            <div class="card" style="padding:12px;position:relative">
                <input class="inp" id="campq" placeholder="Type to search campus, or leave for all campuses" autocomplete="off">
                <div class="list sugg" id="campList" style="display:none"></div>
            </div>
        </div>

        <div id="stCourse" style="display:none">
            <div class="grp">4. Course <span id="cCount" class="muted"></span></div>
            {{-- 30 Nov 2026 (owner): Online / Regular, Online by default --}}
            <div class="pills" id="modePills" role="radiogroup" style="margin-bottom:8px">
                <button type="button" class="pill on" data-mode="online" role="radio" aria-checked="true">Online <span class="mcount"></span></button>
                <button type="button" class="pill" data-mode="regular" role="radio" aria-checked="false">Regular <span class="mcount"></span></button>
            </div>
            <p class="small muted" id="modeNote" style="display:none;margin:-4px 2px 8px"></p>
            <div class="card" style="padding:12px"><input class="inp" id="cq" placeholder="Type to search course, e.g. MBA" autocomplete="off"></div>
            <div class="list" id="cList" style="margin-bottom:14px;max-height:340px;overflow:auto"></div>
        </div>

        <div id="stDetails" style="display:none">
            <div class="grp">5. Details to share</div>
            <div class="pills" id="detailPills">
                @foreach($details as $k => $label)
                    <label class="pill dpill {{ in_array($k, $defaultDetails, true) ? 'on' : '' }}" data-k="{{ $k }}"><input type="checkbox" name="details[]" value="{{ $k }}" {{ in_array($k, $defaultDetails, true) ? 'checked' : '' }} hidden>{{ $label }}</label>
                @endforeach
            </div>
            <p class="small muted" id="detailNote" style="margin:-6px 2px 14px">Only details the course has are shown to the student.</p>
        </div>

        <div class="grp">Scholarships (optional)</div>
        <div class="card" style="padding:12px"><input class="inp" id="sq" placeholder="Search scholarship" autocomplete="off"><div class="picked" id="sPicked"></div></div>
        <div class="list" id="sList" style="margin-bottom:14px"></div>

        <div class="grp">Brochure or other link (optional)</div>
        <div class="card" style="padding:12px">
            <input class="inp" name="link_title" placeholder="Title, e.g. Fee brochure" value="{{ old('link_title') }}" style="margin-bottom:8px" maxlength="80">
            <input class="inp" name="link_url" placeholder="https://…" value="{{ old('link_url') }}" inputmode="url">
        </div>

        <div class="grp" style="margin-top:14px">Your note on the page (optional)</div>
        <div class="card" style="padding:12px"><textarea class="inp" name="note" rows="2" maxlength="290" placeholder="e.g. As discussed, admission closes 15 Dec.">{{ old('note') }}</textarea></div>

        <div class="grp" style="margin-top:14px">The SMS the student gets</div>
        <div class="card"><div class="smsbox">{{ $sample }}</div>
            <div class="small muted" style="margin-top:8px">Sent from your phone's SIM. You never see the number. The link opens the student's own page with what you picked, plus Chat on WhatsApp and Call me back.</div></div>

        <div class="savebar"><button class="btn btn-primary" type="submit" {{ $canSend ? '' : '' }}>@include('admin.mobile._icon', ['i' => 'arrowup', 's' => 20]) {{ $canSend ? 'Send details' : 'Make the page (SMS needs your phone)' }}</button></div>
    </form>
</main>
@endsection

@push('js')
<script>
(function () {
    var URL_ = @json(route('admin.mobile.share.search'));
    function esc(s) { return String(s || '').replace(/[&<>"]/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;'}[c]; }); }
    function setup(input, list, picked, name, type, max) {
        var t;
        function refreshPicked() {
            var boxes = document.querySelectorAll('input[name="' + name + '[]"]:checked');
            picked.innerHTML = '';
            boxes.forEach(function (b) {
                var c = document.createElement('span'); c.className = 'chip c-brand'; c.textContent = '✓ ' + b.dataset.label + '  ✕';
                c.onclick = function () { b.checked = false; if (!list.contains(b)) b.closest('.keep').remove(); refreshPicked(); };
                picked.appendChild(c);
            });
            if (name === 'courses') document.getElementById('cCount').textContent = boxes.length ? '(' + boxes.length + ' picked)' : '';
        }
        list.addEventListener('change', function (e) {
            var b = e.target; if (b.name !== name + '[]') return;
            if (b.checked && document.querySelectorAll('input[name="' + name + '[]"]:checked').length > max) { b.checked = false; toast('Up to ' + max + ' here.', 'bad'); return; }
            if (b.checked) { // keep picked ones when the list changes
                var keep = document.createElement('div'); keep.className = 'keep'; keep.style.display = 'none';
                var clone = b.cloneNode(true); clone.checked = true; keep.appendChild(clone); document.getElementById('sf').appendChild(keep);
                b.checked = false; b.disabled = true; b.closest('.opt').style.opacity = .5;
            }
            refreshPicked();
        });
        input.addEventListener('input', function () {
            clearTimeout(t);
            var q = input.value.trim();
            t = setTimeout(function () {
                if (q.length < 2) return;
                fetch(URL_ + '?type=' + type + '&q=' + encodeURIComponent(q), {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (rows) {
                    var chosen = Array.prototype.map.call(document.querySelectorAll('input[name="' + name + '[]"]:checked'), function (b) { return b.value; });
                    list.innerHTML = rows.length ? rows.map(function (r) {
                        var sub = type === 'scholarship' ? (r.amount || '') : esc(r.org) + (r.mode ? ' · ' + esc(r.mode) : '');
                        var right = type === 'scholarship' ? '' : (r.fee ? '<em>' + esc(r.fee) + '</em>' : '');
                        var label = type === 'scholarship' ? r.title : r.title + ' · ' + r.org;
                        var dis = chosen.indexOf(String(r.id)) >= 0 ? ' disabled style="opacity:.5"' : '';
                        return '<label class="opt"><input type="checkbox" name="' + name + '[]" value="' + r.id + '" data-label="' + esc(label) + '"' + dis + '>'
                            + '<div class="tx"><b>' + esc(r.title) + '</b><span>' + sub + '</span></div>' + right + '</label>';
                    }).join('') : '<div class="empty small">Nothing found. Try fewer words.</div>';
                });
            }, 300);
        });
    }
    setup(document.getElementById('sq'), document.getElementById('sList'), document.getElementById('sPicked'), 'scholarships', 'scholarship', 3);

    // ---- 30 Nov 2026: organisation type -> organisation -> campus -> department -> course(s) -> details
    var OPT = @json(route('admin.mobile.share.options'));
    var $ = function (id) { return document.getElementById(id); };
    var orgs = [], type = parseInt((document.querySelector('#types .pill.on') || {dataset: {type: 1}}).dataset.type, 10), org = null, courses = [];
    var start = @json($startOrg ? ['id' => (int) $startOrg->id, 'name' => $startOrg->name] : null);
    var sms = document.querySelector('.smsbox'), smsBase = sms ? sms.textContent : '';
    function get(params) {
        return fetch(OPT + '?' + new URLSearchParams(params).toString(), {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); });
    }
    function show(id, on) { $(id).style.display = on ? '' : 'none'; }
    function resetBelow(level) {
        if (level <= 1) { org = null; $('org_id').value = ''; }
        if (level <= 2) { show('stCampus', false); $('campus_id').value = ''; }
        if (level <= 4) { show('stCourse', false); show('stDetails', false); $('cList').innerHTML = ''; count(); }
        if (sms) sms.textContent = org ? smsBase.replace(' from Enrollzy here', ' from ' + org.name + ' here') : smsBase;
    }
    function loadOrgs() { return get({step: 'orgs', type: type}).then(function (r) { orgs = r; }); }
    function renderOrgs() {
        var q = $('oq').value.trim().toLowerCase(), box = $('oList');
        var list = orgs.filter(function (o) { return !q || (o.name + ' ' + (o.short || '')).toLowerCase().indexOf(q) >= 0; }).slice(0, 60);
        box.innerHTML = list.length ? list.map(function (o) { return '<button type="button" data-id="' + o.id + '">' + esc(o.name) + (o.short ? '<small>' + esc(o.short) + '</small>' : '') + '</button>'; }).join('')
            : '<div class="empty small">No match in this type.</div>';
        box.style.display = '';
    }
    $('types').addEventListener('click', function (e) {
        var b = e.target.closest('.pill'); if (!b) return;
        this.querySelectorAll('.pill').forEach(function (x) { x.classList.toggle('on', x === b); });
        type = parseInt(b.dataset.type, 10); $('oq').value = ''; resetBelow(1);
        loadOrgs().then(function () { $('oq').focus(); renderOrgs(); });
    });
    $('oq').addEventListener('focus', function () { if (orgs.length) renderOrgs(); });
    $('oq').addEventListener('input', function () { resetBelow(1); renderOrgs(); });
    $('oq').addEventListener('blur', function () { setTimeout(function () { $('oList').style.display = 'none'; }, 200); });
    $('oList').addEventListener('click', function (e) {
        var b = e.target.closest('button[data-id]'); if (!b) return;
        var o = orgs.filter(function (x) { return String(x.id) === b.dataset.id; })[0];
        pickOrg({id: o.id, name: o.name});
    });
    function pickOrg(o) {
        resetBelow(1); org = o; $('org_id').value = o.id; $('oq').value = o.name; $('oList').style.display = 'none';
        if (sms) sms.textContent = smsBase.replace(' from Enrollzy here', ' from ' + o.name + ' here');
        $('campq').value = '';
        get({step: 'campuses', org: o.id}).then(function (cs) {
            campuses = cs;
            if (cs.length > 1) show('stCampus', true);
            else if (cs.length === 1) $('campus_id').value = cs[0].id;
            loadCourses();
        });
    }
    // campus: type to search; "All campuses" keeps every campus's courses
    var campuses = [];
    function renderCampuses() {
        var q = $('campq').value.trim().toLowerCase();
        var list = campuses.filter(function (c) { return !q || (c.name + ' ' + (c.city || '')).toLowerCase().indexOf(q) >= 0; });
        $('campList').innerHTML = '<button type="button" data-id="">All campuses</button>' + list.map(function (c) {
            return '<button type="button" data-id="' + c.id + '">' + esc(c.name) + '<small>' + (c.city ? esc(c.city) + ' · ' : '') + c.n + ' courses</small></button>';
        }).join('');
        $('campList').style.display = '';
    }
    $('campq').addEventListener('focus', renderCampuses);
    $('campq').addEventListener('input', renderCampuses);
    $('campq').addEventListener('blur', function () { setTimeout(function () { $('campList').style.display = 'none'; }, 200); });
    $('campList').addEventListener('click', function (e) {
        var b = e.target.closest('button'); if (!b) return;
        var c = campuses.filter(function (x) { return x.id === b.dataset.id; })[0];
        $('campus_id').value = b.dataset.id; $('campq').value = c ? c.name + (c.city ? ' · ' + c.city : '') : '';
        $('campList').style.display = 'none'; resetBelow(4); loadCourses();
    });
    function loadCourses() {
        get({step: 'courses', org: org.id, campus: $('campus_id').value}).then(function (cs) {
            courses = cs; $('cq').value = ''; setMode('online', true); show('stCourse', true);
        });
    }
    // Online / Regular (Online by default; when the organisation has no online course, Regular is shown with a note)
    var mode = 'online';
    function setMode(m, auto) {
        var on = courses.filter(function (c) { return c.online; }).length, reg = courses.length - on;
        $('modeNote').style.display = 'none';
        if (auto && m === 'online' && !on && reg) { m = 'regular'; $('modeNote').textContent = 'No online course here, so regular courses are shown.'; $('modeNote').style.display = ''; }
        mode = m;
        document.querySelectorAll('#modePills .pill').forEach(function (p) {
            var sel = p.dataset.mode === m; p.classList.toggle('on', sel); p.setAttribute('aria-checked', sel ? 'true' : 'false');
            p.querySelector('.mcount').textContent = '(' + (p.dataset.mode === 'online' ? on : reg) + ')';
        });
        renderCourses();
    }
    $('modePills').addEventListener('click', function (e) { var p = e.target.closest('.pill'); if (p) setMode(p.dataset.mode, false); });
    function renderCourses() {
        var q = $('cq').value.trim().toLowerCase(), chosen = picked();
        var list = courses.filter(function (c) {
            if (chosen.indexOf(String(c.id)) >= 0) return true;   // picked ones stay visible
            return (mode === 'online') === !!c.online && (!q || c.title.toLowerCase().indexOf(q) >= 0);
        });
        $('cList').innerHTML = list.length ? list.map(function (c) {
            var sub = [c.mode, c.duration].filter(Boolean).map(esc).join(' · ');
            return '<label class="opt"><input type="checkbox" name="courses[]" value="' + c.id + '"' + (chosen.indexOf(String(c.id)) >= 0 ? ' checked' : '') + '>'
                + '<div class="tx"><b>' + esc(c.title) + '</b><span>' + (sub || '&nbsp;') + '</span></div>' + (c.fee ? '<em>' + esc(c.fee) + '</em>' : '') + '</label>';
        }).join('') : '<div class="empty small">' + ($('cq').value.trim() ? 'No course matches. Try other words.' : 'No ' + mode + ' course here.') + '</div>';
    }
    function picked() { return Array.prototype.map.call(document.querySelectorAll('input[name="courses[]"]:checked'), function (b) { return b.value; }); }
    function count() {
        var ids = picked(); $('cCount').textContent = ids.length ? '(' + ids.length + ' picked)' : '';
        show('stDetails', ids.length > 0);
        // which details the picked courses have
        var has = {};
        courses.filter(function (c) { return ids.indexOf(String(c.id)) >= 0; }).forEach(function (c) { c.has.forEach(function (k) { has[k] = 1; }); });
        document.querySelectorAll('.dpill').forEach(function (p) { p.classList.toggle('na', ids.length > 0 && !has[p.dataset.k]); p.title = has[p.dataset.k] ? '' : 'Not filled for the picked course'; });
    }
    $('cq').addEventListener('input', renderCourses);
    $('cList').addEventListener('change', function (e) {
        if (e.target.name !== 'courses[]') return;
        if (e.target.checked && picked().length > 5) { e.target.checked = false; toast('Up to 5 courses.', 'bad'); return; }
        count();
    });
    $('detailPills').addEventListener('click', function (e) {
        var p = e.target.closest('.dpill'); if (!p) return; e.preventDefault();
        var box = p.querySelector('input'); box.checked = !box.checked; p.classList.toggle('on', box.checked);
    });
    $('sf').addEventListener('submit', function (e) {
        if (!org && !document.querySelectorAll('input[name="scholarships[]"]:checked').length && !document.querySelector('[name=link_url]').value.trim()) {
            e.preventDefault(); toast('Pick the organisation and a course first.', 'bad');
        } else if (org && !picked().length && !document.querySelectorAll('input[name="scholarships[]"]:checked').length && !document.querySelector('[name=link_url]').value.trim()) {
            e.preventDefault(); toast('Pick at least one course.', 'bad');
        }
    });
    loadOrgs().then(function () { if (start) pickOrg(start); });
})();
</script>
@endpush
