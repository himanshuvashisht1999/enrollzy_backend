@extends('admin.mobile.layout')
@section('title', 'Escalation · Enrollzy Calling')

{{-- 2 Dec 2026 (owner): one escalation as a chat: comment, update status (optional), close by hand --}}
@push('css')
<style>
.th{display:flex;flex-direction:column;gap:9px}
.msg{max-width:84%;padding:9px 12px;border-radius:14px;background:#fff;box-shadow:var(--sh)}
.msg.me{align-self:flex-end;background:#e6efff}
.msg.sys{align-self:center;background:#fff7e0;max-width:94%;font-size:13px}
.msg .who{font-size:11.5px;color:#64748b;margin-bottom:2px;font-weight:700}
.msg .body{white-space:pre-wrap;word-wrap:break-word}
</style>
@endpush
@section('content')
<header class="top slim">
    <div class="row1">
        <div class="backbar">
            <a href="{{ route('admin.mobile.escalations', $e->status === 'open' ? [] : ['tab' => 'history']) }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
            <h1>{{ \Illuminate\Support\Str::limit(\App\Support\CallingApp\MobileData::nice($e->lead), 22) }}</h1>
        </div>
        <span class="rolepill">{{ $e->status === 'open' ? 'Open' : 'Closed' }}</span>
    </div>
</header>

<main class="wrap">
    <p class="small muted" style="text-align:center;margin:0 0 12px">{{ $e->raised_by_name ?: 'Caller' }} → {{ $e->team_lead_name ?: 'manager' }} · {{ \Carbon\Carbon::parse($e->created_at)->format('d M, g:i A') }}</p>

    <div class="th">
        @foreach($thread as $m)
            @php $sys = in_array($m['kind'], ['call', 'closed', 'forward'], true); @endphp
            <div class="msg {{ $sys ? 'sys' : ($m['admin_id'] === (int) $me->id ? 'me' : '') }}">
                <div class="who">{{ $m['who'] }}{{ $m['kind'] === 'reason' ? ' · escalated' : '' }} · {{ $m['at']->format('d M, g:i A') }}</div>
                <div class="body">{{ $m['body'] }}</div>
                @if(!empty($m['file']))
                    @if($m['file']['image'])
                        <a href="{{ $m['file']['url'] }}"><img src="{{ $m['file']['url'] }}" alt="{{ $m['file']['name'] }}" style="display:block;max-width:100%;max-height:220px;border-radius:10px;margin-top:6px"></a>
                    @else
                        <a href="{{ $m['file']['url'] }}" style="display:inline-block;margin-top:6px;padding:7px 10px;border-radius:10px;background:var(--soft);font-weight:700;font-size:13px">📎 {{ $m['file']['name'] }} · {{ number_format($m['file']['size'] / 1024) }} KB</a>
                    @endif
                @endif
            </div>
        @endforeach
    </div>

    @if($e->status === 'open')
        <form method="POST" action="{{ route('admin.calling.escalations.comment', $e->id) }}" class="card" style="margin-top:14px" enctype="multipart/form-data">
            @csrf
            <textarea name="body" rows="3" maxlength="1000" placeholder="Write a comment. Both of you see it." style="width:100%;border:1.5px solid var(--line);border-radius:12px;padding:10px 12px;font:inherit;resize:vertical"></textarea>
            @if(\App\Support\Calling\Escalations::filesReady())
                <label style="display:block;margin-top:8px;font-size:13px;font-weight:700;color:#475569">📎 Attach image or document (up to 10 MB)
                    <input type="file" name="file" accept=".jpg,.jpeg,.png,.webp,.gif,.pdf,.doc,.docx,.xls,.xlsx,.csv,.txt" style="display:block;margin-top:6px;width:100%"></label>
            @endif
            <button class="btn btn-primary" type="submit" style="width:100%;margin-top:8px">Send comment</button>
        </form>
        {{-- 7 Dec 2026 (owner): call the student straight from the escalation (inside the app the phone dials; in a browser it rings the app) --}}
        @if(\App\Support\CallingApp\CallingApp::numberOf((int) $e->customer_id))
            <button type="button" class="btn btn-call" style="width:100%;margin-top:10px" data-id="{{ $e->customer_id }}" data-name="{{ \App\Support\CallingApp\MobileData::nice($e->lead) }}" onclick="ezCall(this)">@include('admin.mobile._icon', ['i' => 'phone', 's' => 18]) Call {{ \Illuminate\Support\Str::limit(\App\Support\CallingApp\MobileData::nice($e->lead), 18) }}</button>
        @endif
        <a href="{{ route('admin.mobile.status', $e->customer_id) }}" class="btn btn-ghost" style="width:100%;margin-top:10px">@include('admin.mobile._icon', ['i' => 'phone', 's' => 18]) Update status (optional)</a>
        @if(!empty($forwardTo) && $forwardTo->count())
            {{-- 3 Dec 2026 (owner): escalate further to another staff member --}}
            <details class="card" style="margin-top:10px"><summary style="font-weight:800;cursor:pointer">⤴️ Escalate further</summary>
                <form method="POST" action="{{ route('admin.calling.escalations.forward', $e->id) }}" style="margin-top:10px">
                    @csrf
                    <select name="to_id" required style="width:100%;border:1.5px solid var(--line);border-radius:12px;padding:10px 12px;font:inherit;background:#fff">
                        <option value="">Choose staff…</option>
                        @foreach($forwardTo as $st)<option value="{{ $st->id }}">{{ $st->name }}</option>@endforeach
                    </select>
                    <textarea name="reason" rows="2" maxlength="500" required placeholder="Why are you escalating it further?" style="width:100%;margin-top:8px;border:1.5px solid var(--line);border-radius:12px;padding:10px 12px;font:inherit"></textarea>
                    <button class="btn btn-primary" type="submit" style="width:100%;margin-top:8px">Escalate further</button>
                    <div class="small muted" style="margin-top:6px">It moves to them and they get a notification. Everyone in this thread keeps seeing it.</div>
                </form>
            </details>
        @endif
        <form method="POST" action="{{ route('admin.calling.escalations.close', $e->id) }}" style="margin-top:10px" onsubmit="return confirm('Close this escalation? It leaves Open for both of you and stays in History.')">
            @csrf
            <input name="note" maxlength="500" placeholder="Closing note (optional)" style="width:100%;border:1.5px solid var(--line);border-radius:12px;padding:10px 12px;font:inherit;margin-bottom:8px">
            <button class="btn" type="submit" style="width:100%;background:#475569;color:#fff">Close escalation</button>
        </form>
    @endif
    <div style="height:14px"></div>
</main>
@endsection
