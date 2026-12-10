@extends('admin.layouts.master')

@section('title', 'Lead Hub')

@push('css')
<style>
    .lh-cards { display: grid; grid-template-columns: repeat(6, minmax(0, 1fr)); gap: 12px; }
    @media (max-width: 1200px) { .lh-cards { grid-template-columns: repeat(3, minmax(0, 1fr)); } }
    @media (max-width: 576px) { .lh-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
    .lh-card { display: block; background: #fff; border: 1px solid #e9ecef; border-radius: 14px; padding: 14px 16px; text-decoration: none; color: inherit; }
    .lh-card:hover, .lh-card.on { border-color: #0d6efd; box-shadow: 0 2px 10px rgba(13,110,253,.12); }
    .lh-card .n { font-size: 1.6rem; font-weight: 700; line-height: 1.1; }
    .lh-card .t { font-size: .78rem; color: #6c757d; text-transform: uppercase; letter-spacing: .03em; font-weight: 600; }
    .lh-badge { font-size: .72rem; font-weight: 600; padding: 3px 8px; border-radius: 20px; white-space: nowrap; }
    .lh-new { background: #e7f1ff; color: #0b5ed7; } .lh-overdue { background: #fde8e8; color: #b42318; }
    .lh-contacted { background: #e6f6ec; color: #18794e; } .lh-no_mobile { background: #f1f3f5; color: #495057; }
    .lh-table td { vertical-align: top; font-size: .88rem; }
    .lh-msg { color: #6c757d; font-size: .8rem; max-width: 380px; white-space: pre-line; display: -webkit-box; -webkit-line-clamp: 3; -webkit-box-orient: vertical; overflow: hidden; }
    /* 4 Dec 2026: assign bar + call status */
    .lh-assign { position: sticky; top: 0; z-index: 5; background: #fff; border: 1px solid #dbe4ff; border-radius: 14px; box-shadow: 0 4px 14px rgba(13,110,253,.08); }
    .lh-call { display: inline-block; font-size: .78rem; font-weight: 600; padding: 3px 9px; border-radius: 20px; background: #f3f0ff; color: #5b3cc4; text-decoration: none; }
    a.lh-call:hover { background: #e7e0ff; color: #3f22a6; }
    .lh-sub { font-size: .76rem; color: #6c757d; margin-top: 3px; }
    .lh-table th.cb, .lh-table td.cb { width: 34px; }
</style>
@endpush

@section('content')
<div class="container-fluid">
    @php $q = fn ($extra) => route('admin.lead-hub.index', array_merge($filters, $extra)); $st = $filters['status'] ?? ''; @endphp

    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="mb-0 fw-bold">Lead Hub</h4>
            <div class="text-muted small">Every enquiry from the website, matched to the student by mobile number. Counts: last 30 days. Overdue = not called within {{ $overdue }} minutes.</div>
        </div>
        @can('lead-hub-export')
            <a href="{{ route('admin.lead-hub.export', $filters) }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-download me-1"></i> CSV of this list</a>
        @endcan
    </div>

    <div class="lh-cards mb-3">
        <a class="lh-card {{ $st === '' ? 'on' : '' }}" href="{{ $q(['status' => null]) }}"><div class="n">{{ number_format($counts['total']) }}</div><div class="t">All (30 days)</div></a>
        <a class="lh-card" href="{{ $q(['status' => null, 'from' => now()->toDateString(), 'to' => now()->toDateString()]) }}"><div class="n">{{ number_format($counts['today']) }}</div><div class="t">Today</div></a>
        <a class="lh-card {{ $st === 'new' ? 'on' : '' }}" href="{{ $q(['status' => 'new']) }}"><div class="n text-primary">{{ number_format($counts['new']) }}</div><div class="t">Not called yet</div></a>
        <a class="lh-card {{ $st === 'overdue' ? 'on' : '' }}" href="{{ $q(['status' => 'overdue']) }}"><div class="n text-danger">{{ number_format($counts['overdue']) }}</div><div class="t">Overdue</div></a>
        <a class="lh-card {{ $st === 'contacted' ? 'on' : '' }}" href="{{ $q(['status' => 'contacted']) }}"><div class="n text-success">{{ number_format($counts['contacted']) }}</div><div class="t">Contacted</div></a>
        <a class="lh-card {{ $st === 'no_mobile' ? 'on' : '' }}" href="{{ $q(['status' => 'no_mobile']) }}"><div class="n">{{ number_format($counts['no_mobile']) }}</div><div class="t">No mobile</div></a>
    </div>

    <form method="GET" class="card border-0 shadow-sm rounded-4 p-3 mb-3">
        <div class="row g-2 align-items-end">
            <div class="col-md-3"><label class="form-label small fw-bold text-muted">Search</label>
                <input name="q" value="{{ $filters['q'] ?? '' }}" class="form-control form-control-sm" placeholder="Name, mobile, email, ENZ-10057"></div>
            <div class="col-md-2"><label class="form-label small fw-bold text-muted">Form</label>
                <select name="source" class="form-select form-select-sm"><option value="">All forms</option>
                    @foreach($sources as $k => $label)<option value="{{ $k }}" @selected(($filters['source'] ?? '') === $k)>{{ $label }}</option>@endforeach
                </select></div>
            <div class="col-md-2"><label class="form-label small fw-bold text-muted">Lead source pool</label>
                <select name="pool" class="form-select form-select-sm"><option value="">All my pools</option>
                    @foreach($pools as $p)<option value="{{ $p->id }}" @selected(($filters['pool'] ?? '') == $p->id)>{{ $p->name }}</option>@endforeach
                </select></div>
            <div class="col-md-1"><label class="form-label small fw-bold text-muted">Assigned</label>
                <select name="assigned" class="form-select form-select-sm"><option value="">Any</option>
                    <option value="no" @selected(($filters['assigned'] ?? '') === 'no')>Not yet</option><option value="yes" @selected(($filters['assigned'] ?? '') === 'yes')>Yes</option><option value="me" @selected(($filters['assigned'] ?? '') === 'me')>To me</option>
                </select></div>
            <div class="col-md-1"><label class="form-label small fw-bold text-muted">From</label><input type="date" name="from" value="{{ $filters['from'] ?? '' }}" class="form-control form-control-sm"></div>
            <div class="col-md-1"><label class="form-label small fw-bold text-muted">To</label><input type="date" name="to" value="{{ $filters['to'] ?? '' }}" class="form-control form-control-sm"></div>
            <div class="col-md-1"><label class="form-label small fw-bold text-muted">Campaign</label><input name="campaign" value="{{ $filters['campaign'] ?? '' }}" class="form-control form-control-sm" placeholder="utm"></div>
            <div class="col-md-1 d-flex gap-1">
                @if($st)<input type="hidden" name="status" value="{{ $st }}">@endif
                <button class="btn btn-primary btn-sm w-100">Filter</button>
            </div>
        </div>
    </form>

    @php $canAssign = $isManager && $assignTo->isNotEmpty(); @endphp
    @if($canAssign)
        {{-- 4 Dec 2026 (owner): assign from the Lead Hub (admins: to any caller; managers: to themselves and their team) --}}
        <form method="POST" action="{{ route('admin.lead-hub.assign') }}" id="lh-assign-form" class="lh-assign p-2 px-3 mb-3 d-flex flex-wrap align-items-center gap-2">
            @csrf
            <span class="fw-semibold small"><span id="lh-count">0</span> ticked</span>
            <select name="staff_id" class="form-select form-select-sm" style="width:auto;min-width:220px" required>
                <option value="">Assign ticked leads to…</option>
                @foreach($assignTo as $s)<option value="{{ $s->id }}">{{ $s->name }}{{ $s->id === auth()->id() ? ' (me)' : '' }}</option>@endforeach
            </select>
            <button class="btn btn-primary btn-sm" id="lh-assign-btn" disabled><i class="fas fa-user-check me-1"></i> Assign</button>
            <span class="text-muted small">Tick leads in the list, or use "Assign" on a row. The caller sees them at the top of their calling list.</span>
        </form>
    @endif

    <div class="card border-0 shadow-sm rounded-4">
        <div class="table-responsive">
            <table class="table table-hover mb-0 lh-table">
                <thead class="table-light"><tr>
                    @if($canAssign)<th class="cb"><input type="checkbox" class="form-check-input" id="lh-all" title="Tick all on this page"></th>@endif
                    <th>Received</th><th>Student</th><th>Form &amp; page</th><th>Enquiry</th><th>Assigned to</th><th>Status</th>
                </tr></thead>
                <tbody>
                @forelse($leads as $l)
                    <tr>
                        @if($canAssign)<td class="cb">@if($l->can_assign)<input type="checkbox" class="form-check-input lh-cb" name="customer_ids[]" value="{{ $l->customer_id }}" form="lh-assign-form">@endif</td>@endif
                        <td class="text-nowrap"><div class="fw-semibold">{{ \Carbon\Carbon::parse($l->created_at)->format('d M, H:i') }}</div><div class="text-muted small">{{ \Carbon\Carbon::parse($l->created_at)->diffForHumans() }}</div><div class="text-muted small">{{ $l->ref }}</div></td>
                        <td>
                            @if($l->customer_id && $l->can_history)
                                <a href="{{ route('admin.lead-hub.student', $l->customer_id) }}" class="fw-semibold">{{ $l->student_name ?: $l->name }}</a>
                            @elseif($l->customer_id)
                                <span class="fw-semibold">{{ $l->student_name ?: $l->name }}</span>
                            @else
                                <span class="fw-semibold">{{ $l->name }}</span>
                            @endif
                            <div class="small">{{ $l->phone10 ?: $l->phone }}</div>
                            @if($l->email)<div class="small text-muted">{{ $l->email }}</div>@endif
                            @if($l->is_new_student)<span class="lh-badge lh-new">New student</span>@endif
                        </td>
                        <td>
                            <div>{{ $l->source_label }}</div>
                            <div class="small text-muted">{{ $l->pool_name }}</div>
                            @if($l->page_url)<a class="small d-inline-block text-truncate" style="max-width:240px" href="{{ $l->page_url }}" target="_blank" rel="noopener">{{ preg_replace('#^https?://[^/]+#', '', $l->page_url) ?: '/' }}</a>@endif
                            @if($l->utm_source || $l->utm_campaign)<div class="small text-muted">Campaign: {{ trim($l->utm_source . ' ' . $l->utm_campaign) }}</div>@endif
                        </td>
                        <td><div class="fw-semibold small">{{ $l->subject }}</div><div class="lh-msg">{{ $l->message }}</div></td>
                        <td class="small">{{ $l->staff_name ?: ($l->customer_id ? 'Not assigned' : '—') }}
                            @if($l->last_call_at)<div class="text-muted">Last call {{ \Carbon\Carbon::parse($l->last_call_at)->diffForHumans() }}</div>@endif
                            @if($canAssign && $l->can_assign)<div><a href="#" class="small lh-one" data-id="{{ $l->customer_id }}"><i class="fas fa-user-plus me-1"></i>{{ $l->staff_name ? 'Reassign' : 'Assign' }}</a></div>@endif</td>
                        <td>
                            {{-- 4 Dec 2026 (owner): the latest call status, linked to the lead's full history (admins, managers, the assigned caller) --}}
                            @if($l->call_status)
                                @if($l->can_history)<a class="lh-call" href="{{ route('admin.lead-hub.student', $l->customer_id) }}" title="Open this lead's history">{{ $l->call_status }} <i class="fas fa-arrow-right ms-1" style="font-size:.65rem"></i></a>
                                @else<span class="lh-call">{{ $l->call_status }}</span>@endif
                                @if($l->call_action)<div class="lh-sub">{{ $l->call_action }}</div>@endif
                                <div class="lh-sub">{{ $l->call_by ? $l->call_by . ', ' : '' }}{{ \Carbon\Carbon::parse($l->call_at)->format('d M, H:i') }}</div>
                                @if($l->call_next)<div class="lh-sub fw-semibold {{ \Carbon\Carbon::parse($l->call_next)->isPast() && !\Carbon\Carbon::parse($l->call_next)->isToday() ? 'text-danger' : 'text-primary' }}">Next call {{ \Carbon\Carbon::parse($l->call_next)->format('d M') }}</div>@endif
                            @else
                                <span class="lh-badge lh-{{ $l->hub_status }}">{{ $l->hub_status_label }}</span>
                                @if($l->can_history)<div class="lh-sub"><a href="{{ route('admin.lead-hub.student', $l->customer_id) }}">History</a></div>@endif
                            @endif
                        </td>
                    </tr>
                @empty
                    <tr><td colspan="{{ $canAssign ? 7 : 6 }}" class="text-center text-muted py-5">No enquiries match these filters.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
        @if($leads->hasPages())<div class="p-3">{{ $leads->links('pagination::bootstrap-5') }}</div>@endif
    </div>
</div>
@endsection

@if($canAssign)
@push('js')
<script>
(function () {
    var form = document.getElementById('lh-assign-form');
    var boxes = function () { return Array.prototype.slice.call(document.querySelectorAll('.lh-cb')); };
    var all = document.getElementById('lh-all');
    function refresh() {
        var n = boxes().filter(function (b) { return b.checked; }).length;
        document.getElementById('lh-count').textContent = n;
        document.getElementById('lh-assign-btn').disabled = n === 0;
        if (all) all.checked = n > 0 && n === boxes().length;
    }
    document.addEventListener('change', function (e) { if (e.target.classList && e.target.classList.contains('lh-cb')) refresh(); });
    if (all) all.addEventListener('change', function () { boxes().forEach(function (b) { b.checked = all.checked; }); refresh(); });
    // "Assign" on a row: tick only that lead and open the staff list
    document.addEventListener('click', function (e) {
        var a = e.target.closest && e.target.closest('.lh-one'); if (!a) return;
        e.preventDefault();
        boxes().forEach(function (b) { b.checked = b.value === a.dataset.id; });
        refresh();
        form.scrollIntoView({behavior: 'smooth', block: 'center'});
        var sel = form.querySelector('select'); sel.focus();
    });
    form.addEventListener('submit', function (e) {
        var n = boxes().filter(function (b) { return b.checked; }).length;
        var who = form.querySelector('select').selectedOptions[0];
        if (!n || !who || !who.value) { e.preventDefault(); return; }
        if (!confirm('Assign ' + n + ' lead' + (n === 1 ? '' : 's') + ' to ' + who.textContent.trim() + '?')) e.preventDefault();
    });
    refresh();
})();
</script>
@endpush
@endif
