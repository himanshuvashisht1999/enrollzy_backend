@extends('admin.layouts.master')

@section('title', 'Send listing email')

@php
    $o = $t['org']; $c = $t['campus'];
    $ids = array_filter(['o' => $o->id, 'c' => $c?->id]);
    // pre-fill only the listing's own address (never a campus address for the whole organisation)
    $first = old('email', collect($t['emails'])->filter(fn ($w) => in_array($w, ['Admission email', 'Campus email'], true))->keys()->first() ?? '');
@endphp

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold"><i class="fas fa-envelope-open-text text-primary me-2"></i>Send listing email</h4>
        <p class="text-muted mb-0">Tell <b>{{ $t['label'] }}</b> that its page is on Enrollzy, ask them to check every detail, and invite them to claim it (details can be edited only after claiming).</p>
    </div>
    <div class="d-flex gap-2">
        <a href="{{ route('listing-invites.index') }}" class="btn btn-light border">Listing Emails log</a>
        <a href="{{ $c ? route('admin.organisations.campuses.index', $o->id) : route('admin.organisations.index') }}" class="btn btn-light border">Back</a>
    </div>
</div>

<div class="row g-3">
    <div class="col-lg-8">
        <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
            <div class="d-flex flex-wrap gap-3 small mb-2">
                <span class="badge bg-primary-subtle text-primary border">{{ $t['type_title'] }}</span>
                <span class="badge bg-light text-dark border">{{ \App\Support\ListingInvites\Invites::LEVELS[$t['level']] }}</span>
                @if($t['city'])<span class="text-muted"><i class="fas fa-map-marker-alt me-1"></i>{{ $t['city'] }}</span>@endif
                @if($t['website'])<a href="{{ preg_match('~^https?://~i', $t['website']) ? $t['website'] : 'https://' . $t['website'] }}" target="_blank" rel="noopener" class="text-muted"><i class="fas fa-globe me-1"></i>{{ \Illuminate\Support\Str::limit($t['website'], 40) }}</a>@endif
            </div>
            <div class="small">
                @if($t['page'])<div><span class="text-muted">Their page:</span> <a href="{{ $t['page'] }}" target="_blank" rel="noopener">{{ $t['page'] }}</a></div>@endif
                <div><span class="text-muted">Claim link:</span> <a href="{{ $t['claim'] }}" target="_blank" rel="noopener">{{ $t['claim'] }}</a></div>
            </div>
            @if($blockers)
                <div class="alert alert-warning mt-3 mb-0 small"><b>This listing can't get the email now:</b><ul class="mb-0 ps-3">@foreach($blockers as $b)<li>{{ $b }}</li>@endforeach</ul></div>
            @endif
        </div></div>

        <form method="POST" action="{{ route('listing-invites.send', $ids) }}" id="li-form" class="card border-0 shadow-sm rounded-4"><div class="card-body">
            @csrf
            <input type="hidden" name="ai_used" id="li-ai" value="{{ old('ai_used', 0) }}">

            <label class="form-label fw-semibold mb-1">Send to</label>
            <div class="d-flex flex-wrap gap-2 mb-2" id="li-picks">
                @foreach($t['emails'] as $e => $where)
                    <button type="button" class="btn btn-sm btn-light border li-pick" data-email="{{ $e }}">{{ $e }} <span class="text-muted small">· {{ $where }}</span></button>
                @endforeach
            </div>
            <div class="input-group mb-1">
                <input type="email" name="email" id="li-email" class="form-control" value="{{ $first }}" placeholder="Official email address" required maxlength="190">
                <button type="button" class="btn btn-outline-primary" id="li-find" title="Read the official website and suggest the best address"><i class="fas fa-search me-1"></i> Find email on website (AI)</button>
            </div>
            <div id="li-check" class="small mb-2"></div>
            <div id="li-found" class="mb-3" style="display:none"></div>
            @if(!$t['emails'])<p class="small text-muted mb-3">No email is saved for this listing yet. Use <b>Find email on website</b> or type one shown on their official website.</p>@endif

            <label class="form-label fw-semibold mb-1">Subject</label>
            <input type="text" name="subject" id="li-subject" class="form-control mb-3" value="{{ old('subject', $subject) }}" required maxlength="250">

            <div class="d-flex justify-content-between align-items-end mb-1">
                <label class="form-label fw-semibold mb-0">Message</label>
                <div class="d-flex gap-2">
                    <button type="button" class="btn btn-sm btn-outline-secondary" id="li-reset" title="Back to the text for {{ $t['type_title'] }} / {{ strtolower(\App\Support\ListingInvites\Invites::LEVELS[$t['level']]) }}"><i class="fas fa-undo me-1"></i> Template text</button>
                    <button type="button" class="btn btn-sm btn-outline-primary" id="li-ai-btn"><i class="fas fa-magic me-1"></i> Personalise with AI</button>
                </div>
            </div>
            <textarea name="body" id="li-body" class="form-control mb-2" rows="17" required maxlength="20000">{{ old('body', $body) }}</textarea>
            <p class="small text-muted mb-3">Keep the claim link. An unsubscribe line is added at the bottom automatically. Replies go to info@enrollzy.com.</p>

            <div class="d-flex flex-wrap gap-2 justify-content-end">
                <button type="button" class="btn btn-light border" id="li-preview"><i class="fas fa-eye me-1"></i> Preview</button>
                <button type="submit" class="btn btn-primary" id="li-send" @disabled($blockers)><i class="fas fa-paper-plane me-1"></i> Send email</button>
            </div>
        </div></form>
    </div>

    <div class="col-lg-4">
        <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
            <h6 class="fw-bold mb-2">Sent to this listing</h6>
            @forelse($history as $h)
                <div class="border-top py-2 small">
                    <div class="d-flex justify-content-between"><span>{{ $h->email }}</span>
                        <span class="badge {{ $h->status === 'sent' ? 'bg-success' : 'bg-danger' }}">{{ $h->status }}</span></div>
                    <div class="text-muted">{{ date('d M Y, h:i A', strtotime($h->created_at)) }} · {{ $h->sender ?? 'staff' }}@if($h->ai_used) · AI @endif</div>
                    @if($h->error)<div class="text-danger">{{ \Illuminate\Support\Str::limit($h->error, 140) }}</div>@endif
                </div>
            @empty
                <p class="small text-muted mb-0">Nothing sent yet.</p>
            @endforelse
        </div></div>

        @if($campuses->count() > 1)
        <div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body">
            <h6 class="fw-bold mb-2">Campuses ({{ $campuses->count() }})</h6>
            <p class="small text-muted">A campus can be claimed by its own owner. Send it its own email:</p>
            <div style="max-height:260px;overflow:auto">
            @foreach($campuses as $cp)
                <a href="{{ route('listing-invites.compose', ['o' => $o->id, 'c' => $cp->id]) }}" class="d-flex justify-content-between border-top py-1 small text-decoration-none">
                    <span>{{ $cp->campus_name ?: $cp->city }}</span><span class="text-muted">{{ $cp->campus_email ? '✉' : '' }}</span></a>
            @endforeach
            </div>
        </div></div>
        @endif

        <div class="card border-0 shadow-sm rounded-4"><div class="card-body small text-muted">
            <h6 class="fw-bold text-dark mb-2">Rules</h6>
            <ul class="ps-3 mb-0">
                <li>Not sent to claimed listings, listings with a claim waiting, or hidden pages.</li>
                <li>One email per listing and per address every {{ \App\Support\ListingInvites\Invites::GAP_DAYS }} days.</li>
                <li>Never to an address that unsubscribed.</li>
                <li>AI never sends: read what it wrote before you press Send.</li>
                <li>Email texts per type: <a href="{{ route('listing-invites.templates') }}">Email texts</a>.</li>
            </ul>
        </div></div>
    </div>
</div>

<div class="modal fade" id="li-modal" tabindex="-1"><div class="modal-dialog modal-lg modal-dialog-scrollable"><div class="modal-content">
    <div class="modal-header"><h5 class="modal-title">Preview</h5><button type="button" class="btn-close" data-bs-dismiss="modal"></button></div>
    <div class="modal-body p-0"><div class="px-3 pt-3 small text-muted">To: <span id="li-pv-to"></span><br>Subject: <b id="li-pv-subject" class="text-dark"></b></div>
        <iframe id="li-pv" sandbox="allow-popups allow-popups-to-escape-sandbox" style="width:100%;height:560px;border:0"></iframe></div>
</div></div></div>
@endsection

@push('scripts')
<script>
(function () {
    var T = @json(csrf_token()), ids = @json($ids);
    var U = { check: @json(route('listing-invites.check')), preview: @json(route('listing-invites.preview')), ai: @json(route('listing-invites.personalise')),
              find: @json(route('listing-invites.find-emails')), save: @json(route('listing-invites.save-email')) };
    var tpl = { subject: @json($subject), body: @json($body) };
    var $ = function (id) { return document.getElementById(id); };
    function post(url, data) {
        return fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json', 'Accept': 'application/json', 'X-CSRF-TOKEN': T },
            body: JSON.stringify(Object.assign({}, ids, data)) }).then(function (r) { return r.json().then(function (j) { j._status = r.status; return j; }); });
    }
    function esc(s) { return String(s).replace(/[&<>"']/g, function (c) { return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]; }); }
    function busy(btn, on, text) { if (on) { btn.dataset.html = btn.innerHTML; btn.disabled = true; btn.innerHTML = '<span class="spinner-border spinner-border-sm me-1"></span>' + text; } else { btn.disabled = false; btn.innerHTML = btn.dataset.html; } }

    var timer;
    function check() {
        var e = $('li-email').value.trim(), box = $('li-check');
        if (!e) { box.innerHTML = ''; return; }
        post(U.check, { email: e }).then(function (j) {
            box.innerHTML = j.ok ? '<span class="text-success"><i class="fas fa-check-circle me-1"></i>OK to send to ' + esc(e) + '</span>'
                : '<span class="text-danger"><i class="fas fa-ban me-1"></i>' + (j.why || [j.message || 'Not allowed']).map(esc).join(' ') + '</span>';
        });
    }
    $('li-email').addEventListener('input', function () { clearTimeout(timer); timer = setTimeout(check, 400); });
    document.querySelectorAll('.li-pick').forEach(function (b) { b.onclick = function () { $('li-email').value = b.dataset.email; check(); }; });
    check();

    $('li-reset').onclick = function () { if (!confirm('Replace the subject and message with the template text?')) return; $('li-subject').value = tpl.subject; $('li-body').value = tpl.body; $('li-ai').value = 0; };

    $('li-ai-btn').onclick = function () {
        var btn = this; busy(btn, true, 'Writing…');
        post(U.ai, { subject: $('li-subject').value, body: $('li-body').value }).then(function (j) {
            busy(btn, false);
            if (!j.ok) return toastr.error(j.message || 'The AI could not answer.');
            $('li-subject').value = j.subject; $('li-body').value = j.body; $('li-ai').value = 1;
            toastr.success('Written by ' + (j.engine === 'claude' ? 'Claude' : 'Gemini') + '. Please read it before sending.');
        }).catch(function () { busy(btn, false); toastr.error('Network error.'); });
    };

    $('li-find').onclick = function () {
        var btn = this, box = $('li-found'); busy(btn, true, 'Reading website… (up to 30 s)');
        box.style.display = 'none';
        post(U.find, {}).then(function (j) {
            busy(btn, false);
            box.style.display = '';
            if (!j.ok) { box.innerHTML = '<div class="alert alert-light border small mb-0">' + esc(j.message || 'Nothing found.') + '</div>'; return; }
            box.innerHTML = '<div class="border rounded-3 p-2 small"><div class="text-muted mb-1">Found on ' + j.read + ' page(s) of ' + esc(j.hosts.join(', ')) + (j.engine && j.engine !== 'rules' ? ' · picked by ' + (j.engine === 'claude' ? 'Claude' : 'Gemini') : '') + ':</div>'
                + j.emails.map(function (r, i) {
                    return '<div class="d-flex align-items-start gap-2 border-top py-1"><div class="flex-grow-1">' + (r.best ? '<span class="badge bg-success me-1">Best</span>' : '')
                        + '<b>' + esc(r.email) + '</b>' + (r.role ? ' <span class="text-muted">· ' + esc(r.role) + '</span>' : '')
                        + (r.reason ? '<div class="text-muted">' + esc(r.reason) + '</div>' : '')
                        + '<div><a href="' + esc(r.pages[0] || '#') + '" target="_blank" rel="noopener" class="text-muted">' + esc((r.pages[0] || '').slice(0, 70)) + '</a></div>'
                        + (r.why_not && r.why_not.length ? '<div class="text-danger">' + r.why_not.map(esc).join(' ') + '</div>' : '') + '</div>'
                        + '<button type="button" class="btn btn-sm btn-outline-primary" data-use="' + i + '">Use</button>'
                        + '<button type="button" class="btn btn-sm btn-outline-success" data-keep="' + i + '" title="Save it on the listing in the CRM">Save to listing</button></div>';
                }).join('') + '</div>';
            box.querySelectorAll('[data-use]').forEach(function (b) { b.onclick = function () { $('li-email').value = j.emails[b.dataset.use].email; check(); }; });
            box.querySelectorAll('[data-keep]').forEach(function (b) { b.onclick = function () {
                var e = j.emails[b.dataset.keep].email;
                if (!confirm('Save ' + e + ' as this listing\'s @json($c ? 'Campus email' : 'Admission email')? It replaces the one saved now.')) return;
                post(U.save, { email: e }).then(function (r) { r.ok ? toastr.success(r.message) : toastr.error(r.message || 'Not saved.'); if (r.ok) { b.disabled = true; b.textContent = 'Saved'; } });
            }; });
        }).catch(function () { busy(btn, false); toastr.error('Network error.'); });
    };

    $('li-preview').onclick = function () {
        post(U.preview, { body: $('li-body').value, email: $('li-email').value }).then(function (j) {
            if (!j.html) return toastr.error('Preview failed.');
            $('li-pv-to').textContent = $('li-email').value; $('li-pv-subject').textContent = $('li-subject').value;
            $('li-pv').srcdoc = j.html;
            bootstrap.Modal.getOrCreateInstance($('li-modal')).show();
        });
    };

    $('li-form').addEventListener('submit', function (e) {
        if (!confirm('Send this email to ' + $('li-email').value + ' now?')) { e.preventDefault(); return; }
        $('li-send').disabled = true;
    });
})();
</script>
@endpush
