{{-- 29 Nov 2026: "Ring on my phone" next to every Call Student / Update Status button (Enrollzy Calling App).
     Shown only to staff with a linked phone. The browser never gets the student's number: the phone does. --}}
@php
    $ringDevice = \App\Support\CallingApp\CallingApp::ready() && auth()->check() ? \App\Support\CallingApp\CallingApp::activeDevice(auth()->id()) : null;
@endphp
@if($ringDevice)
<style>
    .ez-ring-btn { margin-left: 6px; }
    #ezRingToast { position: fixed; right: 18px; bottom: 18px; z-index: 200000; max-width: 340px; display: none; }
</style>
<div id="ezRingToast" class="alert shadow mb-0"></div>
<script>
(function () {
    var RING = @json(route('admin.calling-app.ring')), STATUS = @json(url('admin/calling-app/ring')), CSRF = @json(csrf_token());
    function toast(msg, cls, keep) {
        var t = document.getElementById('ezRingToast');
        t.className = 'alert shadow mb-0 alert-' + cls; t.textContent = msg; t.style.display = 'block';
        clearTimeout(t._h); if (!keep) t._h = setTimeout(function () { t.style.display = 'none'; }, 6000);
    }
    function addButtons(root) {
        (root || document).querySelectorAll('.open-calling-modal, .update-status-btn').forEach(function (b) {
            var id = b.getAttribute('data-id');
            if (!id || b.dataset.ezRing) return;
            b.dataset.ezRing = '1';
            var r = document.createElement('button');
            r.type = 'button'; r.className = 'btn btn-sm btn-success ez-ring-btn'; r.title = 'Your phone dials this student from its SIM';
            r.innerHTML = '<i class="fas fa-mobile-alt me-1"></i> Ring on my phone';
            r.addEventListener('click', function () { ring(id, b, r); });
            b.insertAdjacentElement('afterend', r);
            // 30 Nov 2026: Send details (student's own page by SMS from the phone)
            var sd = document.createElement('a');
            sd.className = 'btn btn-sm btn-outline-warning ez-ring-btn'; sd.target = '_blank'; sd.title = 'SMS the student a page with the course, fees and links you pick';
            sd.href = @json(url('admin/m/share')) + '/' + id; sd.innerHTML = '<i class="fas fa-paper-plane me-1"></i> Send details';
            r.insertAdjacentElement('afterend', sd);
        });
    }
    function ring(id, callBtn, btn) {
        btn.disabled = true;
        fetch(RING, {method: 'POST', headers: {'X-CSRF-TOKEN': CSRF, 'Accept': 'application/json', 'Content-Type': 'application/json'}, body: JSON.stringify({customer_id: id})})
            .then(function (r) { return r.json(); })
            .then(function (d) {
                if (!d.ok) { toast(d.message || 'Could not ring.', 'warning'); btn.disabled = false; return; }
                toast('Ringing on your phone…', 'info', true);
                var tries = 0, h = setInterval(function () {
                    tries++;
                    fetch(STATUS + '/' + d.id, {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (s) {
                        if (s.status === 'picked' || s.status === 'done') {
                            clearInterval(h); btn.disabled = false;
                            toast('Your phone is calling. Save the call status when you finish.', 'success');
                            if (callBtn && !document.querySelector('.modal.show')) callBtn.click(); // open the status form
                        } else if (s.status === 'refused' || s.status === 'expired') {
                            clearInterval(h); btn.disabled = false;
                            toast(s.note || 'The phone did not dial.', 'warning');
                        }
                    });
                    if (tries > 45) { clearInterval(h); btn.disabled = false; toast('No answer from your phone. Is the app open with "Take calls" on?', 'warning'); }
                }, 2000);
            })
            .catch(function () { btn.disabled = false; toast('Could not reach the CRM. Check your internet.', 'danger'); });
    }
    addButtons();
    // lists that load more rows later (see more, filters)
    new MutationObserver(function (m) { m.forEach(function (x) { x.addedNodes.forEach(function (n) { if (n.nodeType === 1) addButtons(n); }); }); })
        .observe(document.body, {childList: true, subtree: true});
})();
</script>
@endif
