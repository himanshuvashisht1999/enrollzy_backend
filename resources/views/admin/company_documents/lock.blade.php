@extends('admin.layouts.master')

@section('title', 'Company Documents: verify')

@include('admin.company_documents._style')

@section('content')
<div class="container-fluid">
    <div class="row justify-content-center">
        <div class="col-md-7 col-lg-5">
            <div class="card border-0 shadow-sm rounded-4 mt-4">
                <div class="card-body p-4 text-center">
                    <div class="mb-2"><i class="fas fa-lock fa-2x text-primary"></i></div>
                    <h4 class="fw-bold mb-1">Company Documents <span class="cd-official ms-1">Official use only</span></h4>
                    <p class="text-muted small mb-3">For admin and super admin only. To open them, verify with the code sent to <b>{{ $mobile }}</b>. They stay open for 30 minutes.</p>
                    @if(session('lock_note'))<div class="alert alert-warning py-2 small">{{ session('lock_note') }}</div>@endif
                    @if(session('lock_error'))<div class="alert alert-danger py-2 small">{{ session('lock_error') }}</div>@endif
                    @if(session('lock_ok'))<div class="alert alert-success py-2 small">{{ session('lock_ok') }}</div>@endif
                    @if(session('lock_test_code'))<div class="alert alert-secondary py-2 small">Test computer only: the code is <b>{{ session('lock_test_code') }}</b></div>@endif
                    @if ($errors->any())<div class="alert alert-danger py-2 small">{{ $errors->first() }}</div>@endif

                    @if($widget)
                        {{-- 6 Dec 2026: MSG91's OTP widget, as on the website's sign-in (captcha + approved SMS template) --}}
                        <div id="cd-w-msg" class="alert py-2 small d-none"></div>
                        <div id="cd-captcha" class="d-flex justify-content-center mb-2"></div>
                        <div id="cd-step-send">
                            <button type="button" class="btn btn-primary px-4" id="cd-w-send"><i class="fas fa-sms me-1"></i> Send code to {{ $mobile }}</button>
                        </div>
                        <div id="cd-step-code" class="d-none">
                            <input id="cd-w-code" inputmode="numeric" pattern="[0-9]*" maxlength="6" class="form-control form-control-lg text-center mb-2" style="letter-spacing:.4em;max-width:240px;margin:0 auto" placeholder="------" autocomplete="one-time-code">
                            <button type="button" class="btn btn-primary px-4" id="cd-w-verify">Verify and open</button>
                            <div><button type="button" class="btn btn-link btn-sm" id="cd-w-again">Send a new code</button></div>
                        </div>
                    @elseif($waiting)
                        <form method="POST" action="{{ route('admin.company-documents.lock.verify') }}" class="mb-3" autocomplete="off">
                            @csrf
                            <input name="code" inputmode="numeric" pattern="[0-9]*" maxlength="6" class="form-control form-control-lg text-center mb-2" style="letter-spacing:.4em;max-width:240px;margin:0 auto" placeholder="------" autofocus required autocomplete="one-time-code">
                            <button class="btn btn-primary px-4">Verify and open</button>
                        </form>
                        <form method="POST" action="{{ route('admin.company-documents.lock.send') }}">
                            @csrf<button class="btn btn-link btn-sm">Send a new code</button>
                        </form>
                    @else
                        <form method="POST" action="{{ route('admin.company-documents.lock.send') }}" id="cd-send">
                            @csrf<button class="btn btn-primary px-4" id="cd-send-btn"><i class="fas fa-sms me-1"></i> Send code to {{ $mobile }}</button>
                        </form>
                    @endif
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('js')
@if($widget)
<script>window.kzMsg91 = @json($widgetConfig);</script>
<script src="{{ $scriptUrl }}"></script>
<script>
(function () {
    var NUMBER = @json($number), CSRF = @json(csrf_token());
    var SEND = @json(route('admin.company-documents.lock.send')), VERIFY = @json(route('admin.company-documents.lock.verify'));
    var msg = document.getElementById('cd-w-msg'), sendBtn = document.getElementById('cd-w-send'), verifyBtn = document.getElementById('cd-w-verify');
    function note(text, kind) { msg.textContent = text; msg.className = 'alert py-2 small alert-' + (kind || 'danger'); }
    function busy(b, on, label) { b.disabled = on; if (on) { b.dataset.label = b.innerHTML; b.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> ' + label; } else if (b.dataset.label) b.innerHTML = b.dataset.label; }
    function post(url, body) {
        return fetch(url, { method: 'POST', headers: { 'Content-Type': 'application/json', 'Accept': 'application/json', 'X-CSRF-TOKEN': CSRF }, body: JSON.stringify(body || {}) })
            .then(function (r) { return r.json().catch(function () { return { ok: false, message: 'The CRM did not answer (' + r.status + ').' }; }); });
    }
    if (!window.KzMsg91) { note('The OTP service did not load. Reload the page.'); sendBtn.disabled = true; return; }
    KzMsg91.start('cd-captcha').catch(function (e) { note(e.message); });

    function sendCode(btn) {
        busy(btn, true, 'Sending...');
        // 1. the CRM checks the limits and opens the challenge, 2. MSG91's widget sends the SMS to the fixed number
        post(SEND).then(function (r) {
            if (!r.ok) throw { message: r.message || 'The code could not be started.' };
            return KzMsg91.send(r.mobile || NUMBER);
        }).then(function () {
            busy(btn, false);
            document.getElementById('cd-step-send').classList.add('d-none');
            document.getElementById('cd-step-code').classList.remove('d-none');
            note('A 6-digit code has been sent to {{ $mobile }}.', 'success');
            document.getElementById('cd-w-code').focus();
        }).catch(function (e) { busy(btn, false); note(e.message || 'Could not send the code.'); });
    }
    sendBtn.addEventListener('click', function () { sendCode(sendBtn); });
    document.getElementById('cd-w-again').addEventListener('click', function () {
        document.getElementById('cd-step-code').classList.add('d-none');
        document.getElementById('cd-step-send').classList.remove('d-none');
        note('Tick the box if it shows, then press Send again.', 'info');
    });
    verifyBtn.addEventListener('click', function () {
        var code = document.getElementById('cd-w-code').value.replace(/\D/g, '');
        if (code.length < 4) { note('Type the 6-digit code.'); return; }
        busy(verifyBtn, true, 'Checking...');
        // MSG91 checks the code and gives a token; the CRM asks MSG91 about the token and checks the number is the fixed one
        KzMsg91.verify(code).then(function (token) { return post(VERIFY, { token: token }); }).then(function (r) {
            if (!r.ok) throw { message: r.message || 'That code is not right.' };
            window.location.href = r.redirect;
        }).catch(function (e) { busy(verifyBtn, false); note(e.message || 'That code is not right.'); });
    });
    document.getElementById('cd-w-code').addEventListener('keydown', function (e) { if (e.key === 'Enter') verifyBtn.click(); });
})();
</script>
@else
<script>
    (function () { var f = document.getElementById('cd-send'); if (!f) return;
        f.addEventListener('submit', function (e) { if (this.dataset.sending === '1') { e.preventDefault(); return; } this.dataset.sending = '1';
            var b = document.getElementById('cd-send-btn'); b.disabled = true; b.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Sending...'; }); })();
</script>
@endif
@endpush
