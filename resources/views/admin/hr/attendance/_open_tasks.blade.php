{{-- 10 Dec 2026 (owner): no punch-out while open tasks are unreported. While punched in, the Punch Out buttons (and camera
     punch-out) show "Kindly report your open task(s)" with links to those tasks instead of punching out. The server checks the
     same rule (App\Support\Attendance\Punch::unreportedTasks), so the calling app and any other route are covered too. --}}
@php
    $punchOpenTasks = !empty($attendance) && auth()->check() ? \App\Support\Attendance\Punch::unreportedTasks((int) auth()->id()) : [];
@endphp
@push('js')
<script>
(function () {
    window.punchOpenTasks = @json($punchOpenTasks);
    var esc = function (s) { return String(s).replace(/[&<>"']/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); };
    window.showOpenTasks = function (list) {
        list = list || window.punchOpenTasks || [];
        if (!list.length) return false;
        var rows = list.map(function (t) {
            var name = esc(t.title) + ' <span style="color:#6b7280;font-size:12px">(' + esc(t.status) + ')</span>';
            return '<li style="margin:6px 0">' + (t.url ? '<a href="' + esc(t.url) + '" target="_blank">' + name + '</a>' : name) + '</li>';
        }).join('');
        var html = '<div style="text-align:left">You have <b>' + list.length + '</b> open task' + (list.length > 1 ? 's' : '') +
            ' without today\'s report. Add an update on each (a comment, time entry or status change), then punch out.' +
            '<ul style="margin:10px 0 0 18px;padding:0">' + rows + '</ul></div>';
        if (window.Swal) Swal.fire({icon: 'warning', title: 'Kindly report your open task' + (list.length > 1 ? 's' : ''), html: html, confirmButtonText: 'OK'});
        else alert('Kindly report your open task(s) before punching out.');
        return true;
    };
    // Punch Out buttons: show the notice instead of opening the punch-out window
    document.addEventListener('click', function (e) {
        var b = e.target.closest('[data-bs-target="#logoutDaymodal"], [data-bs-target="#cameraModal"][onclick*="check_out"], #logoutBtn');
        if (!b || !(window.punchOpenTasks || []).length) return;
        e.preventDefault(); e.stopPropagation(); e.stopImmediatePropagation();
        window.showOpenTasks();
    }, true);
    // the server's answer (if the list changed since the page loaded)
    if (window.jQuery) jQuery(document).ajaxSuccess(function (ev, xhr, opt) {
        var r = xhr.responseJSON;
        if (opt.url && opt.url.indexOf('/clock/check-out') !== -1 && r && r.open_tasks && r.open_tasks.length) {
            window.punchOpenTasks = r.open_tasks;
            if (window.toastr && toastr.clear) setTimeout(function () { toastr.clear(); }, 0);
            window.showOpenTasks(r.open_tasks);
        }
    });
})();
</script>
@endpush
