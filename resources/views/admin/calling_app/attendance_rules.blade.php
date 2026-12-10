@extends('admin.layouts.master')

@section('title', 'Attendance rules')

{{-- 1 Dec 2026 (owner): punch-in only at the office (App\Support\Attendance\OfficeCheck). Admins only. --}}
@section('content')
@php $m = fn ($x) => \App\Support\Attendance\OfficeCheck::methodLabel($x); @endphp
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-user-clock me-2 text-primary"></i>Attendance rules</h3>
            <p class="text-muted small mb-0">Staff punch in from the Enrollzy Calling app (version 1.2). With the office check on, a punch-in counts only when the phone is on the office Wi-Fi, or inside the office area (fake-location apps are refused), or comes from the office internet. Punch-out works anywhere; where it happened is saved.</p>
        </div>
        <a href="{{ route('admin.calling-app.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-arrow-left me-1"></i>Calling App</a>
    </div>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-warning py-2">{{ session('error') }}</div>@endif
    @if($errors->any())<div class="alert alert-warning py-2">{{ $errors->first() }}</div>@endif

    <div class="row g-3">
        <div class="col-lg-5">
            <form method="POST" action="{{ route('admin.calling-app.attendance-rules.save') }}" class="card border-0 shadow-sm rounded-3 h-100">
                @csrf
                <div class="card-body">
                    <h5 class="fw-bold mb-3">Rules</h5>
                    <div class="form-check form-switch mb-3">
                        <input type="hidden" name="office_check" value="0">
                        <input class="form-check-input" type="checkbox" role="switch" id="oc" name="office_check" value="1" @checked($enabled)>
                        <label class="form-check-label fw-semibold" for="oc">Punch-in only at the office</label>
                        <div class="small text-muted">Off = punch-in works as before, from anywhere.</div>
                    </div>
                    <label class="form-label fw-semibold small mb-1">Laptop (CRM) punch-in while the check is on</label>
                    <select name="web_rule" class="form-select form-select-sm mb-1">
                        <option value="office_ip" @selected($webRule === 'office_ip')>Only from the office internet (IP set on the office)</option>
                        <option value="off" @selected($webRule === 'off')>Not allowed - punch in from the app only</option>
                    </select>
                    <div class="small text-muted mb-3">This computer's internet address now: <code>{{ $myIp }}</code>{{ $myIp ? ' - add it to the office if you are in the office.' : '' }}</div>
                    <label class="form-label fw-semibold small mb-1">Allowed to punch in from anywhere (field staff, visits)</label>
                    <input type="text" class="form-control form-control-sm mb-1" placeholder="Filter names" oninput="var v=this.value.toLowerCase();document.querySelectorAll('.ar-staff').forEach(function(e){e.style.display=e.textContent.toLowerCase().indexOf(v)>-1?'':'none'})">
                    <div class="border rounded-3 p-2 mb-3" style="max-height:220px;overflow:auto">
                        @foreach($staff as $s)
                            <label class="d-block small ar-staff"><input type="checkbox" name="anywhere[]" value="{{ $s->id }}" @checked(in_array((int) $s->id, $anywhere, true))> {{ $s->name }} <span class="text-muted">{{ $s->role }}</span></label>
                        @endforeach
                    </div>
                    <button class="btn btn-primary px-4"><i class="fas fa-check me-1"></i>Save rules</button>
                </div>
            </form>
        </div>

        <div class="col-lg-7">
            <form method="POST" action="{{ route('admin.calling-app.attendance-rules.office') }}" class="card border-0 shadow-sm rounded-3 mb-3">
                @csrf
                <input type="hidden" name="id" value="{{ old('id', $edit->id ?? '') }}">
                <div class="card-body">
                    <h5 class="fw-bold mb-1">{{ $edit ? 'Edit office: ' . $edit->name : 'Add an office' }}</h5>
                    <p class="small text-muted">Easiest way: stand inside the office with the Calling app (signed in as an admin), open <b>More &gt; Set office location &amp; Wi-Fi</b>. The phone fills the pin and the Wi-Fi router ID here by itself.</p>
                    <div class="row g-2">
                        <div class="col-md-6"><label class="form-label small mb-1">Office name</label><input name="name" required maxlength="120" class="form-control form-control-sm" value="{{ old('name', $edit->name ?? 'Head Office') }}"></div>
                        <div class="col-md-6"><label class="form-label small mb-1">Allowed distance from the pin (metres)</label><input type="number" name="radius_m" min="30" max="2000" class="form-control form-control-sm" value="{{ old('radius_m', $edit->radius_m ?? 150) }}"></div>
                        <div class="col-md-4"><label class="form-label small mb-1">Latitude</label><input name="latitude" id="arLat" class="form-control form-control-sm" value="{{ old('latitude', $edit->latitude ?? '') }}" placeholder="30.7046"></div>
                        <div class="col-md-4"><label class="form-label small mb-1">Longitude</label><input name="longitude" id="arLng" class="form-control form-control-sm" value="{{ old('longitude', $edit->longitude ?? '') }}" placeholder="76.7179"></div>
                        <div class="col-md-4 d-flex align-items-end"><button type="button" class="btn btn-outline-secondary btn-sm w-100" onclick="arHere(this)"><i class="fas fa-location-crosshairs me-1"></i>Use this device's location</button></div>
                        <div class="col-12 small text-muted" id="arHereNote">Tip: in Google Maps, right-click the office and click the numbers at the top to copy them.</div>
                        <div class="col-md-6"><label class="form-label small mb-1">Office Wi-Fi router IDs (BSSID), one per line</label><textarea name="wifi_bssids" rows="3" class="form-control form-control-sm" placeholder="aa:bb:cc:dd:ee:ff">{{ old('wifi_bssids', $edit->wifi_bssids ?? '') }}</textarea></div>
                        <div class="col-md-6"><label class="form-label small mb-1">Wi-Fi names (just for people)</label><textarea name="wifi_names" rows="3" class="form-control form-control-sm" placeholder="Enrollzy-Office">{{ old('wifi_names', $edit->wifi_names ?? '') }}</textarea></div>
                        <div class="col-md-6"><label class="form-label small mb-1">Office internet IPs (for laptops), one per line</label><textarea name="office_ips" rows="2" class="form-control form-control-sm" placeholder="{{ $myIp }}">{{ old('office_ips', $edit->office_ips ?? '') }}</textarea></div>
                        <div class="col-md-6 d-flex align-items-end gap-2">
                            <button class="btn btn-success px-4"><i class="fas fa-check me-1"></i>Save office</button>
                            @if($edit)<a href="{{ route('admin.calling-app.attendance-rules') }}" class="btn btn-link">Cancel</a>@endif
                        </div>
                    </div>
                </div>
            </form>

            <div class="card border-0 shadow-sm rounded-3">
                <div class="card-header bg-white fw-bold">Offices</div>
                <div class="table-responsive"><table class="table table-sm align-middle mb-0 small">
                    <thead class="table-light"><tr><th>Office</th><th>Pin</th><th>Radius</th><th>Wi-Fi</th><th>Internet IPs</th><th></th></tr></thead>
                    <tbody>
                    @forelse($offices as $o)
                        <tr class="{{ $o->is_active ? '' : 'text-muted' }}">
                            <td class="fw-semibold">{{ $o->name }}@unless($o->is_active) <span class="badge bg-light text-secondary border">removed</span>@endunless</td>
                            <td>@if($o->latitude !== null)<a href="https://www.google.com/maps?q={{ $o->latitude }},{{ $o->longitude }}" target="_blank" rel="noopener">{{ round($o->latitude, 5) }}, {{ round($o->longitude, 5) }}</a>@else - @endif</td>
                            <td>{{ $o->radius_m }} m</td>
                            <td>{{ count(\App\Support\Attendance\OfficeCheck::lines($o->wifi_bssids)) }} router(s){{ $o->wifi_names ? ' · ' . str_replace("\n", ', ', $o->wifi_names) : '' }}</td>
                            <td>{{ $o->office_ips ? str_replace("\n", ', ', $o->office_ips) : '-' }}</td>
                            <td class="text-end text-nowrap">
                                <a href="{{ route('admin.calling-app.attendance-rules', ['office' => $o->id]) }}" class="btn btn-outline-primary btn-sm">Edit</a>
                                @if($o->is_active)
                                    <form method="POST" action="{{ route('admin.calling-app.attendance-rules.office.remove', $o->id) }}" class="d-inline" onsubmit="return confirm('Remove {{ $o->name }} from the check?')">@csrf<button class="btn btn-outline-secondary btn-sm">Remove</button></form>
                                @endif
                            </td>
                        </tr>
                    @empty
                        <tr><td colspan="6" class="text-center text-muted py-3">No office yet. Add one above (or from the app: More &gt; Set office location &amp; Wi-Fi).</td></tr>
                    @endforelse
                    </tbody>
                </table></div>
            </div>
        </div>
    </div>

    <div class="card border-0 shadow-sm rounded-3 mt-3">
        <div class="card-header bg-white fw-bold">Today's punches ({{ $today->count() }})</div>
        <div class="table-responsive"><table class="table table-sm table-hover align-middle mb-0 small">
            <thead class="table-light"><tr><th>Staff</th><th>Punch in</th><th>Checked by</th><th>Office</th><th>Distance</th><th>From</th><th>Punch out</th><th>Out checked by</th></tr></thead>
            <tbody>
            @forelse($today as $t)
                <tr>
                    <td class="fw-semibold">{{ $t->staff_name ?: '#' . $t->staff_id }}</td>
                    <td>{{ $t->check_in ? \Carbon\Carbon::parse($t->check_in)->format('g:i A') : '-' }}</td>
                    <td>{{ $m($t->check_in_method) }}</td>
                    <td>{{ $t->office_name ?: '-' }}</td>
                    <td>{{ $t->check_in_distance !== null ? $t->check_in_distance . ' m' : '-' }}@if($t->check_in_accuracy) <span class="text-muted">(±{{ $t->check_in_accuracy }} m)</span>@endif @if($t->check_in_lat !== null) <a href="https://www.google.com/maps?q={{ $t->check_in_lat }},{{ $t->check_in_lng }}" target="_blank" rel="noopener">map</a>@endif</td>
                    <td>{{ $t->check_in_source === 'app' ? 'App' : ($t->check_in_source === 'web' ? 'Laptop' : '-') }}</td>
                    <td>{{ $t->check_out ? \Carbon\Carbon::parse($t->check_out)->format('g:i A') : '-' }}</td>
                    <td>{{ $t->check_out ? $m($t->check_out_method) : '-' }}@if($t->check_out_distance !== null) <span class="text-muted">({{ $t->check_out_distance }} m)</span>@endif</td>
                </tr>
            @empty
                <tr><td colspan="8" class="text-center text-muted py-3">No punches yet today.</td></tr>
            @endforelse
            </tbody>
        </table></div>
    </div>
</div>
@endsection

@push('js')
<script>
function arHere(b) {
    var note = document.getElementById('arHereNote');
    if (!navigator.geolocation) { note.textContent = 'This browser cannot share its location.'; return; }
    b.disabled = true; note.textContent = 'Reading location…';
    navigator.geolocation.getCurrentPosition(function (p) {
        document.getElementById('arLat').value = p.coords.latitude.toFixed(7);
        document.getElementById('arLng').value = p.coords.longitude.toFixed(7);
        note.textContent = 'Location filled (accurate to about ' + Math.round(p.coords.accuracy) + ' m). A laptop can be far off; a phone in the office is better.';
        b.disabled = false;
    }, function () { note.textContent = 'Location not shared. Type it, or use the app.'; b.disabled = false; }, {enableHighAccuracy: true, timeout: 15000});
}
</script>
@endpush
