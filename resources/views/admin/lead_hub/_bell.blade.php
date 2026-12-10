{{-- 28 Nov 2026: new-lead bell (Lead Hub). Asks /admin/lead-hub/pulse every minute; shown only to hub users and callers with leads. --}}
<div class="dropdown me-3" id="lhBell" hidden>
    <button class="btn btn-light btn-sm position-relative rounded-circle" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="New leads" style="width:36px;height:36px">
        <i class="fas fa-bell"></i>
        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" id="lhBellCount" hidden>0</span>
    </button>
    <div class="dropdown-menu dropdown-menu-end p-0 shadow" style="width:320px">
        <div class="px-3 py-2 border-bottom small" id="lhBellHead">New leads</div>
        <div id="lhBellList" class="small" style="max-height:340px;overflow:auto"></div>
        <a href="#" class="d-block text-center small py-2 border-top" id="lhBellAll" hidden>Open Lead Hub</a>
    </div>
</div>
<script>
(function () {
    var url = @json(route('admin.lead-hub.pulse')), KEY = 'lh_seen_max', first = true;
    function esc(s) { var d = document.createElement('div'); d.textContent = s == null ? '' : String(s); return d.innerHTML; }
    function tick() {
        fetch(url, { headers: { 'Accept': 'application/json' }, credentials: 'same-origin', cache: 'no-store' })
            .then(function (r) { return r.ok ? r.json() : null; })
            .then(function (d) {
                if (!d || !d.on) return;
                var box = document.getElementById('lhBell'); box.hidden = false;
                var n = (d.new || 0) + (d.hub_url ? 0 : (d.mine || 0)), c = document.getElementById('lhBellCount');
                c.hidden = !n; c.textContent = n > 99 ? '99+' : n;
                var head = [];
                if (d.hub_url) head.push('<b>' + (d.new || 0) + '</b> not called (7 days)', '<b class="text-danger">' + (d.overdue || 0) + '</b> overdue');
                if (d.mine) head.push('<b>' + d.mine + '</b> of your students enquired again');
                document.getElementById('lhBellHead').innerHTML = head.join(' · ') || 'No new leads';
                document.getElementById('lhBellList').innerHTML = (d.latest || []).map(function (x) {
                    return '<a class="dropdown-item py-2 text-wrap" href="' + esc(x.url) + '"><div class="fw-semibold">' + esc(x.name) + '</div><div class="text-muted">' + esc(x.what) + ' · ' + esc(x.ago) + (x.staff ? ' · ' + esc(x.staff) : '') + (x.called === false ? ' · <b class="text-danger">not called</b>' : '') + '</div></a>';
                }).join('') || '<div class="px-3 py-3 text-muted">Nothing waiting.</div>';
                var all = document.getElementById('lhBellAll'); if (d.hub_url) { all.hidden = false; all.href = d.hub_url; }
                var seen = 0; try { seen = parseInt(localStorage.getItem(KEY) || '0', 10); } catch (e) {}
                if (d.max_id > seen) {
                    if (!first || seen) {
                        // 3 Dec 2026: one notice per new lead (up to 3, then a count)
                        var fresh = (d.latest || []).filter(function (x) { return x.id > seen; });
                        fresh.slice(0, 3).forEach(function (x) {
                            if (window.toastr) toastr.info(esc(x.name) + ' · ' + esc(x.what), 'New lead', { timeOut: 9000, onclick: function () { location.href = x.url; } });
                        });
                        if (fresh.length > 3 && window.toastr) toastr.info('and ' + (fresh.length - 3) + ' more', 'New leads', { timeOut: 9000 });
                    }
                    try { localStorage.setItem(KEY, String(d.max_id)); } catch (e) {}
                }
                first = false;
            }).catch(function () {});
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', tick); else tick();
    setInterval(function () { if (!document.hidden) tick(); }, 60000);
})();
</script>

{{-- 30 Nov 2026: Punch lead bell (App\Support\Calling\LeadPunch): the punch person and admins see open requests;
     callers who asked see when their leads are punched --}}
@if(Route::has('admin.calling-app.punches.pulse') && (\App\Support\Calling\LeadPunch::canHandle(auth()->user()) || \App\Support\Calling\LeadPunch::hasRequests(auth()->user())))
<div class="dropdown me-3" id="pnBell">
    <button class="btn btn-light btn-sm position-relative rounded-circle" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="Punch requests" style="width:36px;height:36px">
        <i class="fas fa-paper-plane" style="color:#7c3aed"></i>
        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill" style="background:#7c3aed" id="pnBellCount" hidden>0</span>
    </button>
    <div class="dropdown-menu dropdown-menu-end p-0 shadow" style="width:320px">
        <div class="px-3 py-2 border-bottom small" id="pnBellHead">Punch requests</div>
        <div id="pnBellList" class="small" style="max-height:340px;overflow:auto"></div>
        <a href="{{ route('admin.calling-app.punches') }}" class="d-block text-center small py-2 border-top">Open punch requests</a>
    </div>
</div>
<script>
(function () {
    var url = @json(route('admin.calling-app.punches.pulse')), KEY = 'pn_seen_max', first = true;
    function esc(s) { var d = document.createElement('div'); d.textContent = s == null ? '' : String(s); return d.innerHTML; }
    function tick() {
        fetch(url, { headers: { 'Accept': 'application/json' }, credentials: 'same-origin', cache: 'no-store' })
            .then(function (r) { return r.ok ? r.json() : null; })
            .then(function (d) {
                if (!d || !d.on) return;
                var mine = d.mode === 'mine', key = mine ? 'pn_seen_done' : KEY;
                var c = document.getElementById('pnBellCount'), n = d.count;
                if (mine) { // badge = punched since the bell was last opened
                    var opened = 0; try { opened = parseInt(localStorage.getItem('pn_opened_done') || '0', 10); } catch (e) {}
                    n = (d.latest || []).filter(function (x) { return x.id > opened; }).length;
                    document.getElementById('pnBell').dataset.max = d.max_id;
                }
                c.hidden = !n; c.textContent = n > 99 ? '99+' : n;
                document.getElementById('pnBellHead').innerHTML = mine
                    ? '<b>' + (d.count || 0) + '</b> of your leads punched (3 days) · <b>' + (d.waiting || 0) + '</b> waiting'
                    : '<b>' + (d.count || 0) + '</b> waiting to be punched';
                document.getElementById('pnBellList').innerHTML = (d.latest || []).map(function (x) {
                    return '<a class="dropdown-item py-2 text-wrap" href="' + esc(d.url) + '"><div class="fw-semibold">' + (mine ? '✓ ' : '') + esc(x.name) + '</div><div class="text-muted">' + esc(x.what) + ' · ' + esc(x.ago) + '</div></a>';
                }).join('') || '<div class="px-3 py-3 text-muted">' + (mine ? 'None punched yet.' : 'Nothing waiting.') + '</div>';
                var seen = 0; try { seen = parseInt(localStorage.getItem(key) || '0', 10); } catch (e) {}
                if (d.max_id > seen) {
                    if (!first || seen) {
                        var x = (d.latest || [])[0];
                        if (window.toastr && x) toastr[mine ? 'success' : 'info'](esc(x.name) + ' · ' + esc(x.what), mine ? 'Lead punched' : 'Punch request', { timeOut: 10000, onclick: function () { location.href = d.url; } });
                    }
                    try { localStorage.setItem(key, String(d.max_id)); } catch (e) {}
                }
                first = false;
            }).catch(function () {});
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', tick); else tick();
    setInterval(function () { if (!document.hidden) tick(); }, 60000);
    // opening the bell clears the "punched" badge
    document.getElementById('pnBell').addEventListener('show.bs.dropdown', function () {
        if (!this.dataset.max) return;
        try { localStorage.setItem('pn_opened_done', this.dataset.max); } catch (e) {}
        document.getElementById('pnBellCount').hidden = true;
    });
})();
</script>
@endif

{{-- 3 Dec 2026 (owner): escalation bell. A new escalation sent to me, or a new comment / call on one I take part in,
     shows here and pops a notice (App\Support\Calling\Escalations::pulse). Opening the thread marks it read. --}}
@if(Route::has('admin.calling.escalations.pulse') && \App\Support\Calling\Escalations::ready())
<div class="dropdown me-3" id="esBell" hidden>
    <button class="btn btn-light btn-sm position-relative rounded-circle" type="button" data-bs-toggle="dropdown" aria-expanded="false" title="Escalations" style="width:36px;height:36px">
        <i class="fas fa-fire" style="color:#be123c"></i>
        <span class="position-absolute top-0 start-100 translate-middle badge rounded-pill bg-danger" id="esBellCount" hidden>0</span>
    </button>
    <div class="dropdown-menu dropdown-menu-end p-0 shadow" style="width:320px">
        <div class="px-3 py-2 border-bottom small" id="esBellHead">Escalations</div>
        <div id="esBellList" class="small" style="max-height:340px;overflow:auto"></div>
        <a href="{{ route('admin.calling.escalations.index') }}" class="d-block text-center small py-2 border-top">Open escalations</a>
    </div>
</div>
<script>
(function () {
    var url = @json(route('admin.calling.escalations.pulse')), KEY = 'es_seen_keys', first = true;
    function esc(s) { var d = document.createElement('div'); d.textContent = s == null ? '' : String(s); return d.innerHTML; }
    function tick() {
        fetch(url, { headers: { 'Accept': 'application/json' }, credentials: 'same-origin', cache: 'no-store' })
            .then(function (r) { return r.ok ? r.json() : null; })
            .then(function (d) {
                if (!d || !d.on) return;
                document.getElementById('esBell').hidden = false;
                var c = document.getElementById('esBellCount'); c.hidden = !d.count; c.textContent = d.count > 99 ? '99+' : d.count;
                document.getElementById('esBellHead').innerHTML = d.count ? '<b>' + d.count + '</b> escalation' + (d.count > 1 ? 's' : '') + ' with something new' : 'Nothing new';
                document.getElementById('esBellList').innerHTML = (d.items || []).map(function (x) {
                    return '<a class="dropdown-item py-2 text-wrap" href="' + esc(x.url) + '"><div class="fw-semibold">' + esc(x.lead) + '</div><div class="text-muted">' + esc(x.what) + ' · ' + esc(x.ago) + '</div></a>';
                }).join('') || '<div class="px-3 py-3 text-muted">You are up to date.</div>';
                // a notice for each new item since this browser last saw it (not on the very first load)
                var seen = []; try { seen = JSON.parse(localStorage.getItem(KEY) || '[]'); } catch (e) {}
                var fresh = (d.items || []).filter(function (x) { return seen.indexOf(x.key) < 0; });
                if (!first || seen.length) fresh.slice(0, 3).forEach(function (x) {
                    if (window.toastr) toastr.warning(esc(x.what), 'Escalation · ' + esc(x.lead), { timeOut: 9000, onclick: function () { location.href = x.url; } });
                });
                try { localStorage.setItem(KEY, JSON.stringify((d.items || []).map(function (x) { return x.key; }).concat(seen).slice(0, 200))); } catch (e) {}
                first = false;
            }).catch(function () {});
    }
    if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', tick); else tick();
    setInterval(function () { if (!document.hidden) tick(); }, 60000);
})();
</script>
@endif
