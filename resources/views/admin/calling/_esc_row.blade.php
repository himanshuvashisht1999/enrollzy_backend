{{-- one escalation in a list (CRM > Escalations): student, who raised it to whom, reason, latest activity, open / closed --}}
@php $at = \Carbon\Carbon::parse($e->last_message_at ?: $e->created_at); @endphp
<a class="esc-item" href="{{ route('admin.calling.escalations.show', $e->id) }}">
    <div class="row sp">
        <b>@if(!empty($new))<span class="dot-new" title="New comment"></span>@endif{{ $e->lead ?: 'Lead #' . $e->customer_id }} <span class="xs muted">#{{ $e->customer_id }}</span></b>
        <span class="xs muted">{{ $at->diffForHumans() }}</span>
    </div>
    <div class="sm muted">{{ $e->raised_by_name ?: 'Caller' }} → {{ $e->team_lead_name ?: 'manager' }} · raised {{ \Carbon\Carbon::parse($e->created_at)->format('d M, g:i A') }}</div>
    <div class="sm" style="margin-top:2px">{{ \Illuminate\Support\Str::limit($e->reason, 160) }}</div>
    <div style="margin-top:4px">
        @if($e->status === 'open')<span class="pill st-warn"><span class="dot"></span>Open</span>@else<span class="pill st-ok"><span class="dot"></span>Closed{{ $e->closed_by_name ? ' by ' . $e->closed_by_name : '' }}</span>@endif
        <span class="pill st-info">{{ (int) $e->messages }} comment{{ (int) $e->messages === 1 ? '' : 's' }}</span>
    </div>
</a>
