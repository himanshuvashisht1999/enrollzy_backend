{{-- 10 Dec 2026: dashboard tabs (my dashboard + the staff dashboards this person may see). Needs $tabs, $tab. --}}
@if(count($tabs) > 1)
<style>
    .sd-tabs { display: flex; flex-wrap: wrap; gap: 8px; margin: 0 0 16px; }
    .sd-tabs a { display: inline-flex; align-items: center; gap: 7px; padding: 8px 15px; border-radius: 999px; background: #fff; border: 1px solid #e5e7eb; color: #374151; font-weight: 600; font-size: .86rem; text-decoration: none; }
    .sd-tabs a:hover { border-color: #0d6efd; color: #0d6efd; }
    .sd-tabs a.on { background: #0d6efd; border-color: #0d6efd; color: #fff; }
</style>
<nav class="sd-tabs" aria-label="Dashboards">
    @foreach($tabs as $t)
        <a href="{{ $t['url'] }}" class="{{ $t['key'] === $tab ? 'on' : '' }}"><i class="fas {{ $t['icon'] }}"></i>{{ $t['label'] }}</a>
    @endforeach
</nav>
@endif
