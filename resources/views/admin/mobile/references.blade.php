@extends('admin.mobile.layout')
@section('title', 'References · Enrollzy Calling')

{{-- 30 Nov 2026: student references saved from calls (App\Support\Calling\LeadReferences) --}}
@section('content')
<header class="top slim">
    <div class="row1">
        <div class="backbar">
            <a href="{{ route('admin.mobile.more') }}" aria-label="Back">@include('admin.mobile._icon', ['i' => 'back', 's' => 20])</a>
            <h1>{{ $many ? 'Team references' : 'My references' }}</h1>
        </div>
        <span class="rolepill">{{ $rows->total() }}</span>
    </div>
</header>

<main class="wrap">
    <p class="small muted" style="text-align:center;margin:0 0 12px">Add a reference from a student's page or the Save status page. The student gets a commission when the reference takes admission.</p>
    @if($rows->count())
        <div class="list">
            @foreach($rows as $r)
                @php [$cl, $ck] = \App\Support\Calling\LeadReferences::commissionLabel($r); @endphp
                <a href="{{ $r->customer_id ? route('admin.mobile.lead', $r->customer_id) : '#' }}" class="item">
                    <div class="av" style="background:#ecfdf5;color:#047857">@include('admin.mobile._icon', ['i' => 'team', 's' => 18])</div>
                    <div class="tx">
                        <b>{{ $r->name }}</b>
                        <span>From {{ \App\Support\CallingApp\MobileData::nice($r->referrer_name) }} · {{ \Carbon\Carbon::parse($r->created_at)->format('d M') }}{{ $many && $r->staff_name ? ' · ' . $r->staff_name : '' }}</span>
                        <span>{{ $r->last_status ?: 'Not called yet' }}{{ $r->was_existing ? ' · already in CRM' : '' }}{{ $r->status === 'admitted' && $r->org_name ? ' · ' . $r->org_name : '' }}</span>
                    </div>
                    <em class="chip c-{{ $ck }}" style="font-style:normal">{{ $cl }}</em>
                </a>
            @endforeach
        </div>
        @if($rows->hasMorePages())
            <a href="{{ $rows->nextPageUrl() }}" class="btn btn-ghost" style="width:100%;margin-top:12px">Show more</a>
        @endif
    @else
        <div class="card empty">@include('admin.mobile._icon', ['i' => 'team', 's' => 34, 'c' => 'muted'])<b>No references yet</b>Ask students on calls if a friend needs admission help.</div>
    @endif
    <div style="height:10px"></div>
</main>
@endsection
