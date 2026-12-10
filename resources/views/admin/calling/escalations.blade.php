@extends('admin.layouts.master')

@section('title', 'Escalations')

{{-- 2 Dec 2026 (owner): escalations as live threads (EscalationController). Open = raised by me or sent to me; History = search + dates. --}}
@section('content')
@include('admin.calling._styles')
<style>
    .esc-item { display: block; padding: 11px 4px; border-bottom: 1px solid var(--line); color: inherit; }
    .esc-item:hover { background: #f7faff; text-decoration: none; }
    .esc-item .dot-new { display: inline-block; width: 8px; height: 8px; border-radius: 50%; background: #e11d48; margin-right: 6px; vertical-align: middle; }
    .esc-filter { display: flex; flex-wrap: wrap; gap: 10px; align-items: flex-end; }
    .esc-filter label { font-size: 11.5px; color: var(--muted); display: block; margin-bottom: 2px; font-weight: 600; }
    .esc-filter input, .esc-filter select { border: 1px solid var(--line); border-radius: 8px; padding: 6px 9px; font-size: 13px; background: #fff; }
</style>
<div class="cc">
    <div class="top">
        <div><h1>Escalations</h1><div class="sub">Talk it through with your team: both of you see every comment. Close it when it is done.</div></div>
        <div class="grow"></div>
        <div class="seg">
            <a href="{{ route('admin.calling.escalations.index') }}" class="{{ $tab === 'open' ? 'on' : '' }}">Open ({{ $open->count() }})</a>
            <a href="{{ route('admin.calling.escalations.index', ['tab' => 'history']) }}" class="{{ $tab === 'history' ? 'on' : '' }}">History</a>
        </div>
    </div>

    @if($tab === 'open')
        <div class="card">
            <div class="hd"><h3>🚨 Open escalations</h3><span class="muted sm">{{ $open->count() }}</span></div>
            <div class="bd">
                @forelse($open as $e)
                    @include('admin.calling._esc_row', ['e' => $e, 'new' => !empty($unread[$e->id])])
                @empty
                    <div class="empty">No open escalations. Escalate a lead from its call form ("Escalate to my team lead").</div>
                @endforelse
            </div>
        </div>
    @else
        <div class="card">
            <div class="bd">
                <form method="GET" class="esc-filter" id="escFilter">
                    <input type="hidden" name="tab" value="history">
                    <div style="flex:1 1 220px"><label>Search</label><input type="search" name="q" value="{{ $q }}" placeholder="Student name, CRM id or words in the escalation" style="width:100%"></div>
                    <div>
                        <label>Raised between</label>
                        <input type="date" name="from" id="esc_from" value="{{ $from }}"> → <input type="date" name="to" id="esc_to" value="{{ $to }}">
                        @include('admin.partials._date_quick', ['from' => 'esc_from', 'to' => 'esc_to'])
                    </div>
                    <div><label>Show</label>
                        <select name="state">
                            @foreach(['all' => 'Open and closed', 'open' => 'Open only', 'closed' => 'Closed only'] as $k => $l)<option value="{{ $k }}" @selected($state === $k)>{{ $l }}</option>@endforeach
                        </select>
                    </div>
                    <div><button class="btn pri" type="submit">Search</button></div>
                </form>
            </div>
        </div>
        <div class="card">
            <div class="hd"><h3>📚 History</h3><span class="muted sm">{{ $history->total() }} found</span></div>
            <div class="bd">
                @forelse($history as $e)
                    @include('admin.calling._esc_row', ['e' => $e, 'new' => false])
                @empty
                    <div class="empty">No escalation matches.</div>
                @endforelse
                <div class="mt-2">{{ $history->links() }}</div>
            </div>
        </div>
    @endif
</div>
@endsection
