@extends('admin.mobile.layout')
@section('title', 'More · Enrollzy Calling')

@section('content')
<header class="top slim">
    <div class="backbar"><h1>More</h1></div>
</header>

<main class="wrap">
    <div class="card" style="display:flex;align-items:center;gap:14px">
        <div class="av" style="width:54px;height:54px;border-radius:18px;font-size:19px">{{ \App\Support\CallingApp\MobileData::initials($me->name) }}</div>
        <div>
            <b style="font-size:17px">{{ $me->name }}</b>
            <div class="small muted">{{ ['telecaller' => 'Caller', 'teamlead' => 'Calling manager', 'admin' => 'Admin'][$role] ?? $me->role }}</div>
        </div>
    </div>

    <div class="sec"><h2>This phone</h2></div>
    <div class="list">
        <div class="item">
            <div class="av {{ $device && $device->isOnline() ? 't-ok' : 't-warn' }}">@include('admin.mobile._icon', ['i' => 'phone', 's' => 18])</div>
            <div class="tx">
                <b>{{ $device ? ($device->name ?: 'Android phone') : 'No phone linked' }}</b>
                <span>{{ $device ? ($device->isOnline() ? 'Taking calls' : 'Offline: open the app, switch on Take calls') : 'Link your phone in the Calling App' }}</span>
            </div>
        </div>
        @if($inApp)
            <a href="javascript:EzApp.openSettings()" class="item">
                <div class="av">@include('admin.mobile._icon', ['i' => 'gear', 's' => 18])</div>
                <div class="tx"><b>Phone settings</b><span>Take calls, SIMs, permissions</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
        @endif
        {{-- 7 Dec 2026 (owner): tap to see today's calls per SIM; admins change the limits here --}}
        @php
            $limFull = collect($simsToday)->contains(fn ($s) => $s['n'] >= $config['sim_daily_limit']);
            $limOpen = $errors->has('sim_daily_limit') || $errors->has('lead_daily_attempts');
        @endphp
        <a href="javascript:void(0)" class="item" onclick="var p=document.getElementById('ezLimits'),o=p.style.display==='none';p.style.display=o?'block':'none';this.querySelector('.ez-chev').style.transform=o?'rotate(90deg)':''">
            <div class="av {{ $limFull ? 't-bad' : 't-brand' }}">@include('admin.mobile._icon', ['i' => 'calendar', 's' => 18])</div>
            <div class="tx"><b>Daily limits{{ $limFull ? ' · a SIM is full' : '' }}</b><span>{{ $config['sim_daily_limit'] }} calls per SIM · {{ $config['lead_daily_attempts'] }} tries per student</span></div>
            <span class="ez-chev" style="display:inline-flex;transition:transform .15s;{{ $limOpen ? 'transform:rotate(90deg)' : '' }}">@include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])</span>
        </a>
        <div id="ezLimits" class="item" style="display:{{ $limOpen ? 'block' : 'none' }}">
            <div class="small muted" style="margin-bottom:6px;font-weight:700">Calls made today from this phone</div>
            @forelse($simsToday as $s)
                @php $full = $s['n'] >= $config['sim_daily_limit']; @endphp
                <div style="display:flex;justify-content:space-between;padding:4px 0">
                    <span>{{ $s['name'] }}</span>
                    <b style="color:{{ $full ? 'var(--bad)' : 'inherit' }}">{{ $s['n'] }} / {{ $config['sim_daily_limit'] }}{{ $full ? ' · full' : '' }}</b>
                </div>
            @empty
                <div class="small muted">No phone linked, so no calls counted yet.</div>
            @endforelse
            @if($limFull)
                <div class="small" style="color:var(--bad);margin-top:4px">A full SIM cannot make app calls until midnight{{ $isTop ? ', unless you raise the limit below' : '. Use your other SIM, or ask an admin to raise the limit' }}.</div>
            @endif
            @if($isTop)
                <form method="POST" action="{{ route('admin.mobile.limits') }}" style="margin-top:12px">
                    @csrf
                    <div style="display:flex;gap:10px">
                        <label style="flex:1" class="small"><b>Calls a day per SIM</b>
                            <input type="number" name="sim_daily_limit" min="1" max="500" required value="{{ old('sim_daily_limit', $config['sim_daily_limit']) }}"
                                   style="width:100%;margin-top:4px;padding:11px;border:1px solid var(--line);border-radius:12px;font:inherit;font-size:16px">
                        </label>
                        <label style="flex:1" class="small"><b>Tries a day per student</b>
                            <input type="number" name="lead_daily_attempts" min="1" max="20" required value="{{ old('lead_daily_attempts', $config['lead_daily_attempts']) }}"
                                   style="width:100%;margin-top:4px;padding:11px;border:1px solid var(--line);border-radius:12px;font:inherit;font-size:16px">
                        </label>
                    </div>
                    @if($limOpen)
                        <div class="small" style="color:var(--bad);margin-top:6px">{{ $errors->first('sim_daily_limit') ?: $errors->first('lead_daily_attempts') }}</div>
                    @endif
                    <div class="small muted" style="margin:8px 0 10px">Applies to every phone. About 80–120 calls a day per SIM keeps SIMs from being marked as spam.</div>
                    <button class="btn btn-primary" type="submit">Save limits</button>
                </form>
            @else
                <div class="small muted" style="margin-top:8px">Only admins can change these limits.</div>
            @endif
        </div>
    </div>

    <div class="sec"><h2>CRM</h2></div>
    <div class="list">
        <a href="{{ url('admin/dashboard') }}" class="item">
            <div class="av">@include('admin.mobile._icon', ['i' => 'laptop', 's' => 18])</div>
            <div class="tx"><b>Full CRM</b><span>The laptop version of every page</span></div>
            @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
        </a>
        @php $pnHandle = \App\Support\Calling\LeadPunch::canHandle($me); @endphp
        @if(\App\Support\Calling\LeadPunch::ready())
            <a href="{{ route('admin.mobile.punches') }}" class="item">
                <div class="av" style="background:#f3e8ff;color:#7c3aed">@include('admin.mobile._icon', ['i' => 'send', 's' => 18])</div>
                <div class="tx"><b>{{ $pnHandle ? 'Punch requests' : 'My punch requests' }}</b><span>{{ $pnHandle ? 'Leads callers asked you to punch' : 'Leads you sent to punch: waiting or punched' }}</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
        @endif
        @if(\App\Support\Calling\Escalations::ready())
            {{-- 2 Dec 2026: escalations as threads --}}
            @php $escOpen = app(\App\Support\Calling\Escalations::class)->open(auth()->user())->count(); @endphp
            <a href="{{ route('admin.mobile.escalations') }}" class="item">
                <div class="av" style="background:#fff1f2;color:#be123c">@include('admin.mobile._icon', ['i' => 'fire', 's' => 18])</div>
                <div class="tx"><b>Escalations</b><span>{{ $escOpen ? $escOpen . ' open: talk it through with your team' : 'Leads you escalated or that came to you' }}</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
        @endif
        @if(\App\Support\Calling\LeadReferences::ready())
            {{-- 30 Nov 2026: student references --}}
            <a href="{{ route('admin.mobile.references') }}" class="item">
                <div class="av" style="background:#ecfdf5;color:#047857">@include('admin.mobile._icon', ['i' => 'team', 's' => 18])</div>
                <div class="tx"><b>References</b><span>Friends students referred, their status and commission</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
        @endif
        @if($isTop && \App\Support\Attendance\OfficeCheck::ready())
            {{-- 1 Dec 2026: stand in the office and save its pin + Wi-Fi router from this phone --}}
            <a href="javascript:void(0)" class="item" onclick="ezOfficeSetup()">
                <div class="av" style="background:#e0f2fe;color:#0369a1">@include('admin.mobile._icon', ['i' => 'clock', 's' => 18])</div>
                <div class="tx"><b>Set office location &amp; Wi-Fi</b><span>Stand inside the office, on the office Wi-Fi, and tap</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
            @push('js')
            <script>
            window.ezOfficeSetupDone = function (r) {
                if (typeof r === 'string') { try { r = JSON.parse(r); } catch (e) { r = {ok: false, message: r}; } }
                toast(r.message || (r.ok ? 'Saved' : 'Not saved'), r.ok ? 'ok' : 'bad');
                if (r.message) alert(r.message);
            };
            window.ezOfficeSetup = function () {
                if (!window.EzApp || typeof EzApp.officeSetup !== 'function') { alert('Update the Enrollzy Calling app to version 1.2 first.'); return; }
                if (!confirm('Save this place and the Wi-Fi you are connected to as the office?')) return;
                toast('Reading location and Wi-Fi…');
                EzApp.officeSetup('');
            };
            </script>
            @endpush
        @endif
        @if($isTop)
            <a href="{{ route('admin.calling-app.index') }}" class="item">
                <div class="av">@include('admin.mobile._icon', ['i' => 'gear', 's' => 18])</div>
                <div class="tx"><b>Calling App settings</b><span>Limits, hide numbers, recordings, all phones</span></div>
                @include('admin.mobile._icon', ['i' => 'chev', 's' => 18, 'c' => 'muted'])
            </a>
        @endif
        <form method="POST" action="{{ route('logout') }}" class="item" style="margin:0">
            @csrf
            <div class="av t-bad">@include('admin.mobile._icon', ['i' => 'logout', 's' => 18])</div>
            <button class="tx" style="background:none;border:0;text-align:left;font:inherit;color:inherit;padding:0"><b>Log out</b><span>Sign out of the CRM on this phone</span></button>
        </form>
    </div>
    <p class="small muted" style="text-align:center;margin-top:18px">Enrollzy Calling · personal calls are never sent to the CRM</p>
</main>
@endsection
