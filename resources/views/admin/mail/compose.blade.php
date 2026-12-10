@extends('admin.layouts.master')

@section('title', 'New email')

@section('content')
<div class="container-fluid">
    @include('admin.mail._top', ['owner' => auth()->user(), 'other' => false, 'boxes' => $boxes])
    @if(session('error'))<div class="alert alert-danger py-2">{{ session('error') }}</div>@endif
    @if ($errors->any())<div class="alert alert-danger py-2"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif
    <div class="card border-0 shadow-sm rounded-4">
        <div class="card-body">
            <form method="POST" action="{{ route('admin.mail.send') }}" enctype="multipart/form-data" id="ml-compose">
                @csrf
                <input type="hidden" name="in_reply_to" value="{{ old('in_reply_to', $draft['in_reply_to']) }}">
                <input type="hidden" name="references" value="{{ old('references', $draft['references']) }}">
                @if($boxes->count() > 1)
                    <div class="mb-2 d-flex flex-wrap align-items-center gap-2"><label class="small fw-bold mb-0" for="ml-from">From</label>
                        <select name="box" id="ml-from" class="form-select form-select-sm" style="max-width:420px">
                            @foreach($boxes as $b)<option value="{{ $b->id }}" @selected((int) old('box', $box->id) === $b->id)>{{ $b->display_name ?: auth()->user()->name }} &lt;{{ $b->email }}&gt;</option>@endforeach
                        </select></div>
                @else
                    <input type="hidden" name="box" value="{{ $box->id }}">
                    <div class="mb-2 small text-muted">From: <b>{{ $box->display_name ?: auth()->user()->name }}</b> &lt;{{ $box->email }}&gt;</div>
                @endif
                <div class="row g-2 mb-2">
                    <div class="col-md-12"><input name="to" class="form-control" value="{{ old('to', $draft['to']) }}" placeholder="To (separate several with commas)" required></div>
                    <div class="col-md-6"><input name="cc" class="form-control" value="{{ old('cc', $draft['cc']) }}" placeholder="Cc"></div>
                    <div class="col-md-6"><input name="bcc" class="form-control" value="{{ old('bcc') }}" placeholder="Bcc"></div>
                    <div class="col-md-12"><input name="subject" class="form-control" value="{{ old('subject', $draft['subject']) }}" placeholder="Subject" required maxlength="300"></div>
                </div>
                @if($draft['quoted'] !== '' && \Illuminate\Support\Facades\Route::has('admin.mail.ai-draft'))
                    <div class="d-flex justify-content-end align-items-center gap-2 mb-1"><span class="small text-muted" id="ml-ai-note"></span>
                        <button type="button" class="btn btn-sm btn-outline-primary" id="ml-ai" title="AI writes a reply above the quoted email; read and edit it before sending"><i class="fas fa-magic me-1"></i> Draft reply with AI</button></div>
                @endif
                <textarea name="body" class="form-control mb-2" rows="16" required placeholder="Write your email">{{ old('body', $draft['body']) }}</textarea>
                @if($boxes->contains(fn ($b) => $b->signature))<div class="small text-muted mb-2">The signature of the address in From is added below the text.</div>@endif
                <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
                    <input type="file" name="files[]" class="form-control form-control-sm" style="max-width:420px" multiple>
                    <button class="btn btn-danger px-4" id="ml-send"><i class="fas fa-paper-plane me-1"></i> Send</button>
                </div>
            </form>
        </div>
    </div>
</div>
@endsection

@push('js')
<script>
    // one send per click (a second click while sending would send the email twice)
    document.getElementById('ml-compose').addEventListener('submit', function (e) {
        if (this.dataset.sending === '1') { e.preventDefault(); return; }
        this.dataset.sending = '1';
        var b = document.getElementById('ml-send'); b.disabled = true; b.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Sending...';
    });
    // 5 Dec 2026: AI draft of the reply (App\Support\ListingInvites\Ai::draftReply), put above the quoted email; nothing is sent
    (function () {
        var btn = document.getElementById('ml-ai'); if (!btn) return;
        var f = document.getElementById('ml-compose'), t = f.querySelector('textarea[name=body]');
        btn.onclick = function () {
            var at = t.value.indexOf('\n\nOn ');
            if (at > 0 && t.value.slice(0, at).trim() && !confirm('Replace what you wrote above the quoted email with the AI draft?')) return;
            var html = btn.innerHTML; btn.disabled = true; btn.innerHTML = '<i class="fas fa-spinner fa-spin me-1"></i> Writing...';
            fetch(@json(route('admin.mail.ai-draft')), { method: 'POST', headers: { 'Content-Type': 'application/json', 'Accept': 'application/json', 'X-CSRF-TOKEN': @json(csrf_token()) },
                body: JSON.stringify({ subject: f.subject.value, thread: t.value, to: f.to.value }) })
                .then(function (r) { return r.json(); }).then(function (j) {
                    btn.disabled = false; btn.innerHTML = html;
                    if (!j.ok) { alert(j.message || 'The AI could not answer.'); return; }
                    var q = t.value.indexOf('

On '); var quoted = q > -1 ? t.value.slice(q) : '

' + t.value;
                    t.value = j.reply + quoted; t.focus(); t.setSelectionRange(0, 0); t.scrollTop = 0;
                    document.getElementById('ml-ai-note').textContent = 'Draft by ' + (j.engine === 'claude' ? 'Claude' : 'Gemini') + (j.listing ? ' (sender looks like ' + j.listing + ')' : '') + '. Read and edit before sending.';
                }).catch(function () { btn.disabled = false; btn.innerHTML = html; alert('Network error.'); });
        };
    })();
    // reply: cursor at the top, above the quoted email
    (function () { var t = document.querySelector('#ml-compose textarea[name=body]'); if (t && t.value.indexOf('wrote:') > -1) { t.focus(); t.setSelectionRange(0, 0); } })();
</script>
@endpush
