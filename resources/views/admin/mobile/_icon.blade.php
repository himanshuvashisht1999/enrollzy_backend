{{-- inline icons for the mobile screens (no icon font / CDN): @include('admin.mobile._icon', ['i' => 'phone']) --}}
@php
    $paths = [
        'phone' => 'M6.6 10.8a15.1 15.1 0 0 0 6.6 6.6l2.2-2.2a1 1 0 0 1 1-.25c1.1.37 2.3.57 3.6.57a1 1 0 0 1 1 1V20a1 1 0 0 1-1 1A17 17 0 0 1 3 4a1 1 0 0 1 1-1h3.5a1 1 0 0 1 1 1c0 1.25.2 2.45.57 3.57a1 1 0 0 1-.25 1z',
        'home' => 'M3 10.5 12 3l9 7.5V20a1 1 0 0 1-1 1h-5v-6h-6v6H4a1 1 0 0 1-1-1z',
        'list' => 'M4 6h16M4 12h16M4 18h10',
        'clock' => 'M12 7v5l3 2M12 21a9 9 0 1 1 0-18 9 9 0 0 1 0 18z',
        'user' => 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zm-7 9a7 7 0 0 1 14 0',
        'team' => 'M9 11a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zm-6 9a6 6 0 0 1 12 0M17 11a3 3 0 1 0-1.5-5.6M21 20a5 5 0 0 0-4-4.9',
        'chart' => 'M4 20V10M10 20V4M16 20v-7M22 20H2',
        'missed' => 'M3 7l6 6 4-4 8 8M15 17h6v-6',
        'chev' => 'M9 6l6 6-6 6',
        'back' => 'M15 6l-6 6 6 6',
        'check' => 'M5 12.5l4.5 4.5L19 7',
        'fire' => 'M12 22c4 0 7-3 7-7 0-3-2-5.5-3.5-7.5.2 2-1 3.5-2.5 3.5 0-3.5-1.5-6.5-4-9 .5 3.5-1 6-3 8.2C4.6 11.8 5 13.4 5 15c0 4 3 7 7 7z',
        'calendar' => 'M7 3v3M17 3v3M4 9h16M5 5h14a1 1 0 0 1 1 1v14a1 1 0 0 1-1 1H5a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z',
        'spark' => 'M12 3l2.2 5.8L20 11l-5.8 2.2L12 19l-2.2-5.8L4 11l5.8-2.2z',
        'gear' => 'M12 15.5a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7zM19.4 13a7.6 7.6 0 0 0 0-2l2-1.6-2-3.4-2.4 1a7.4 7.4 0 0 0-1.7-1L15 3.5h-4l-.4 2.5a7.4 7.4 0 0 0-1.7 1l-2.4-1-2 3.4L6.6 11a7.6 7.6 0 0 0 0 2l-2 1.6 2 3.4 2.4-1c.5.4 1.1.7 1.7 1l.4 2.5h4l.4-2.5c.6-.3 1.2-.6 1.7-1l2.4 1 2-3.4z',
        'play' => 'M8 5v14l11-7z',
        'arrowup' => 'M7 17L17 7M9 7h8v8',
        'arrowdown' => 'M17 7L7 17M15 17H7V9',
        'logout' => 'M15 4h3a2 2 0 0 1 2 2v12a2 2 0 0 1-2 2h-3M10 17l5-5-5-5M15 12H4',
        'laptop' => 'M4 5h16v11H4zM2 19h20',
        'filter' => 'M3 5h18l-7 8v6l-4 2v-8z',
        'star' => 'M12 3l2.8 5.7 6.2.9-4.5 4.4 1 6.2L12 17.3 6.5 20.2l1-6.2L3 9.6l6.2-.9z',
        'send' => 'M22 2 11 13M22 2l-7 20-4-9-9-4z',
    ];
    $fill = in_array($i, ['phone', 'home', 'fire', 'play', 'spark', 'star'], true);
@endphp
<svg class="ic {{ $c ?? '' }}" viewBox="0 0 24 24" width="{{ $s ?? 20 }}" height="{{ $s ?? 20 }}" aria-hidden="true"
     @if($fill) fill="currentColor" stroke="none" @else fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" @endif><path d="{{ $paths[$i] ?? '' }}"/></svg>
