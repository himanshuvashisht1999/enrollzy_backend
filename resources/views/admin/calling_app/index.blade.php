@extends('admin.layouts.master')

@section('title', 'Calling App')

{{-- 29 Nov 2026: Enrollzy Calling App (Admin\CallingAppController). Calls go out from each caller's own SIM. --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-mobile-alt text-primary me-2"></i>Calling App</h3>
            <p class="text-muted small mb-0">Calls go out from your own phone's SIM. Click <strong>Ring on my phone</strong> in the CRM and your phone dials the student. Every call is saved on the student's record.</p>
        </div>
        <div class="d-flex gap-2 flex-wrap">
            <a href="{{ route('admin.calling-app.calls') }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-list me-1"></i> Calls log</a>
            @if(\App\Support\Calling\LeadReferences::ready())
                {{-- 30 Nov 2026: student references + referral commission --}}
                <a href="{{ route('admin.calling-app.references') }}" class="btn btn-outline-success btn-sm"><i class="fas fa-user-friends me-1"></i> Student references</a>
                @if(\App\Support\Calling\LeadReferences::canManage(auth()->user()))
                    <a href="{{ route('admin.calling-app.commission-caps') }}" class="btn btn-outline-success btn-sm"><i class="fas fa-sliders-h me-1"></i> Commission caps</a>
                @endif
            @endif
            @if(\App\Support\Attendance\OfficeCheck::ready() && \App\Support\Attendance\OfficeCheck::canManage(auth()->user()))
                {{-- 1 Dec 2026: attendance office check --}}
                <a href="{{ route('admin.calling-app.attendance-rules') }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-user-clock me-1"></i> Attendance rules</a>
            @endif
        </div>
    </div>

    @foreach(['success' => 'success', 'error' => 'danger'] as $k => $cls)
        @if(session($k))
            <div class="alert alert-{{ $cls }} alert-dismissible fade show">{{ session($k) }}<button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
        @endif
    @endforeach
    @if($errors->any())
        <div class="alert alert-danger"><ul class="mb-0 ps-3">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>
    @endif

    {{-- today --}}
    <div class="row g-3 mb-4">
        @foreach([['Calls made today', (int) ($stats->made ?? 0), 'fa-phone', 'primary'], ['Connected', (int) ($stats->connected ?? 0), 'fa-phone-volume', 'success'],
                  ['Missed / callbacks', (int) ($stats->missed ?? 0), 'fa-phone-slash', 'danger'], ['Talk time', gmdate('G\h i\m', (int) ($stats->talk ?? 0)), 'fa-clock', 'info']] as [$label, $val, $icon, $c])
            <div class="col-6 col-lg-3">
                <div class="card border-0 shadow-sm rounded-3 h-100 text-center">
                    <div class="card-body">
                        <i class="fas {{ $icon }} text-{{ $c }} mb-1"></i>
                        <div class="fs-4 fw-bold">{{ $val }}</div>
                        <div class="small text-muted">{{ $label }}{{ $top ? ' (everyone)' : '' }}</div>
                    </div>
                </div>
            </div>
        @endforeach
    </div>

    <div class="row g-4">
        {{-- my phone --}}
        <div class="col-lg-6">
            <div class="card border-0 shadow-sm rounded-3 h-100">
                <div class="card-header bg-white py-3"><h6 class="fw-bold mb-0"><i class="fas fa-link me-1 text-primary"></i> My phone</h6></div>
                <div class="card-body">
                    <ol class="small ps-3 mb-3">
                        <li class="mb-1">
                            @if($apkReady)
                                <a href="{{ route('admin.calling-app.download') }}" class="fw-bold">Download the app</a> on your Android phone (updated {{ $apkUpdated->format('d M Y') }}) and install it. Allow "install unknown apps" when the phone asks.
                            @else
                                <span class="text-muted">The app file isn't uploaded yet. Ask an admin.</span>
                            @endif
                        </li>
                        <li class="mb-1">Open the app and allow Phone, Call log{{ $config['upload_recordings'] ? ', Music & audio' : '' }}{{ $config['delete_recordings'] ? ', All files access' : '' }} and Notifications.</li>
                        <li class="mb-1">Click <strong>Get pairing code</strong> below and type the 6 digits into the app.</li>
                        <li>Switch on <strong>Take calls</strong> in the app. Keep it running while you work.</li>
                    </ol>
                    <div class="d-flex align-items-center gap-3 mb-3">
                        <button type="button" class="btn btn-primary" id="pairBtn"><i class="fas fa-key me-1"></i> Get pairing code</button>
                        <div id="pairOut" class="fs-3 fw-bold font-monospace text-primary" style="letter-spacing:4px"></div>
                    </div>
                    <div id="pairNote" class="small text-muted mb-3"></div>

                    @forelse($myDevices as $d)
                        <div class="d-flex justify-content-between align-items-center border rounded-3 p-2 mb-2">
                            <div>
                                <div class="fw-bold">{{ $d->name ?: 'Android phone' }}
                                    <span class="badge {{ $d->isOnline() ? 'bg-success' : 'bg-secondary' }} ms-1">{{ $d->isOnline() ? 'Taking calls' : 'Offline' }}</span>
                                </div>
                                <div class="small text-muted">
                                    @foreach((array) $d->sims as $s)
                                        SIM {{ ($s['slot'] ?? 0) + 1 }}{{ !empty($s['label']) ? ' (' . $s['label'] . ')' : '' }}: {{ $today[$d->id][$s['slot'] ?? 0] ?? 0 }} / {{ $config['sim_daily_limit'] }} today ·
                                    @endforeach
                                    last seen {{ $d->last_seen_at ? $d->last_seen_at->diffForHumans() : 'never' }}
                                </div>
                            </div>
                            <form method="POST" action="{{ route('admin.calling-app.revoke', $d->id) }}" onsubmit="return confirm('Unlink this phone?');">
                                @csrf
                                <button class="btn btn-sm btn-outline-danger">Unlink</button>
                            </form>
                        </div>
                    @empty
                        <div class="small text-muted">No phone linked yet.</div>
                    @endforelse
                </div>
            </div>
        </div>

        @if($top)
            {{-- settings (admins) --}}
            <div class="col-lg-6">
                <div class="card border-0 shadow-sm rounded-3 h-100">
                    <div class="card-header bg-white py-3"><h6 class="fw-bold mb-0"><i class="fas fa-sliders-h me-1 text-primary"></i> Settings <span class="small text-muted fw-normal">(admins)</span></h6></div>
                    <div class="card-body">
                        <form method="POST" action="{{ route('admin.calling-app.settings') }}">
                            @csrf
                            <div class="row g-3">
                                <div class="col-6">
                                    <label class="form-label fw-bold small">Calls a day per SIM</label>
                                    <input type="number" name="sim_daily_limit" class="form-control" min="1" max="500" value="{{ $settings['calling_app_sim_daily_limit'] }}">
                                    <div class="form-text small">Safety margin against the SIM being flagged as spam. About 80-120 is sensible.</div>
                                </div>
                                <div class="col-6">
                                    <label class="form-label fw-bold small">Tries a day per student</label>
                                    <input type="number" name="lead_daily_attempts" class="form-control" min="1" max="20" value="{{ $settings['calling_app_lead_daily_attempts'] }}">
                                </div>
                                <div class="col-12">
                                    @foreach([
                                        'secure_mode' => ['Secure mode: hide numbers completely', 'The app becomes the phone\'s dialer and shows only the student\'s name. The phone\'s own call recorder stops working (Android rule). Not for calling managers and admins: their phones show numbers.'],
                                        'upload_recordings' => ['Upload call recordings', 'Standard mode only: the phone\'s own recording of each call is attached to the call.'],
                                        'delete_recordings' => ['Delete recordings from the phone after upload', 'The phone names recordings with the student\'s number. After upload the file is removed from the phone, so it lives only in the CRM. Needs "All files access" for the app.'],
                                        'hide_numbers' => ['Hide numbers from callers in the CRM', 'Callers can\'t unlock numbers on the calling dashboard; they use Ring on my phone. Admins and calling managers still see numbers.'],
                                        'missed_sms' => ['SMS a student whose call was missed', 'Sent once a day from the SIM the student called (counts toward the SIM\'s SMS limit).'],
                                    ] as $key => [$label, $help])
                                        <div class="form-check form-switch mb-2">
                                            <input class="form-check-input" type="checkbox" name="{{ $key }}" value="1" id="s_{{ $key }}" {{ $settings['calling_app_' . $key] === '1' ? 'checked' : '' }}>
                                            <label class="form-check-label fw-bold small" for="s_{{ $key }}">{{ $label }}</label>
                                            <div class="form-text small mt-0">{{ $help }}</div>
                                        </div>
                                    @endforeach
                                </div>
                                {{-- 30 Nov 2026: Send details --}}
                                <div class="col-12"><div class="fw-bold small text-primary mt-1">Send details (student's own page)</div></div>
                                <div class="col-6">
                                    <label class="form-label fw-bold small">WhatsApp number on the page</label>
                                    <input type="text" name="share_whatsapp" class="form-control" maxlength="10" placeholder="10 digits" value="{{ $settings['calling_app_share_whatsapp'] }}">
                                    <div class="form-text small">Students tap "Chat on WhatsApp" and it opens a chat with this number. Empty = no WhatsApp button.</div>
                                </div>
                                <div class="col-3">
                                    <label class="form-label fw-bold small">Link valid (days)</label>
                                    <input type="number" name="share_days" class="form-control" min="1" max="365" value="{{ $settings['calling_app_share_days'] }}">
                                </div>
                                <div class="col-3">
                                    <label class="form-label fw-bold small">Details SMS a day per caller</label>
                                    <input type="number" name="sms_daily_limit" class="form-control" min="1" max="300" value="{{ $settings['calling_app_sms_daily_limit'] }}">
                                </div>
                                {{-- 30 Nov 2026: Punch lead --}}
                                <div class="col-12">
                                    <label class="form-label fw-bold small">Punch lead requests go to</label>
                                    <select name="punch_to" class="form-select">
                                        <option value="">{{ optional(\App\Models\Admin::where('name', 'like', 'Manpreet%')->orderBy('id')->first())->name ?? 'Nobody' }} (default)</option>
                                        @foreach(\App\Models\Admin::where(fn ($q) => $q->whereNull('status')->orWhereIn('status', ['active', '1']))->orderBy('name')->get(['id', 'name', 'role']) as $a)
                                            <option value="{{ $a->id }}" @selected((string) $settings['calling_app_punch_to'] === (string) $a->id)>{{ $a->name }}{{ $a->role ? ' · ' . $a->role : '' }}</option>
                                        @endforeach
                                    </select>
                                    <div class="form-text small">The "Punch lead" button on the call form sends the lead's details to this person (bell, Punch requests page, phone app).</div>
                                </div>
                                <div class="col-12">
                                    <label class="form-label fw-bold small">Missed-call SMS text</label>
                                    <textarea name="missed_sms_text" class="form-control" rows="2" maxlength="300">{{ $settings['calling_app_missed_sms_text'] }}</textarea>
                                </div>
                            </div>
                            <button class="btn btn-primary mt-3"><i class="fas fa-save me-1"></i> Save settings</button>
                        </form>
                    </div>
                </div>
            </div>

            {{-- all phones (admins) --}}
            <div class="col-12">
                <div class="card border-0 shadow-sm rounded-3">
                    <div class="card-header bg-white py-3"><h6 class="fw-bold mb-0"><i class="fas fa-mobile me-1 text-primary"></i> All linked phones</h6></div>
                    <div class="card-body p-0">
                        <div class="table-responsive">
                            <table class="table table-hover align-middle mb-0">
                                <thead class="table-light small text-uppercase">
                                    <tr><th class="ps-3">Staff</th><th>Phone</th><th>SIMs today</th><th>Status</th><th>App</th><th class="text-center">Action</th></tr>
                                </thead>
                                <tbody>
                                    @forelse($devices as $d)
                                        <tr>
                                            <td class="ps-3 fw-bold">{{ $d->staff->name ?? '#' . $d->admin_id }}</td>
                                            <td>{{ $d->name ?: 'Android phone' }}</td>
                                            <td class="small">
                                                @forelse((array) $d->sims as $s)
                                                    @php $n = $today[$d->id][$s['slot'] ?? 0] ?? 0; @endphp
                                                    <span class="badge {{ $n >= $config['sim_daily_limit'] ? 'bg-danger' : 'bg-light text-dark border' }}">SIM {{ ($s['slot'] ?? 0) + 1 }}: {{ $n }}/{{ $config['sim_daily_limit'] }}</span>
                                                @empty
                                                    <span class="text-muted">—</span>
                                                @endforelse
                                            </td>
                                            <td><span class="badge {{ $d->isOnline() ? 'bg-success' : 'bg-secondary' }}">{{ $d->isOnline() ? 'Taking calls' : 'Offline' }}</span>
                                                <div class="small text-muted">{{ $d->last_seen_at ? $d->last_seen_at->diffForHumans() : 'never' }}</div></td>
                                            <td class="small">{{ $d->app_version ?: '—' }}</td>
                                            <td class="text-center">
                                                <form method="POST" action="{{ route('admin.calling-app.revoke', $d->id) }}" onsubmit="return confirm('Unlink this phone?');">
                                                    @csrf
                                                    <button class="btn btn-sm btn-outline-danger">Unlink</button>
                                                </form>
                                            </td>
                                        </tr>
                                    @empty
                                        <tr><td colspan="6" class="text-center text-muted py-4">No phones linked yet.</td></tr>
                                    @endforelse
                                </tbody>
                            </table>
                        </div>
                    </div>
                </div>
            </div>
        @endif
    </div>
</div>

<script>
document.getElementById('pairBtn').addEventListener('click', function () {
    var btn = this; btn.disabled = true;
    fetch(@json(route('admin.calling-app.pair-code')), {method: 'POST', headers: {'X-CSRF-TOKEN': @json(csrf_token()), 'Accept': 'application/json'}})
        .then(function (r) { return r.json(); })
        .then(function (d) {
            document.getElementById('pairOut').textContent = d.code || '';
            document.getElementById('pairNote').textContent = d.code ? 'Type this into the app within ' + d.minutes + ' minutes. It works once.' : 'Could not make a code.';
        })
        .catch(function () { document.getElementById('pairNote').textContent = 'Could not make a code. Reload the page and try again.'; })
        .finally(function () { btn.disabled = false; });
});
</script>
@endsection
