{{-- one lead in a list: avatar, name, what happened last, chip (the laptop dashboard's lead type), call button --}}
@php
    $due = $l->due ?? null;
    $type = $l->type ?? null;
    $todayStr = now()->toDateString();
    $chipTxt = ''; $chipCls = '';
    if ($type === 'callback' || isset($l->missed_at)) {
        $chipTxt = (!empty($l->answered) ? 'Talked ' : 'Called you ') . \Carbon\Carbon::parse($l->missed_at)->format('g:i A') . (!empty($l->answered) ? ' · save status' : '');
        $chipCls = !empty($l->answered) ? 'c-warn' : 'c-bad';
    }
    elseif ($type === 'new') { $chipTxt = 'New'; $chipCls = 'c-brand'; }
    elseif ($type === 'reassigned') { $chipTxt = 'Reassigned'; $chipCls = 'c-brand'; }
    elseif ($type === 'due_today') { $chipTxt = !empty($l->called_today) ? 'Today · called ' . optional($l->called_at)->format('g:i A') : 'Due today'; $chipCls = 'c-warn'; }
    elseif ($type === 'overdue') { $chipTxt = 'Overdue' . ($due ? ' ' . \Carbon\Carbon::parse($due)->diffForHumans(null, true) : ''); $chipCls = 'c-bad'; }
    elseif ($type === 'upcoming') { $chipTxt = 'Next call ' . \Carbon\Carbon::parse($due)->format('d M'); $chipCls = 'c-grey'; }
    elseif ($type === 'done') { $chipTxt = 'Called ' . optional($l->called_at)->format('d M, g:i A') . ($due && $due >= $todayStr ? ' · next ' . \Carbon\Carbon::parse($due)->format('d M') : ''); $chipCls = 'c-ok'; }
    $meta = implode(' · ', array_filter([$l->status ?? null, $l->category ?? null, $l->city ?? null]));
    if ($meta === '' && isset($l->missed_at)) $meta = 'Wants a call back';
    $name = \App\Support\CallingApp\MobileData::nice($l->name);
@endphp
<div class="item">
    <a href="{{ route('admin.mobile.lead', $l->id) }}" class="av">{{ \App\Support\CallingApp\MobileData::initials($l->name) }}</a>
    <a href="{{ route('admin.mobile.lead', $l->id) }}" class="tx">
        <b>@if(!empty($l->important))<span style="color:#f59e0b" title="Important">★</span> @endif{{ $name }}</b>
        <span>{{ $meta ?: 'No calls yet' }}</span>
        @if(!empty($showStaff) && !empty($l->staff))<span>{{ $l->staff }}</span>@endif
        @if($chipTxt)<span style="margin-top:4px"><em class="chip {{ $chipCls }}" style="font-style:normal">{{ $chipTxt }}</em></span>@endif
    </a>
    @if(!empty($canCall))
        <button type="button" class="round" data-id="{{ $l->id }}" data-name="{{ $name }}" onclick="ezCall(this)" aria-label="Call {{ $name }}">@include('admin.mobile._icon', ['i' => 'phone', 's' => 20])</button>
    @endif
</div>
