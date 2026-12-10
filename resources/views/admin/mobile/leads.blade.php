@extends('admin.mobile.layout')
@section('title', 'Leads · Enrollzy Calling')

{{-- 30 Nov 2026: the laptop Calling Dashboard's tabs, order and filters (MobileData::crmLists), plus Important and "Called you" --}}
@push('css')
<style>
.flt{background:var(--card);border-radius:var(--r);box-shadow:var(--sh);margin-bottom:12px}
.flt summary{list-style:none;display:flex;align-items:center;justify-content:space-between;padding:13px 15px;font-weight:800;cursor:pointer}
.flt summary::-webkit-details-marker{display:none}
.flt .body{padding:0 15px 15px;display:grid;grid-template-columns:1fr 1fr;gap:10px}
.flt label{display:block;font-size:12px;font-weight:800;color:var(--muted);margin-bottom:4px}
.flt .full{grid-column:1/-1}
.flt .inp{width:100%;border:1.5px solid var(--line);border-radius:12px;padding:10px 11px;font:inherit;font-size:14px;background:#fff;color:var(--ink)}
.flt .chk{display:flex;align-items:center;gap:8px;font-weight:700;font-size:14px}
.flt .chk input{width:20px;height:20px}
.range{font-size:12.5px;color:var(--muted);text-align:center;margin:-4px 0 10px}
.sub{display:flex;gap:6px;flex-wrap:wrap;margin:-2px 0 12px}
.sub a{font-size:12.5px;font-weight:700;padding:6px 11px;border-radius:999px;background:#fff;border:1.5px solid var(--line);color:#334155}
.sub a.on{border-color:var(--brand);color:var(--brand);background:var(--soft)}
</style>
@endpush

@section('content')
@php
    $keep = array_filter($f, fn ($v) => $v !== null && $v !== '');
    $link = fn ($extra) => route('admin.mobile.leads', array_merge($keep, ['tab' => $ltab], $extra));
    $counts = ['queue' => $lists['counts']['queue'], 'team' => $lists['counts']['team'], 'done' => $lists['counts']['done'], 'important' => count($important), 'referred' => count($referred)];
    $canCall = $ltab !== 'team';
@endphp
<header class="top slim">
    <div class="row1">
        <div class="backbar"><h1>Leads</h1></div>
        <span class="rolepill">{{ \Carbon\Carbon::parse($lists['start'])->format('d M') }} – {{ \Carbon\Carbon::parse($lists['end'])->format('d M') }}</span>
    </div>
</header>

<main class="wrap">
    {{-- search every student I may open, any date (name, CRM id or last 4+ digits of the number) --}}
    <form method="GET" style="display:flex;gap:8px;margin-bottom:12px">
        <input type="search" name="q" value="{{ $search }}" placeholder="Search all my students: name or last digits" enterkeyhint="search"
            style="flex:1;border:1.5px solid var(--line);border-radius:14px;padding:12px 13px;font:inherit;font-size:15px;background:#fff">
        @if($search !== '')<a href="{{ route('admin.mobile.leads') }}" class="btn btn-ghost">Clear</a>@else<button class="btn btn-primary" style="width:auto">Search</button>@endif
    </form>

    @if($search !== '')
        <div class="sec" style="margin-top:4px"><h2>Results for “{{ $search }}” <span class="muted small">({{ $total }})</span></h2></div>
        @if($rows)
            <div class="list">@foreach($rows as $l)@include('admin.mobile._lead_row', ['l' => $l, 'canCall' => true, 'showStaff' => $role !== 'telecaller'])@endforeach</div>
            <p class="small muted" style="text-align:center;margin-top:8px">Tap a student, then Save status.</p>
        @else
            <div class="card empty"><b>No student found</b>Try part of the name, or the last 4 digits of the number.</div>
        @endif
    @else
    <nav class="seg">
        @foreach($tabs as $k => $label)
            <a href="{{ route('admin.mobile.leads', array_merge($keep, ['tab' => $k])) }}" class="{{ $ltab === $k ? 'on' : '' }}">{{ $label }} <em>{{ $counts[$k] }}</em></a>
        @endforeach
        @if($callbacks)
            <a href="#cb" style="background:var(--bad);color:#fff">Called you <em style="background:rgba(255,255,255,.25)">{{ count($callbacks) }}</em></a>
        @endif
    </nav>
    {{-- 2 Dec 2026 (owner): one-tap date ranges (same as the laptop): 3 months · This month · This week · Today --}}
    @php
        $dqToday = now()->toDateString();
        $dqRanges = ['3 months' => [now()->subMonthsNoOverflow(3)->addDay()->toDateString(), $dqToday], 'This month' => [now()->startOfMonth()->toDateString(), $dqToday],
            'This week' => [now()->startOfWeek(\Carbon\Carbon::MONDAY)->toDateString(), $dqToday], 'Today' => [$dqToday, $dqToday]];
        $dqFrom = substr((string) $lists['start'], 0, 10); $dqTo = substr((string) $lists['end'], 0, 10);
    @endphp
    <nav class="seg" style="margin-top:-4px" aria-label="Date range">
        @foreach($dqRanges as $dqLabel => [$dqS, $dqE])
            <a href="{{ $link(['start_date' => $dqS, 'end_date' => $dqE]) }}" class="{{ $dqFrom === $dqS && $dqTo === $dqE ? 'on' : '' }}" style="padding:7px 12px;font-size:12.5px">{{ $dqLabel }}</a>
        @endforeach
    </nav>

    <details class="flt" {{ $filtered ? 'open' : '' }}>
        <summary>
            <span>@include('admin.mobile._icon', ['i' => 'filter', 's' => 18]) Filters @if($filtered)<em class="chip c-brand" style="font-style:normal;margin-left:6px">on</em>@endif</span>
            <span class="small muted">same as the laptop</span>
        </summary>
        <form method="GET" class="body">
            <input type="hidden" name="tab" value="{{ $ltab }}">
            <div class="full">
                <label>Name, phone or ID</label>
                <input class="inp" name="filter_name" value="{{ $f['filter_name'] ?? '' }}" placeholder="Search">
            </div>
            <div class="full">
                <label>Call status</label>
                <select class="inp" name="call_status_id">
                    <option value="">Any</option>
                    <option value="unattempted" @selected(($f['call_status_id'] ?? '') === 'unattempted')>Not called yet (new + reassigned)</option>
                    <option value="new" @selected(($f['call_status_id'] ?? '') === 'new')>New leads</option>
                    <option value="reassigned" @selected(($f['call_status_id'] ?? '') === 'reassigned')>Reassigned leads</option>
                    <option value="all" @selected(($f['call_status_id'] ?? '') === 'all')>Any status (called)</option>
                    @foreach($statuses as $s)
                        <option value="{{ $s->id }}" @selected((string) ($f['call_status_id'] ?? '') === (string) $s->id)>{{ ucwords(strtolower($s->name)) }}</option>
                    @endforeach
                </select>
            </div>
            <div>
                <label>Category</label>
                <select class="inp" name="category">
                    <option value="">Any</option>
                    @foreach($categories as $cat)<option value="{{ $cat->id }}" @selected((string) ($f['category'] ?? '') === (string) $cat->id)>{{ $cat->name }}</option>@endforeach
                </select>
            </div>
            <div>
                <label>City</label>
                <input class="inp" name="city" list="ezCities" value="{{ $f['city'] ?? '' }}" placeholder="Any">
                <datalist id="ezCities">@foreach($cities as $cityName)<option value="{{ $cityName }}">@endforeach</datalist>
            </div>
            <div>
                <label>From</label>
                <input class="inp" type="date" name="start_date" value="{{ $f['start_date'] ?? $lists['start'] }}">
            </div>
            <div>
                <label>To</label>
                <input class="inp" type="date" name="end_date" value="{{ $f['end_date'] ?? $lists['end'] }}">
            </div>
            @if($people->count())
                <div class="full">
                    <label>Team member</label>
                    <select class="inp" name="staff_id">
                        <option value="">{{ $lists['isTop'] ? 'Whole team' : 'Me (my own leads)' }}</option>
                        @if(!$lists['isTop'])<option value="all" @selected(($f['staff_id'] ?? '') === 'all')>Me + my team</option>@endif
                        @foreach($people as $p)<option value="{{ $p->id }}" @selected((string) ($f['staff_id'] ?? '') === (string) $p->id)>{{ $p->name }}</option>@endforeach
                    </select>
                </div>
            @endif
            <label class="chk full"><input type="checkbox" name="important" value="1" @checked(!empty($f['important']))> <span>★ Important leads only</span></label>
            <button class="btn btn-primary" type="submit">Apply</button>
            <a class="btn btn-ghost" href="{{ route('admin.mobile.leads', ['tab' => $ltab]) }}">Clear</a>
        </form>
    </details>

    @if($ltab === 'queue')
        @php $subs = ['due_today' => 'Due today', 'overdue' => 'Overdue', 'reassigned' => 'Reassigned', 'new' => 'New']; @endphp
        <div class="sub">
            <a href="{{ $link(['type' => null]) }}" class="{{ !$type ? 'on' : '' }}">All {{ $lists['counts']['queue'] }}</a>
            @foreach($subs as $k => $label)
                @if($lists['counts'][$k])<a href="{{ $link(['type' => $k]) }}" class="{{ $type === $k ? 'on' : '' }}">{{ $label }} {{ $lists['counts'][$k] }}</a>@endif
            @endforeach
        </div>
    @elseif($ltab === 'done')
        <p class="range">Called between {{ \Carbon\Carbon::parse($lists['start'])->format('d M') }} and {{ \Carbon\Carbon::parse($lists['end'])->format('d M') }} · latest call per student</p>
    @elseif($ltab === 'team')
        <p class="range">Given to your team, not called yet since it was given</p>
    @elseif($ltab === 'important')
        <p class="range">Marked ★ important on the call form (yours{{ $role === 'telecaller' ? '' : ' and your team\'s' }})</p>
    @elseif($ltab === 'referred')
        <p class="range">Students given as a reference (yours{{ $role === 'telecaller' ? '' : ' and your team\'s' }}): not called yet first. Call, then save the status as for any lead.</p>
    @endif

    @if($rows)
        <div class="list">
            @foreach($rows as $l)
                @include('admin.mobile._lead_row', ['l' => $l, 'canCall' => $canCall, 'showStaff' => $ltab !== 'queue' && $role !== 'telecaller'])
            @endforeach
        </div>
        @if($total > count($rows))
            <a class="btn btn-ghost" style="width:100%;margin-top:10px" href="{{ $link(['type' => $type, 'more' => (int) request('more', 1) + 1]) }}">Show more ({{ count($rows) }} of {{ $total }})</a>
        @endif
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'check', 's' => 34, 'c' => 'muted'])<b>Nothing here</b>{{ $filtered ? 'No leads match these filters.' : 'No leads in this list right now.' }}</div>
    @endif

    @if($callbacks)
        <div class="sec" id="cb"><h2>Students who called you</h2></div>
        <div class="list">@foreach($callbacks as $l)@include('admin.mobile._lead_row', ['l' => $l, 'canCall' => true])@endforeach</div>
    @endif
    @endif
    <div style="height:10px"></div>
</main>
@endsection
