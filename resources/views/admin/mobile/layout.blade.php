<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#0b4ebd">
<meta name="robots" content="noindex, nofollow">
<title>@yield('title', 'Enrollzy Calling')</title>
{{-- 29 Nov 2026: Calling App CRM screens (Admin\MobileController). Brand: blue #0f59c7 / deep #0b4ebd, accent #ff9e0d, ink #0d1b2a. No outside files. --}}
<style>
:root{--brand:#0f59c7;--deep:#0b4ebd;--soft:#e8f0fd;--accent:#ff9e0d;--ink:#0d1b2a;--muted:#64748b;--line:#e5eaf2;--bg:#f4f7fb;--card:#fff;
--ok:#16a34a;--oksoft:#e7f6ec;--warn:#d97706;--warnsoft:#fff4e0;--bad:#dc2626;--badsoft:#fdecec;--r:18px;--sh:0 4px 18px rgba(13,27,42,.07)}
*{box-sizing:border-box;-webkit-tap-highlight-color:transparent;margin:0;padding:0}
html,body{background:var(--bg)}
body{font-family:system-ui,-apple-system,"Segoe UI",Roboto,"Helvetica Neue",Arial,sans-serif;color:var(--ink);font-size:15px;line-height:1.4;
padding-bottom:calc(76px + env(safe-area-inset-bottom));-webkit-font-smoothing:antialiased}
a{color:inherit;text-decoration:none}
.ic{flex:0 0 auto;vertical-align:middle}
/* top */
.top{background:linear-gradient(135deg,var(--deep),var(--brand) 60%,#1e73e8);color:#fff;padding:calc(14px + env(safe-area-inset-top)) 18px 54px;position:relative}
.top.slim{padding-bottom:18px}
.top .row1{display:flex;align-items:center;justify-content:space-between;gap:10px}
.brandmark{display:flex;align-items:center;gap:8px;font-weight:800;letter-spacing:.3px;font-size:15px}
.brandmark i{width:26px;height:26px;border-radius:8px;background:#fff;color:var(--brand);display:grid;place-items:center;font-style:normal;font-weight:900}
.rolepill{font-size:11px;font-weight:700;background:rgba(255,255,255,.18);border:1px solid rgba(255,255,255,.3);padding:4px 10px;border-radius:999px;text-transform:uppercase;letter-spacing:.6px}
.hello{margin-top:16px}
.hello small{opacity:.85;font-size:13px}
.hello h1{font-size:23px;font-weight:800;margin-top:2px}
.backbar{display:flex;align-items:center;gap:10px}
.backbar a{width:36px;height:36px;border-radius:12px;background:rgba(255,255,255,.16);display:grid;place-items:center}
.backbar h1{font-size:18px;font-weight:800}
/* layout */
.wrap{padding:0 16px;margin-top:-38px;position:relative}
.top.slim + .wrap{margin-top:14px}
.card{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);padding:16px;margin-bottom:14px}
.sec{display:flex;align-items:center;justify-content:space-between;margin:20px 2px 10px}
.sec h2{font-size:16px;font-weight:800}
.sec a{font-size:13px;color:var(--brand);font-weight:700}
.muted{color:var(--muted)}
.small{font-size:12.5px}
/* KPIs */
.kpis{display:grid;grid-template-columns:repeat(2,1fr);gap:10px}
.kpi{background:var(--card);border-radius:16px;box-shadow:var(--sh);padding:14px}
.kpi b{display:block;font-size:24px;font-weight:800;line-height:1.1}
.kpi span{font-size:12px;color:var(--muted);font-weight:600}
.kpi .ico{width:30px;height:30px;border-radius:10px;display:grid;place-items:center;margin-bottom:8px}
.t-brand{background:var(--soft);color:var(--brand)}.t-ok{background:var(--oksoft);color:var(--ok)}.t-warn{background:var(--warnsoft);color:var(--warn)}.t-bad{background:var(--badsoft);color:var(--bad)}
/* progress */
.prog{height:10px;border-radius:999px;background:var(--soft);overflow:hidden;margin-top:10px}
.prog i{display:block;height:100%;border-radius:999px;background:linear-gradient(90deg,var(--brand),#3b8cff)}
.prog.done i{background:linear-gradient(90deg,var(--ok),#34c06a)}
/* next lead hero */
.hero{background:var(--card);border-radius:22px;box-shadow:0 10px 30px rgba(15,89,199,.16);padding:18px;border:1px solid #dbe7fb}
.hero .lab{display:inline-flex;align-items:center;gap:6px;font-size:11.5px;font-weight:800;letter-spacing:.5px;text-transform:uppercase;padding:5px 10px;border-radius:999px}
.hero h3{font-size:22px;font-weight:800;margin:10px 0 2px}
.hero .meta{color:var(--muted);font-size:13.5px}
.hero .note{background:var(--bg);border-radius:12px;padding:10px 12px;margin-top:12px;font-size:13.5px;color:#334155}
.hero .acts{display:flex;gap:10px;margin-top:16px}
/* buttons */
.btn{display:inline-flex;align-items:center;justify-content:center;gap:8px;border:0;border-radius:14px;font-weight:800;font-size:15px;padding:13px 16px;cursor:pointer;font-family:inherit}
.btn-call{background:var(--ok);color:#fff;flex:1;box-shadow:0 6px 16px rgba(22,163,74,.3)}
.btn-call:active{transform:scale(.98)}
.btn-ghost{background:var(--soft);color:var(--brand)}
.btn-primary{background:var(--brand);color:#fff;width:100%;box-shadow:0 6px 16px rgba(15,89,199,.28)}
.btn[disabled]{opacity:.55}
.round{width:44px;height:44px;border-radius:50%;background:var(--oksoft);color:var(--ok);display:grid;place-items:center;border:0;flex:0 0 auto}
/* lists */
.list{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);overflow:hidden}
.item{display:flex;align-items:center;gap:12px;padding:13px 14px;border-bottom:1px solid var(--line)}
.item:last-child{border-bottom:0}
.av{width:42px;height:42px;border-radius:14px;display:grid;place-items:center;font-weight:800;font-size:14px;flex:0 0 auto;background:var(--soft);color:var(--brand)}
.item .tx{flex:1;min-width:0}
.item .tx b{display:block;font-size:15px;white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.item .tx span{display:block;font-size:12.5px;color:var(--muted);white-space:nowrap;overflow:hidden;text-overflow:ellipsis}
.chip{display:inline-flex;align-items:center;gap:4px;font-size:11.5px;font-weight:700;padding:3px 9px;border-radius:999px;white-space:nowrap}
.c-brand{background:var(--soft);color:var(--brand)}.c-ok{background:var(--oksoft);color:var(--ok)}.c-warn{background:var(--warnsoft);color:var(--warn)}.c-bad{background:var(--badsoft);color:var(--bad)}.c-grey{background:#eef1f5;color:#475569}
.empty{text-align:center;padding:26px 16px;color:var(--muted)}
.empty b{display:block;color:var(--ink);font-size:16px;margin:8px 0 2px}
/* segmented */
.seg{display:flex;gap:8px;overflow-x:auto;scrollbar-width:none;padding:2px 2px 4px;margin-bottom:12px}
.seg::-webkit-scrollbar{display:none}
.seg a{flex:0 0 auto;padding:9px 14px;border-radius:999px;background:var(--card);box-shadow:var(--sh);font-size:13.5px;font-weight:700;color:#334155;display:inline-flex;gap:6px;align-items:center}
.seg a.on{background:var(--ink);color:#fff}
.seg a em{font-style:normal;font-size:11.5px;padding:1px 7px;border-radius:999px;background:rgba(100,116,139,.15)}
.seg a.on em{background:rgba(255,255,255,.2)}
/* tab bar */
.tabbar{position:fixed;left:0;right:0;bottom:0;background:rgba(255,255,255,.97);backdrop-filter:blur(10px);border-top:1px solid var(--line);
display:grid;grid-template-columns:repeat(4,1fr);padding:6px 6px calc(6px + env(safe-area-inset-bottom));z-index:50}
.tabbar a{display:flex;flex-direction:column;align-items:center;gap:3px;font-size:11px;font-weight:700;color:#94a3b8;padding:6px 0;border-radius:12px}
.tabbar a.on{color:var(--brand)}
.tabbar a.on .ic{background:var(--soft);border-radius:10px;padding:3px;width:30px;height:26px}
/* Calling app 1.7: Dialer tab (back to the call screen during a call) */
.tabbar.five{grid-template-columns:repeat(5,1fr)}
.tabbar a.dial.live{color:#16a34a}
.tabbar a.dial.live .ic{background:#dcfce7;border-radius:10px;padding:3px;width:30px;height:26px;animation:ezpulse 1.2s infinite}
@keyframes ezpulse{50%{transform:scale(1.12)}}
/* toast */
#toast{position:fixed;left:16px;right:16px;bottom:calc(88px + env(safe-area-inset-bottom));background:var(--ink);color:#fff;padding:13px 16px;border-radius:14px;
font-weight:600;font-size:14px;box-shadow:0 10px 30px rgba(0,0,0,.25);transform:translateY(20px);opacity:0;transition:.25s;z-index:300;pointer-events:none}
#toast.show{transform:none;opacity:1}
#toast.bad{background:var(--bad)}#toast.ok{background:var(--ok)}
@media (min-width:600px){body{max-width:560px;margin:0 auto}.tabbar{max-width:560px;margin:0 auto}}
</style>
@stack('css')
</head>
<body>
@if(!empty($oldApp))
    {{-- 30 Nov 2026: the phone's app can't send the details SMS until it is updated (same app, installs over the old one) --}}
    <div style="background:#fff7ed;color:#9a3412;border-bottom:1px solid #fed7aa;padding:10px 16px;font-size:13px;line-height:1.45;text-align:center">
        <b>Update the Calling app</b> (yours is {{ $oldApp }}; version {{ \App\Support\CallingApp\CallingApp::LATEST_APP }} lets you attach files to escalations, keeps the bottom menu visible on every phone, opens the status form after every call, and has attendance and the details SMS).
        In Chrome open <b>crm.enrollzy.com/admin/calling-app</b>, tap <b>Download the app</b> and install it over this one. You stay linked.
    </div>
@endif
@yield('content')

@php
    $tabs = [
        'telecaller' => [['home', 'Home', 'home'], ['leads', 'My leads', 'list'], ['calls', 'Calls', 'clock'], ['more', 'More', 'user']],
        'teamlead' => [['home', 'Team', 'team'], ['leads', 'Leads', 'list'], ['calls', 'Calls', 'clock'], ['more', 'More', 'user']],
        'admin' => [['home', 'Overview', 'chart'], ['leads', 'Leads', 'list'], ['calls', 'Calls', 'clock'], ['more', 'More', 'gear']],
    ][$role] ?? [];
@endphp
<nav class="tabbar">
    @foreach($tabs as [$key, $label, $icon])
        <a href="{{ route('admin.mobile.' . $key) }}" class="{{ $tab === $key ? 'on' : '' }}">@include('admin.mobile._icon', ['i' => $icon, 's' => 22]){{ $label }}</a>
    @endforeach
    <a href="#" class="dial" id="ezDialer" hidden>@include('admin.mobile._icon', ['i' => 'phone', 's' => 22])<span>Dialer</span></a>
</nav>
<div id="toast"></div>
<script>
/* Calling app 1.7+: the Dialer tab opens the call screen during a call ("Back to call"), otherwise the keypad */
(function () {
    var a = document.getElementById('ezDialer');
    if (!a || !window.EzApp || typeof EzApp.openDialer !== 'function') return;
    a.hidden = false;
    a.parentNode.classList.add('five');
    a.addEventListener('click', function (e) { e.preventDefault(); EzApp.openDialer(); });
    function paint() {
        var live = false;
        try { live = typeof EzApp.inCall === 'function' && EzApp.inCall(); } catch (err) { }
        a.classList.toggle('live', live);
        a.querySelector('span').textContent = live ? 'Back to call' : 'Dialer';
    }
    paint();
    setInterval(paint, 1500);
    document.addEventListener('visibilitychange', paint);
})();
</script>

<script>
var EZ = {
    csrf: @json(csrf_token()),
    ring: @json($appReady ? route('admin.calling-app.ring') : ''),
    ringStatus: @json(url('admin/calling-app/ring')),
    statusUrl: @json(url('admin/m/status')),
    inApp: !!window.EzApp
};
function toast(msg, kind) {
    var t = document.getElementById('toast');
    t.textContent = msg; t.className = 'show ' + (kind || '');
    clearTimeout(t._h); t._h = setTimeout(function () { t.className = ''; }, 3500);
}
/* Call: inside the app the phone dials at once; in a phone browser the CRM asks the app (Ring on my phone) */
function ezCall(btn) {
    var id = btn.getAttribute('data-id'), name = btn.getAttribute('data-name') || '';
    if (window.EzApp) { btn.disabled = true; setTimeout(function () { btn.disabled = false; }, 4000); EzApp.call(String(id), name); return; }
    if (!EZ.ring) { toast('The Calling App is not set up yet.', 'bad'); return; }
    btn.disabled = true;
    fetch(EZ.ring, {method: 'POST', headers: {'X-CSRF-TOKEN': EZ.csrf, 'Accept': 'application/json', 'Content-Type': 'application/json'}, body: JSON.stringify({customer_id: id})})
        .then(function (r) { return r.json(); })
        .then(function (d) {
            if (!d.ok) { toast(d.message || 'Could not call.', 'bad'); btn.disabled = false; return; }
            toast('Calling on your phone…');
            var n = 0, h = setInterval(function () {
                n++;
                fetch(EZ.ringStatus + '/' + d.id, {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (s) {
                    if (s.status === 'picked' || s.status === 'done') { clearInterval(h); location.href = EZ.statusUrl + '/' + id + '?after_call=1'; }
                    else if (s.status === 'refused' || s.status === 'expired') { clearInterval(h); btn.disabled = false; toast(s.note || 'The phone did not dial.', 'bad'); }
                });
                if (n > 40) { clearInterval(h); btn.disabled = false; toast('No answer from the phone app. Is "Take calls" on?', 'bad'); }
            }, 1500);
        })
        .catch(function () { btn.disabled = false; toast('No internet.', 'bad'); });
}
/* the app reports problems (limits, permissions) here */
window.ezAppMessage = function (msg, kind) { toast(msg, kind || 'bad'); };
@if(session('ok')) toast(@json(session('ok')), 'ok'); @endif
@if(session('success')) toast(@json(session('success')), 'ok'); @endif
@if(session('error')) toast(@json(session('error')), 'bad'); @endif
@php $ezSaved = mb_substr((string) request('note', ''), 0, 140) ?: 'Status saved'; @endphp
@if(request('saved')) toast(@json($ezSaved), 'ok'); history.replaceState(null, '', location.pathname); @endif
</script>
@stack('js')
</body>
</html>
