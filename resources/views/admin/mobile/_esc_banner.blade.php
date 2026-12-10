{{-- 3 Dec 2026 (owner): new escalation or new comment for me (App\Support\Calling\Escalations::pulse), on the app's home --}}
@if(\App\Support\Calling\Escalations::ready())
    @php $ezEsc = rescue(fn () => app(\App\Support\Calling\Escalations::class)->pulse(auth()->user()), ['count' => 0], false); @endphp
    @if(!empty($ezEsc['count']))
        @php $ezFirst = $ezEsc['items'][0]; @endphp
        <a href="{{ $ezEsc['count'] === 1 ? $ezFirst['app_url'] : route('admin.mobile.escalations') }}" class="card" style="display:flex;gap:10px;align-items:center;background:#fff1f2;border:1.5px solid #fecdd3;margin-bottom:12px;text-decoration:none;color:inherit">
            <span style="width:36px;height:36px;border-radius:12px;background:#be123c;color:#fff;display:grid;place-items:center;flex:none">@include('admin.mobile._icon', ['i' => 'fire', 's' => 18])</span>
            <span style="min-width:0">
                <b style="display:block">{{ $ezEsc['count'] === 1 ? 'New on escalation: ' . $ezFirst['lead'] : $ezEsc['count'] . ' escalations have something new' }}</b>
                <span class="small muted" style="display:block;overflow:hidden;text-overflow:ellipsis;white-space:nowrap">{{ $ezFirst['what'] }}</span>
            </span>
        </a>
    @endif
@endif
