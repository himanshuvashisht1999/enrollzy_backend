@extends('admin.layouts.master')

@section('title', 'Lead Access & Settings')

@push('css')
<style>
    .la-table th, .la-table td { vertical-align: middle; font-size: .86rem; }
    .la-table thead th { font-size: .74rem; text-transform: uppercase; letter-spacing: .02em; color: #6c757d; text-align: center; min-width: 110px; }
    .la-table thead th:first-child { text-align: left; min-width: 200px; }
    .la-cell { display: flex; flex-direction: column; align-items: center; gap: 2px; }
    .la-cell label { font-size: .72rem; color: #6c757d; display: flex; align-items: center; gap: 4px; cursor: pointer; }
    .la-pool { border: 1px solid #e9ecef; border-radius: 12px; padding: 12px; height: 100%; }
</style>
@endpush

@section('content')
<div class="container-fluid">
    <h4 class="fw-bold mb-1">Lead Access &amp; Settings</h4>
    <p class="text-muted small mb-3">Which telecallers and staff see and get which leads. Staff with nothing ticked keep seeing <b>Existing students</b> only, exactly as before.
        Admins see everything. Leads of a pool can be assigned only to staff who have that pool.</p>

    <form method="POST" action="{{ route('admin.lead-hub.access.save') }}">
        @csrf
        <fieldset @disabled(!$canEdit)>

        <div class="card border-0 shadow-sm rounded-4 p-3 mb-3">
            <h6 class="fw-bold mb-2">1. Lead source pools: how new leads are given out</h6>
            <div class="row g-3">
                @foreach($pools as $p)
                    <div class="col-md-3">
                        <div class="la-pool">
                            <div class="fw-semibold">{{ $p->name }}</div>
                            <div class="small text-muted mb-2">{{ $p->description }}</div>
                            <select name="mode[{{ $p->id }}]" class="form-select form-select-sm mb-1" @disabled($p->id == $existingId)>
                                <option value="manual" @selected($p->assign_mode !== 'round_robin')>Manual (Lead Assign page)</option>
                                <option value="round_robin" @selected($p->assign_mode === 'round_robin')>Automatic, in turn</option>
                            </select>
                            @if($p->id == $existingId)<input type="hidden" name="mode[{{ $p->id }}]" value="manual"><div class="small text-muted">Always manual, as before.</div>@endif
                            <label class="small"><input type="checkbox" name="active[{{ $p->id }}]" value="1" @checked($p->is_active)> In use</label>
                        </div>
                    </div>
                @endforeach
            </div>
            <div class="small text-muted mt-2">Automatic: each new student of that pool goes to the next ticked person under "gets new" below (whoever got one longest ago). A student who already has a caller stays with that caller and comes back on top of their list when they enquire again.</div>
        </div>

        <div class="card border-0 shadow-sm rounded-4 p-3 mb-3">
            <h6 class="fw-bold mb-2">2. Who has which pool</h6>
            <input type="search" class="form-control form-control-sm mb-2" style="max-width:280px" placeholder="Find staff" oninput="document.querySelectorAll('[data-staff]').forEach(r => r.hidden = !r.dataset.staff.includes(this.value.toLowerCase()))">
            <div class="table-responsive">
                <table class="table table-sm la-table mb-0">
                    <thead><tr><th>Staff</th>@foreach($pools as $p)<th>{{ $p->name }}</th>@endforeach</tr></thead>
                    <tbody>
                    @forelse($staff as $s)
                        <tr data-staff="{{ strtolower($s->name . ' ' . $s->roles->pluck('name')->implode(' ')) }}">
                            <td><div class="fw-semibold">{{ $s->name }}</div><div class="small text-muted">{{ $s->roles->pluck('name')->implode(', ') ?: 'No role' }}</div></td>
                            @foreach($pools as $p)
                                @php
                                    $has = isset($access[$s->id][$p->id]) || (empty($access[$s->id]) && $p->id == $existingId);
                                    $auto = !empty($access[$s->id][$p->id]);
                                @endphp
                                <td><div class="la-cell">
                                    <label><input type="checkbox" name="access[{{ $s->id }}][{{ $p->id }}]" value="1" @checked($has)> sees</label>
                                    <label><input type="checkbox" name="auto[{{ $s->id }}][{{ $p->id }}]" value="1" @checked($auto)> gets new</label>
                                </div></td>
                            @endforeach
                        </tr>
                    @empty
                        <tr><td colspan="{{ $pools->count() + 1 }}" class="text-muted text-center py-4">No staff found.</td></tr>
                    @endforelse
                    </tbody>
                </table>
            </div>
            <div class="small text-muted mt-2">"Gets new" counts only when that person also "sees" the pool and the pool is set to Automatic.</div>
        </div>

        <div class="card border-0 shadow-sm rounded-4 p-3 mb-3">
            <h6 class="fw-bold mb-2">3. Alerts and sharing</h6>
            <div class="row g-3 align-items-end">
                <div class="col-md-4">
                    <label class="form-label small fw-bold text-muted">A lead not called within this many minutes is overdue</label>
                    <input type="number" name="overdue_minutes" min="5" max="1440" value="{{ $settings['overdue_minutes'] ?? 30 }}" class="form-control form-control-sm" style="max-width:140px">
                </div>
                <div class="col-md-8">
                    <input type="hidden" name="share_with_institutions" value="0">
                    <label class="d-flex gap-2 align-items-start"><input type="checkbox" class="mt-1" name="share_with_institutions" value="1" @checked(($settings['share_with_institutions'] ?? '0') === '1')>
                        <span><b>Share enquiries with institution owners</b><br><span class="small text-muted">When on, a verified owner whose claim has "leads access" switched on sees enquiries sent from their own page (only forms that told the student the institution may contact them). Off hides them for every owner at once.</span></span></label>
                </div>
            </div>
        </div>

        @if($canEdit)<button class="btn btn-primary"><i class="fas fa-save me-1"></i> Save</button>@endif
        </fieldset>
    </form>
</div>
@endsection
