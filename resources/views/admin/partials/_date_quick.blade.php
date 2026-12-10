{{-- 2 Dec 2026 (owner): one-click date ranges under a calendar filter: 3 months · This month · This week · Today.
     Use: @include('admin.partials._date_quick', ['from' => 'start_date', 'to' => 'end_date']) right after the two date inputs
     (ids of the inputs). Clicking a word fills both dates and submits their form. "3 months" = today and the 3 months
     before it (the longest range the dashboard allows); weeks start on Monday. --}}
@php $dqId = 'dq' . substr(md5(($from ?? 'start_date') . ($to ?? 'end_date')), 0, 6); @endphp
<div class="ez-date-quick" id="{{ $dqId }}">
    <a href="#" data-r="3m">3 months</a><span>·</span><a href="#" data-r="month">This month</a><span>·</span><a href="#" data-r="week">This week</a><span>·</span><a href="#" data-r="today">Today</a>
</div>
@once
<style>
    .ez-date-quick { display: flex; flex-wrap: wrap; gap: 4px 6px; align-items: center; font-size: 12px; margin-top: 4px; }
    .ez-date-quick a { color: #0f59c7; font-weight: 600; text-decoration: none; cursor: pointer; }
    .ez-date-quick a:hover { text-decoration: underline; }
    .ez-date-quick a.on { color: #0b1f3a; text-decoration: underline; }
    .ez-date-quick span { color: #94a3b8; }
</style>
@endonce
<script>
(function () {
    var box = document.getElementById(@json($dqId)), fromEl = document.getElementById(@json($from ?? 'start_date')), toEl = document.getElementById(@json($to ?? 'end_date'));
    if (!box || !fromEl || !toEl) return;
    function ymd(d) { return d.getFullYear() + '-' + String(d.getMonth() + 1).padStart(2, '0') + '-' + String(d.getDate()).padStart(2, '0'); }
    function range(r) {
        var t = new Date(), s = new Date(t.getFullYear(), t.getMonth(), t.getDate());
        if (r === '3m') { s = new Date(t.getFullYear(), t.getMonth() - 3, t.getDate()); s.setDate(s.getDate() + 1); }
        else if (r === 'month') s = new Date(t.getFullYear(), t.getMonth(), 1);
        else if (r === 'week') { var dow = (t.getDay() + 6) % 7; s = new Date(t.getFullYear(), t.getMonth(), t.getDate() - dow); }
        return [ymd(s), ymd(t)];
    }
    box.querySelectorAll('a[data-r]').forEach(function (a) {
        var v = range(a.dataset.r);
        if (fromEl.value === v[0] && toEl.value === v[1]) a.classList.add('on');
        a.addEventListener('click', function (e) {
            e.preventDefault();
            var v = range(a.dataset.r);
            fromEl.removeAttribute('min'); fromEl.removeAttribute('max'); toEl.removeAttribute('min'); toEl.removeAttribute('max');
            fromEl.value = v[0]; toEl.value = v[1];
            var f = fromEl.form || toEl.form;
            if (f) { if (f.requestSubmit) f.requestSubmit(); else f.submit(); }
        });
    });
})();
</script>
