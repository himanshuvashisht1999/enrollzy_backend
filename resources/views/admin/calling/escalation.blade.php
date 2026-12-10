@extends('admin.layouts.master')

@section('title', 'Escalation · ' . ($e->lead ?: 'Lead #' . $e->customer_id))

{{-- 2 Dec 2026 (owner): one escalation as a chat thread; comment, update status (optional), close by hand. --}}
@section('content')
@include('admin.calling._styles')
<style>
    .esc-thread { display: flex; flex-direction: column; gap: 10px; }
    .esc-msg { max-width: 78%; padding: 9px 12px; border-radius: 12px; background: #f1f5f9; }
    .esc-msg.me { align-self: flex-end; background: #e6efff; }
    .esc-msg.sys { align-self: center; background: #fff7e0; max-width: 92%; font-size: 12.5px; }
    .esc-msg .who { font-size: 11.5px; color: var(--muted); margin-bottom: 2px; }
    .esc-msg .body { white-space: pre-wrap; word-wrap: break-word; }
</style>
<div class="cc">
    <div class="top">
        <div>
            <h1>{{ $e->lead ?: 'Lead #' . $e->customer_id }} <span class="muted sm">#{{ $e->customer_id }}</span></h1>
            <div class="sub">{{ $e->raised_by_name ?: 'Caller' }} → {{ $e->team_lead_name ?: 'manager' }} · raised {{ \Carbon\Carbon::parse($e->created_at)->format('d M Y, g:i A') }}
                · @if($e->status === 'open')<span class="pill st-warn"><span class="dot"></span>Open</span>@else<span class="pill st-ok"><span class="dot"></span>Closed</span>@endif</div>
        </div>
        <div class="grow"></div>
        <a class="btn sm" href="{{ route('admin.calling.escalations.index', $e->status === 'open' ? [] : ['tab' => 'history']) }}">← All escalations</a>
        {{-- 7 Dec 2026 (owner): "Ring on my phone" + "Send details" appear next to this button for staff with a linked phone (calling_app._ring) --}}
        <a class="btn sm ok {{ $e->status === 'open' ? 'update-status-btn' : '' }}" data-id="{{ $e->customer_id }}" href="{{ route('admin.mobile.status', $e->customer_id) }}" target="_blank" rel="noopener" title="Optional: save a call status for this student (opens in a new tab)">Update status</a>
    </div>

    <div class="grid g2" style="grid-template-columns:minmax(0,1.6fr) minmax(0,1fr)">
        <div class="card">
            <div class="hd"><h3>💬 Conversation</h3><span class="muted sm">{{ count($thread) }}</span></div>
            <div class="bd">
                <div class="esc-thread">
                    @foreach($thread as $m)
                        @php $sys = in_array($m['kind'], ['call', 'closed', 'forward'], true); @endphp
                        <div class="esc-msg {{ $sys ? 'sys' : ($m['admin_id'] === (int) $me->id ? 'me' : '') }}">
                            <div class="who">{{ $m['who'] }}{{ $m['kind'] === 'reason' ? ' · escalated' : '' }} · {{ $m['at']->format('d M, g:i A') }}</div>
                            <div class="body">{{ $m['body'] }}</div>
                            @if(!empty($m['file']))
                                {{-- 3 Dec 2026: attachment (private; opened through the checked file route) --}}
                                @if($m['file']['image'])
                                    <a href="{{ $m['file']['url'] }}" target="_blank" rel="noopener"><img src="{{ $m['file']['url'] }}" alt="{{ $m['file']['name'] }}" style="display:block;max-width:260px;max-height:200px;border-radius:8px;margin-top:6px;border:1px solid var(--line)"></a>
                                @else
                                    <a href="{{ $m['file']['url'] }}" target="_blank" rel="noopener" style="display:inline-flex;gap:6px;align-items:center;margin-top:6px;padding:6px 10px;border:1px solid var(--line);border-radius:8px;background:#fff;font-size:13px">📎 {{ $m['file']['name'] }} <span class="xs muted">{{ number_format($m['file']['size'] / 1024) }} KB</span></a>
                                @endif
                            @endif
                        </div>
                    @endforeach
                </div>
                @if($e->status === 'open')
                    <form method="POST" action="{{ route('admin.calling.escalations.comment', $e->id) }}" style="margin-top:14px" enctype="multipart/form-data">
                        @csrf
                        <textarea name="body" rows="3" maxlength="1000" class="form-control" placeholder="Write a comment. Both of you see it."></textarea>
                        <div class="row" style="margin-top:8px;gap:8px;flex-wrap:wrap">
                            @if(\App\Support\Calling\Escalations::filesReady())<label class="sm muted" style="display:flex;gap:6px;align-items:center">📎 Attach image or document <input type="file" name="file" accept=".jpg,.jpeg,.png,.webp,.gif,.pdf,.doc,.docx,.xls,.xlsx,.csv,.txt" class="form-control form-control-sm" style="max-width:260px"></label>@endif
                            <div class="grow"></div><button class="btn pri" type="submit">Send comment</button></div>
                        <div class="xs muted" style="margin-top:4px">Images, PDF, Word, Excel, CSV or text, up to 10 MB. Only staff who can see this escalation can open it.</div>
                    </form>
                @endif
            </div>
        </div>

        <div class="card" style="align-self:start">
            <div class="hd"><h3>✅ Close or escalate further</h3></div>
            <div class="bd">
                @if($e->status === 'open')
                    <p class="sm muted" style="margin-top:0">Close it when it is sorted. It leaves Open for both of you and stays in History.</p>
                    <form method="POST" action="{{ route('admin.calling.escalations.close', $e->id) }}" onsubmit="return confirm('Close this escalation?')">
                        @csrf
                        <input name="note" maxlength="500" class="form-control" placeholder="Closing note (optional)">
                        <button class="btn bad" type="submit" style="margin-top:8px;width:100%">Close escalation</button>
                    </form>
                    @if(!empty($forwardTo) && $forwardTo->count())
                        {{-- 3 Dec 2026 (owner): escalate further to another staff member --}}
                        <hr style="margin:14px 0;border-color:var(--line)">
                        <h3 style="font-size:14px;margin:0 0 6px">⤴️ Escalate further</h3>
                        <form method="POST" action="{{ route('admin.calling.escalations.forward', $e->id) }}">
                            @csrf
                            <select name="to_id" class="form-select form-select-sm" required>
                                <option value="">Choose staff…</option>
                                @foreach($forwardTo as $st)<option value="{{ $st->id }}">{{ $st->name }}</option>@endforeach
                            </select>
                            <textarea name="reason" rows="2" maxlength="500" class="form-control form-control-sm" style="margin-top:6px" placeholder="Why are you escalating it further?" required></textarea>
                            <button class="btn pri" type="submit" style="margin-top:8px;width:100%">Escalate further</button>
                            <div class="xs muted" style="margin-top:4px">It moves to them (they get a notification); everyone in this thread keeps seeing it.</div>
                        </form>
                    @endif
                @else
                    <p class="sm" style="margin:0">Closed {{ $e->resolved_at ? \Carbon\Carbon::parse($e->resolved_at)->format('d M Y, g:i A') : '' }}{{ $e->closed_by_name ? ' by ' . $e->closed_by_name : '' }}.</p>
                    @if($e->resolution)<p class="sm muted">{{ $e->resolution }}</p>@endif
                @endif
            </div>
        </div>
    </div>
</div>
@if($e->status === 'open')@include('admin.calling_app._ring')@endif
@endsection
