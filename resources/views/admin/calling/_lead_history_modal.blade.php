{{-- 3 Dec 2026 (owner): "View status" on dashboard lists (important leads): a popup with the student's latest status and
     full calling history, from the calling form's own endpoint (CallingController::customerHistory, same access rules).
     Use: a button with class ez-view-status and data-id="{customer id}". --}}
<div class="modal fade" id="ezHistModal" tabindex="-1" aria-hidden="true">
    <div class="modal-dialog modal-lg modal-dialog-scrollable">
        <div class="modal-content">
            <div class="modal-header">
                <h5 class="modal-title" id="ezHistTitle">Status and calling history</h5>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <div id="ezHistHead"></div>
                <div id="ezHistBody" class="mt-3"></div>
            </div>
            <div class="modal-footer">
                <a href="#" id="ezHistStatus" class="btn btn-sm btn-success" target="_blank" rel="noopener">Update status</a>
                <a href="#" id="ezHistEsc" class="btn btn-sm btn-outline-danger" target="_blank" rel="noopener">Escalation history</a>
                <a href="#" id="ezHistCall" class="btn btn-sm btn-outline-primary">Open in calling dashboard</a>
                <button type="button" class="btn btn-sm btn-light" data-bs-dismiss="modal">Close</button>
            </div>
        </div>
    </div>
</div>
<style>
    #ezHistModal .timeline-item { position: relative; padding-left: 22px; margin-bottom: 12px; }
    #ezHistModal .timeline-dot { position: absolute; left: 0; top: 6px; width: 11px; height: 11px; border-radius: 50%; background: #0f59c7; box-shadow: 0 0 0 3px #e6efff; }
    #ezHistModal .timeline-card { border: 1px solid #e3e7ec; border-radius: 10px; padding: 10px 12px; background: #fff; }
</style>
<script>
(function () {
    var HIST = @json(url('admin/students-crm/calling-dashboard/customer-history')), STATUS = @json(url('admin/m/status')),
        DASH = @json(route('admin.students-crm.calling-dashboard.index')), ESC = @json(route('admin.calling.escalations.index'));
    document.addEventListener('click', function (e) {
        var b = e.target.closest('.ez-view-status'); if (!b) return;
        e.preventDefault();
        var id = b.getAttribute('data-id'), m = document.getElementById('ezHistModal');
        document.getElementById('ezHistTitle').textContent = (b.getAttribute('data-name') || 'Student') + ' · status and calling history';
        document.getElementById('ezHistHead').innerHTML = '';
        document.getElementById('ezHistBody').innerHTML = '<div class="text-muted small">Loading…</div>';
        document.getElementById('ezHistStatus').href = STATUS + '/' + id;
        // 3 Dec 2026 (owner): this student's escalation history (open + closed, all dates)
        document.getElementById('ezHistEsc').href = ESC + '?tab=history&from=2024-01-01&q=' + encodeURIComponent(id);
        document.getElementById('ezHistCall').href = DASH + '?filter_name=' + encodeURIComponent(id) + '&staff_id=all&start_date=' + new Date(Date.now() - 89 * 864e5).toISOString().slice(0, 10) + '&end_date=' + new Date().toISOString().slice(0, 10);
        bootstrap.Modal.getOrCreateInstance(m).show();
        fetch(HIST + '/' + id, { headers: { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' }, credentials: 'same-origin' })
            .then(function (r) { if (!r.ok) throw r.status; return r.json(); })
            .then(function (d) {
                // the endpoint's own HTML (built server-side with escaped values)
                document.getElementById('ezHistHead').innerHTML = d.headerHtml || '';
                document.getElementById('ezHistBody').innerHTML = d.html || '<div class="text-muted">No calls saved yet.</div>';
            })
            .catch(function (s) {
                document.getElementById('ezHistBody').innerHTML = '<div class="text-danger small">' + (s === 403 ? 'This student is not in your list.' : 'Could not load the history. Try again.') + '</div>';
            });
    });
})();
</script>
