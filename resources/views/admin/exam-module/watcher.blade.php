@extends('admin.layouts.master')

@section('title', 'Official Site Watcher')

@section('content')
{{-- 27 Nov 2026: Official Site Watcher (App\Services\ExamModule\Watcher\Watcher, daily command exm:watch). --}}
@php
    $who = fn ($type, $id) => ($names[$type][$id] ?? ucfirst($type) . ' #' . $id);
    $badge = ['pending' => 'warning', 'applied' => 'success', 'auto_applied' => 'success', 'rejected' => 'secondary', 'undone' => 'secondary', 'failed' => 'danger'];
    $kinds = ['date_change' => 'Date change', 'new_date' => 'New date', 'cutoff_file' => 'Cut-off / seat file', 'info' => 'Info'];
@endphp
<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Official Site Watcher</h4>
        <p class="text-muted mb-0">Reads each exam's and counselling's official website on its own schedule; the AI is asked only when a page changes.</p>
    </div>
    <a href="{{ route('admin.exam-module.exams.index') }}" class="btn btn-light border"><i class="fas fa-arrow-left me-1"></i> Exams</a>
</div>

@if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
@if(session('error'))<div class="alert alert-danger py-2">{{ session('error') }}</div>@endif

<div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body py-2 small d-flex flex-wrap gap-3 align-items-center">
    <span><b>{{ $set->enabled ? 'On' : 'Off' }}</b></span>
    <span>AI checks today: <b>{{ $aiToday }}</b> of {{ $set->max_ai_calls_per_day }}</span>
    <span>Last run: {{ $set->last_run_summary ?: 'not run yet' }}</span>
</div></div>

<ul class="nav nav-tabs mb-3">
    @foreach(['queue' => 'Waiting for approval (' . $counts['queue'] . ')', 'done' => 'Done / undo', 'sources' => 'Pages watched (' . $counts['sources'] . ')', 'notices' => 'Official notices (' . $counts['notices'] . ')', 'settings' => 'Settings'] as $k => $l)
        <li class="nav-item"><a class="nav-link {{ $tab === $k ? 'active' : '' }}" href="{{ route('admin.exam-module.watcher', ['tab' => $k]) }}">{{ $l }}</a></li>
    @endforeach
</ul>

@if(in_array($tab, ['queue', 'done']))
    <div class="card border-0 shadow-sm rounded-4"><div class="card-body p-0"><div class="table-responsive">
    <table class="table table-sm align-middle mb-0">
        <thead class="table-light"><tr><th>Found</th><th>Exam / counselling</th><th>What</th><th>Evidence (official site)</th><th>Status</th><th></th></tr></thead>
        <tbody>
        @forelse($items as $c)
            <tr>
                <td class="small text-nowrap">{{ $c->created_at?->timezone('Asia/Kolkata')->format('j M, H:i') }}</td>
                <td class="small"><b>{{ $who($c->entity_type, $c->entity_id) }}</b><br><span class="text-muted">{{ $c->entity_type }}</span></td>
                <td class="small"><span class="badge bg-light text-dark border">{{ $kinds[$c->kind] ?? $c->kind }}</span><br>{{ $c->summary }}</td>
                <td class="small" style="max-width:380px">
                    @if($c->evidence_quote)“{{ \Illuminate\Support\Str::limit($c->evidence_quote, 220) }}”<br>@endif
                    @if($c->evidence_url)<a href="{{ $c->evidence_url }}" target="_blank" rel="noopener">open source</a>@endif
                    <span class="{{ $c->quote_found ? 'text-success' : 'text-warning' }}"> · {{ $c->status_note }}</span>
                    @if($c->confidence !== null) <span class="text-muted">· AI {{ (int) round($c->confidence * 100) }}%</span>@endif
                </td>
                <td><span class="badge bg-{{ $badge[$c->status] ?? 'light' }}">{{ str_replace('_', ' ', $c->status) }}</span>
                    @if($c->decided_at)<div class="small text-muted">{{ $c->decided_at->timezone('Asia/Kolkata')->format('j M, H:i') }}</div>@endif</td>
                <td class="text-nowrap">
                    @if($c->status === 'pending')
                        <form method="POST" action="{{ route('admin.exam-module.watcher.approve', $c) }}" class="d-inline">@csrf<button class="btn btn-sm btn-success">{{ $c->kind === 'cutoff_file' ? 'Handled' : 'Approve' }}</button></form>
                        <form method="POST" action="{{ route('admin.exam-module.watcher.reject', $c) }}" class="d-inline">@csrf<button class="btn btn-sm btn-light border">Reject</button></form>
                    @elseif(in_array($c->status, ['applied', 'auto_applied']) && in_array($c->kind, ['date_change', 'new_date']))
                        <form method="POST" action="{{ route('admin.exam-module.watcher.undo', $c) }}" class="d-inline" onsubmit="return confirm('Put the old value back?')">@csrf<button class="btn btn-sm btn-outline-danger">Undo</button></form>
                    @endif
                </td>
            </tr>
        @empty
            <tr><td colspan="6" class="text-center text-muted py-4">{{ $tab === 'queue' ? 'Nothing is waiting for approval.' : 'Nothing yet.' }}</td></tr>
        @endforelse
        </tbody>
    </table></div></div></div>
    <div class="mt-2">{{ $items->links() }}</div>
@endif

@if($tab === 'sources')
    <form method="POST" action="{{ route('admin.exam-module.watcher.sources.store') }}" class="row g-2 mb-3">@csrf
        <div class="col-md-4"><select name="entity" class="form-select custom-select2" required>
            <option value="">Exam or counselling…</option>
            @foreach($entities as $type => $list)<optgroup label="{{ ucfirst($type) }}">@foreach($list as $id => $name)<option value="{{ $type }}:{{ $id }}">{{ $name }}</option>@endforeach</optgroup>@endforeach
        </select></div>
        <div class="col-md-4"><input type="url" name="url" class="form-control" placeholder="Official page, e.g. the public notices page" required></div>
        <div class="col-md-2"><input type="text" name="label" class="form-control" placeholder="Label (optional)"></div>
        <div class="col-md-2"><button class="btn btn-primary w-100">Add page</button></div>
    </form>
    <div class="card border-0 shadow-sm rounded-4"><div class="card-body p-0"><div class="table-responsive">
    <table class="table table-sm align-middle mb-0">
        <thead class="table-light"><tr><th>Exam / counselling</th><th>Page</th><th>Schedule</th><th>Next check</th><th>Last check</th><th></th></tr></thead>
        <tbody>
        @foreach($items as $s)
            <tr class="{{ $s->is_active ? '' : 'text-muted' }}">
                <td class="small"><b>{{ $who($s->entity_type, $s->entity_id) }}</b><br><span class="text-muted">{{ $s->entity_type }}</span></td>
                <td class="small" style="max-width:280px"><a href="{{ $s->url }}" target="_blank" rel="noopener">{{ \Illuminate\Support\Str::limit($s->url, 60) }}</a><br><span class="text-muted">{{ $s->label }}{{ $s->auto_added ? ' (from the official website field)' : '' }}</span></td>
                <td class="small">{{ $s->is_active ? ($s->season ?: '—') : 'switched off' }}</td>
                <td class="small text-nowrap">{{ $s->is_active ? ($s->next_check_at?->timezone('Asia/Kolkata')->format('j M, H:i') ?? 'next run') : '—' }}</td>
                <td class="small">{{ $s->last_checked_at?->timezone('Asia/Kolkata')->format('j M, H:i') ?? 'never' }}<br><span class="text-muted">{{ $s->last_status }}</span></td>
                <td class="text-nowrap">
                    <form method="POST" action="{{ route('admin.exam-module.watcher.sources.check', $s) }}" class="d-inline">@csrf<button class="btn btn-sm btn-outline-primary" title="Read now (uses one AI check if the page changed)">Check now</button></form>
                    <form method="POST" action="{{ route('admin.exam-module.watcher.sources.toggle', $s) }}" class="d-inline">@csrf<button class="btn btn-sm btn-light border">{{ $s->is_active ? 'Switch off' : 'Switch on' }}</button></form>
                    @unless($s->auto_added)<form method="POST" action="{{ route('admin.exam-module.watcher.sources.destroy', $s) }}" class="d-inline" onsubmit="return confirm('Remove this page?')">@csrf @method('DELETE')<button class="btn btn-sm btn-outline-danger">Remove</button></form>@endunless
                </td>
            </tr>
        @endforeach
        </tbody>
    </table></div></div></div>
    <div class="mt-2">{{ $items->links() }}</div>
@endif

@if($tab === 'notices')
    <p class="small text-muted">Visible notices show on the exam / counselling page under "Latest official updates". A notice is shown automatically only when its link is on the official page and its title is written there.</p>
    <div class="card border-0 shadow-sm rounded-4"><div class="card-body p-0"><div class="table-responsive">
    <table class="table table-sm align-middle mb-0">
        <thead class="table-light"><tr><th>Date</th><th>Exam / counselling</th><th>Notice</th><th>Type</th><th>On website</th><th></th></tr></thead>
        <tbody>
        @forelse($items as $n)
            <tr>
                <td class="small text-nowrap">{{ $n->notice_date?->format('j M Y') ?? $n->created_at->format('j M Y') }}</td>
                <td class="small"><b>{{ $who($n->entity_type, $n->entity_id) }}</b></td>
                <td class="small"><a href="{{ $n->url }}" target="_blank" rel="noopener">{{ $n->title }}</a>@unless($n->title_found)<span class="text-warning"> · title not found word for word</span>@endunless</td>
                <td class="small">{{ str_replace('_', ' ', $n->kind) }}</td>
                <td>{!! $n->is_visible ? '<span class="badge bg-success">shown</span>' : '<span class="badge bg-secondary">hidden</span>' !!}</td>
                <td><form method="POST" action="{{ route('admin.exam-module.watcher.notices.toggle', $n) }}">@csrf<button class="btn btn-sm btn-light border">{{ $n->is_visible ? 'Hide' : 'Show' }}</button></form></td>
            </tr>
        @empty
            <tr><td colspan="6" class="text-center text-muted py-4">No notices found yet.</td></tr>
        @endforelse
        </tbody>
    </table></div></div></div>
    <div class="mt-2">{{ $items->links() }}</div>
@endif

@if($tab === 'settings')
    <form method="POST" action="{{ route('admin.exam-module.watcher.settings') }}" class="card border-0 shadow-sm rounded-4"><div class="card-body">@csrf
        <div class="form-check form-switch mb-3"><input class="form-check-input" type="checkbox" name="enabled" value="1" id="w-on" @checked($set->enabled)><label class="form-check-label fw-bold" for="w-on">Watcher on</label></div>
        <div class="row g-3">
            <div class="col-md-3"><label class="form-label">AI engine</label><select name="engine" class="form-select">
                <option value="claude" @selected($set->engine === 'claude')>Claude (Gemini as backup)</option>
                <option value="gemini" @selected($set->engine === 'gemini')>Gemini (Claude as backup)</option></select></div>
            <div class="col-md-3"><label class="form-label">Claude model</label><input type="text" name="claude_model" value="{{ $set->claude_model }}" class="form-control">
                <div class="form-text">claude-sonnet-5-5 (default) costs about half of claude-opus-5-5.</div></div>
            <div class="col-md-3"><label class="form-label">Most AI checks per day</label><input type="number" name="max_ai_calls_per_day" value="{{ $set->max_ai_calls_per_day }}" min="0" max="500" class="form-control">
                <div class="form-text">One check per changed page. Unchanged pages cost nothing.</div></div>
            <div class="col-md-3"><label class="form-label">Lowest AI confidence for automatic changes</label><input type="number" step="0.01" min="0.5" max="1" name="min_confidence" value="{{ $set->min_confidence }}" class="form-control"></div>
        </div>
        <hr>
        <div class="form-check form-switch mb-2"><input class="form-check-input" type="checkbox" name="auto_apply_dates" value="1" id="w-dates" @checked($set->auto_apply_dates)>
            <label class="form-check-label" for="w-dates"><b>Apply verified date changes automatically</b> — only when the exact words with the date are on the official page (or a second AI finds the same words in the official PDF). Everything else waits for approval.</label></div>
        <div class="form-check form-switch mb-3"><input class="form-check-input" type="checkbox" name="auto_publish_notices" value="1" id="w-notices" @checked($set->auto_publish_notices)>
            <label class="form-check-label" for="w-notices"><b>Show official notices automatically</b> — only when the link is on the official page and the title is written there.</label></div>
        <div class="row g-3"><div class="col-md-4"><label class="form-label">Email a summary to (optional)</label><input type="email" name="notify_email" value="{{ $set->notify_email }}" class="form-control"></div></div>
        <p class="small text-muted mt-3 mb-2">Schedule (automatic, from each exam's / counselling's dates): exams daily while a step is open or within 3 weeks, every 3 days when the next step is 3-8 weeks away, weekly otherwise, every 14 days after the cycle; counsellings asleep until a week before their exam result, daily while rounds run, every 2 days for 30 days after the last round (cut-off lists), then monthly. New cut-off / seat-matrix files are listed for the team to import.</p>
        <button class="btn btn-primary">Save settings</button>
    </div></form>
@endif
@endsection
