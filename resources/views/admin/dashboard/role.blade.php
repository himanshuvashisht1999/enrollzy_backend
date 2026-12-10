@extends('admin.layouts.master')

@section('title', 'Dashboard')

@push('css')
<style>
    .rd-head { background: linear-gradient(120deg, #0d6efd 0%, #3bc0c3 100%); color: #fff; border-radius: 18px; padding: 22px 24px; }
    .rd-head h4 { margin: 0; font-weight: 700; }
    .rd-head .rd-role { background: rgba(255,255,255,.2); border-radius: 20px; padding: 3px 12px; font-size: .78rem; font-weight: 600; }
    .rd-quick { display: flex; flex-wrap: wrap; gap: 8px; margin-top: 14px; }
    .rd-quick a { background: rgba(255,255,255,.16); color: #fff; text-decoration: none; border-radius: 20px; padding: 6px 13px; font-size: .82rem; font-weight: 500; }
    .rd-quick a:hover { background: rgba(255,255,255,.3); }
    .rd-quick a.rd-main { background: #fff; color: #0d6efd; font-weight: 700; }
    .rd-group { margin-top: 22px; }
    .rd-group-title { font-size: .76rem; text-transform: uppercase; letter-spacing: .06em; color: #6c757d; font-weight: 700; margin-bottom: 8px; }
    .rd-tiles { display: grid; gap: 12px; }
    .rd-n1 { grid-template-columns: 1fr; } .rd-n2 { grid-template-columns: repeat(2, 1fr); }
    .rd-n3 { grid-template-columns: repeat(3, 1fr); } .rd-n4 { grid-template-columns: repeat(4, 1fr); }
    .rd-tile { display: flex; gap: 12px; align-items: center; background: #fff; border: 1px solid #edf0f3; border-radius: 14px; padding: 14px 16px; text-decoration: none; color: inherit; transition: box-shadow .15s, transform .15s; }
    a.rd-tile:hover { box-shadow: 0 6px 18px rgba(0,0,0,.06); transform: translateY(-2px); }
    .rd-ic { width: 42px; height: 42px; border-radius: 12px; display: flex; align-items: center; justify-content: center; flex: none; }
    .rd-val { font-size: 1.45rem; font-weight: 700; line-height: 1.1; }
    .rd-lbl { font-size: .8rem; color: #6c757d; }
    .rd-sub { font-size: .72rem; color: #98a2b3; }
    .rd-panels { display: grid; grid-template-columns: repeat(2, 1fr); gap: 16px; margin-top: 22px; }
    .rd-panels > .rd-wide { grid-column: 1 / -1; }
    .rd-panel { background: #fff; border: 1px solid #edf0f3; border-radius: 16px; padding: 16px 18px; }
    .rd-panel h6 { font-weight: 700; margin: 0; }
    .rd-list { list-style: none; padding: 0; margin: 10px 0 0; max-height: 330px; overflow: auto; }
    .rd-list li { display: flex; justify-content: space-between; align-items: center; gap: 10px; padding: 9px 0; border-bottom: 1px solid #f3f4f6; }
    .rd-list li:last-child { border-bottom: 0; }
    .rd-list .t { font-weight: 600; font-size: .88rem; }
    .rd-list .m { font-size: .76rem; color: #6c757d; }
    @media (max-width: 991px) { .rd-n4 { grid-template-columns: repeat(2, 1fr); } .rd-panels { grid-template-columns: 1fr; } }
    @media (max-width: 576px) {
        .rd-n3, .rd-n1 { grid-template-columns: 1fr; } .rd-n2, .rd-n4 { grid-template-columns: repeat(2, 1fr); }
        .rd-head { text-align: center; } .rd-quick { justify-content: center; }
        .rd-tile { flex-direction: column; text-align: center; }
        .rd-panel { text-align: center; } .rd-list li { flex-direction: column; }
    }
</style>
@endpush

@section('content')
<div class="container-fluid">
    @php
        $h = (int) now()->format('G');
        $hello = $h < 12 ? 'Good morning' : ($h < 17 ? 'Good afternoon' : 'Good evening');
        $me = auth()->user();
        $tabs = rescue(fn () => (new \App\Support\Dashboard\StaffDashboards($me))->tabs(), [], false);
    @endphp
    @include('admin.dashboard._tabs', ['tabs' => $tabs, 'tab' => 'overview'])

    <div class="rd-head">
        <div class="d-flex flex-wrap justify-content-between align-items-center gap-2">
            <div>
                <h4>{{ $hello }}, {{ \Illuminate\Support\Str::before($me->name ?? 'there', ' ') }}</h4>
                <div class="small opacity-75">{{ now()->format('l, d F Y') }}</div>
            </div>
            <div class="d-flex align-items-center gap-2 flex-wrap">
                <span class="rd-role">{{ $d['profile'] === 'admin' ? 'Business overview' : $d['roleLabel'] . ' dashboard' }}</span>
            </div>
        </div>
        @if($d['quick'])
            <div class="rd-quick">
                @foreach($d['quick'] as $q)
                    <a href="{{ $q['url'] }}" class="{{ $q['label'] === 'Calling monitor' || ($loop->first && $d['profile'] !== 'admin') ? 'rd-main' : '' }}"><i class="fas {{ $q['icon'] }} me-1"></i>{{ $q['label'] }}</a>
                @endforeach
            </div>
        @endif
    </div>

    {{-- 2 Dec 2026: daily calls reports the callers submitted (the report accounts only) --}}
    @if(\App\Support\Calling\DailyCallReport::submitReady() && \App\Support\Calling\DailyCallReport::isRecipient($me ?? auth()->user()))
        <div class="card mb-3"><div class="card-body"><h6 class="fw-bold mb-2">📊 Daily calls reports · today</h6>@include('admin.calling._report_inbox', ['inbox' => \App\Support\Calling\DailyCallReport::inbox(\Carbon\Carbon::today()), 'compact' => true])</div></div>
    @endif

    @foreach($d['kpiGroups'] as $group => $tiles)
        <div class="rd-group">
            <div class="rd-group-title">{{ $group }}</div>
            <div class="rd-tiles rd-n{{ min(4, count($tiles)) }}">
                @foreach($tiles as $k)
                    @php $tag = $k['url'] ? 'a' : 'div'; @endphp
                    <{{ $tag }} class="rd-tile" @if($k['url']) href="{{ $k['url'] }}" @endif>
                        <div class="rd-ic bg-{{ $k['tone'] }}-subtle text-{{ $k['tone'] }}"><i class="fas {{ $k['icon'] }}"></i></div>
                        <div>
                            <div class="rd-val">{{ $k['value'] }}</div>
                            <div class="rd-lbl">{{ $k['label'] }}</div>
                            @if(!empty($k['sub']))<div class="rd-sub">{{ $k['sub'] }}</div>@endif
                        </div>
                    </{{ $tag }}>
                @endforeach
            </div>
        </div>
    @endforeach

    <div class="mt-4">
        @include('admin.dashboard._attendance')
    </div>

    @php $panels = $d['panels']; $odd = count($panels) % 2 === 1; @endphp
    @if($panels)
        <div class="rd-panels">
            @foreach($panels as $p)
                <div class="rd-panel {{ $odd && $loop->last ? 'rd-wide' : '' }}">
                    <div class="d-flex justify-content-between align-items-center gap-2 flex-wrap">
                        <h6><i class="fas {{ $p['icon'] }} me-2 text-primary"></i>{{ $p['title'] }}
                            @isset($p['total'])<span class="badge bg-danger rounded-pill ms-1">{{ $p['total'] }}</span>@endisset
                        </h6>
                        @if($p['url'])<a href="{{ $p['url'] }}" class="small text-decoration-none">Open <i class="fas fa-arrow-right ms-1"></i></a>@endif
                    </div>
                    <ul class="rd-list">
                        @forelse($p['items'] as $i)
                            <li>
                                <div>
                                    @if($i['url'])<a href="{{ $i['url'] }}" class="t text-decoration-none">{{ $i['text'] }}</a>@else<span class="t">{{ $i['text'] }}</span>@endif
                                    @if($i['meta'])<div class="m">{{ $i['meta'] }}</div>@endif
                                </div>
                                @if($i['badge'])<span class="badge rounded-pill bg-{{ $i['badge'][1] }}-subtle text-{{ $i['badge'][1] === 'dark' ? 'dark' : $i['badge'][1] }}">{{ $i['badge'][0] }}</span>@endif
                            </li>
                        @empty
                            <li class="text-muted small justify-content-center">{{ $p['empty'] }}</li>
                        @endforelse
                    </ul>
                </div>
            @endforeach
        </div>
    @endif

    <div class="text-center mt-4 mb-2 small"><a href="{{ route('admin.dashboard', ['view' => 'classic']) }}" class="text-muted">Old dashboard</a></div>
</div>
@endsection
