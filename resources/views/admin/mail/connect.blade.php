@extends('admin.layouts.master')

@section('title', 'Mail')

@section('content')
<div class="container-fluid">
    @include('admin.mail._top', ['box' => null])
    @if(session('error'))<div class="alert alert-danger">{{ session('error') }}</div>@endif
    @if($other)
        <div class="card border-0 shadow-sm rounded-4"><div class="card-body text-muted">{{ $owner->name }} has not connected a Gmail to the CRM yet.</div></div>
    @else
    @php $adding = $boxes->isNotEmpty(); @endphp
    <div class="row g-3">
        <div class="col-lg-6">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body">
                    <h5 class="fw-bold mb-1">{{ $adding ? 'Connect another Gmail' : 'Connect your Gmail' }}</h5>
                    @if($adding)
                        <p class="text-muted small mb-2">Already connected: {{ $boxes->pluck('email')->implode(', ') }}.
                            <a href="{{ route('admin.mail.index', ['box' => $boxes->first()->id]) }}">Back to my mail</a></p>
                    @endif
                    <p class="text-muted small">{{ $adding ? 'Each connected address gets its own inbox here; switch between them at the top of Mail, and choose which one sends in "From".' : 'Once connected, "Mail" opens your own inbox here: read, search, reply and send from your own address. You can connect more addresses later.' }} Your mail stays in Gmail; the CRM only shows it.</p>
                    @if($full)
                        <div class="alert alert-warning small mb-0">You have connected the most Gmail addresses allowed (10). Disconnect one in Mail settings first.</div>
                    @else
                    <form method="POST" action="{{ route('admin.mail.connect') }}" autocomplete="off">
                        @csrf
                        <div class="mb-3"><label class="form-label small fw-bold">Gmail address</label>
                            <input type="email" name="email" class="form-control" value="{{ old('email') }}" required placeholder="name@gmail.com or name@yourcompany.com"></div>
                        <div class="mb-3"><label class="form-label small fw-bold">Google app password (16 letters)</label>
                            <input type="password" name="app_password" class="form-control" required autocomplete="new-password" placeholder="xxxx xxxx xxxx xxxx">
                            <div class="form-text">Not the Gmail password: a separate app password made for the CRM (see the steps). It is stored encrypted and never shown again.</div></div>
                        <div class="mb-3"><label class="form-label small fw-bold">Name shown on emails from this address</label>
                            <input name="display_name" class="form-control" value="{{ old('display_name', auth()->user()->name) }}" maxlength="120"></div>
                        <div class="mb-3"><label class="form-label small fw-bold">Signature (optional)</label>
                            <textarea name="signature" class="form-control" rows="3" maxlength="2000" placeholder="Name&#10;Enrollzy · Phone">{{ old('signature') }}</textarea></div>
                        <button class="btn btn-danger"><i class="fas fa-link me-1"></i> Connect Gmail</button>
                    </form>
                    @endif
                </div>
            </div>
        </div>
        <div class="col-lg-6">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body">
                    <h6 class="fw-bold">How to get the app password (about 2 minutes, once per address)</h6>
                    <ol class="small mb-3">
                        <li>Sign in to that Gmail and open <b>myaccount.google.com/apppasswords</b> (or Google Account &gt; Security &gt; search "App passwords").</li>
                        <li>If Google says it is not available, first switch on <b>2-Step Verification</b> in Security (Google asks for your phone).</li>
                        <li>Type the name <b>Enrollzy CRM</b> and press <b>Create</b>.</li>
                        <li>Google shows a 16-letter password once: paste it in the box here (spaces do not matter).</li>
                    </ol>
                    <h6 class="fw-bold">Company (Google Workspace) addresses</h6>
                    <p class="small mb-2">The same steps, but the company's Google Workspace admin must allow two things once, in the Google Admin console:</p>
                    <ul class="small mb-3">
                        <li><b>Security &gt; Authentication &gt; 2-Step Verification</b>: "Allow users to turn on 2-Step Verification".</li>
                        <li><b>Apps &gt; Google Workspace &gt; Gmail &gt; End User Access</b>: "POP and IMAP access" on.</li>
                    </ul>
                    <p class="small text-muted mb-0">If the Google password of the account is changed, Google cancels its app passwords: make a new one and enter it in Mail settings. To stop the CRM reading an address, press Disconnect in Mail settings, or delete the "Enrollzy CRM" app password in that Google account. Admins can open staff mailboxes; each visit is recorded.</p>
                </div>
            </div>
        </div>
    </div>
    @endif
</div>
@endsection
