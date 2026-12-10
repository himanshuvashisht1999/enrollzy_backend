{{-- one phone call: direction icon, student, when / how long, staff (team view), recording --}}
@php
    $d = ['outgoing' => ['arrowup', 't-brand', 'Made'], 'incoming' => ['arrowdown', 't-ok', 'Student called'],
          'missed' => ['missed', 't-bad', 'Missed'], 'rejected' => ['missed', 't-bad', 'Rejected']][$c->direction] ?? ['phone', 't-brand', $c->direction];
    $answered = $c->direction !== 'outgoing' || $c->duration_sec > 0;
@endphp
<div class="item">
    <div class="av {{ $d[1] }}">@include('admin.mobile._icon', ['i' => $d[0], 's' => 18])</div>
    <a href="{{ $c->customer_id ? route('admin.mobile.lead', $c->customer_id) : '#' }}" class="tx">
        @php
            $title = !empty($inLead) ? ($c->direction === 'outgoing' ? 'Call made' : $d[2]) : \App\Support\CallingApp\MobileData::nice($c->customer->name ?? null);
            $bits = array_filter([
                !empty($inLead) ? null : $d[2],
                $c->direction === 'outgoing' && !$c->duration_sec ? 'not answered' : null,
                $c->started_at->format(!empty($inLead) ? 'd M, g:i A' : 'g:i A'),
                $c->duration_sec ? $c->durationLabel() : null,
                !empty($showStaff) && $c->staff ? $c->staff->name : null,
            ]);
        @endphp
        <b>{{ $title }}</b>
        <span>{{ implode(' · ', $bits) }}</span>
    </a>
    @if($c->recording_path)
        {{-- 30 Nov 2026: plays right here (an audio player opens under the call) --}}
        <button type="button" class="round" style="background:var(--soft);color:var(--brand)" aria-label="Play recording"
            onclick="ezPlay(this, @json(route('admin.calling-app.recording', $c->id)))">@include('admin.mobile._icon', ['i' => 'play', 's' => 18])</button>
    @endif
</div>
@once
<script>
window.ezPlay = function (btn, url) {
    var row = btn.closest('.item'), next = row.nextElementSibling;
    if (next && next.classList.contains('ezaudio')) { next.querySelector('audio').pause(); next.remove(); return; }
    document.querySelectorAll('.ezaudio').forEach(function (x) { x.querySelector('audio').pause(); x.remove(); });
    var box = document.createElement('div'); box.className = 'ezaudio'; box.style.cssText = 'padding:4px 14px 12px;border-bottom:1px solid var(--line)';
    box.innerHTML = '<audio controls autoplay preload="none" style="width:100%" src="' + url + '"></audio>';
    row.parentNode.insertBefore(box, row.nextSibling);
};
</script>
@endonce
