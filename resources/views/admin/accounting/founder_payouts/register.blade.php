@extends('admin.layouts.master')

@section('title', 'Shareholder & Director Register')

@section('content')
{{-- 28 Nov 2026: who holds how many shares, and who is a director. Dividends are split by these share numbers; director salary only goes to directors. --}}
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.founder_payouts.index') }}" class="btn btn-outline-secondary btn-sm mb-2"><i class="fas fa-arrow-left me-1"></i> Shareholders & Directors</a>
    <h3 class="fw-bold mb-1"><i class="fas fa-id-card text-primary me-2"></i>Shareholder & Director Register</h3>
    <p class="text-muted small mb-3">Enter the shares each person holds, as in the company's register of members (and share certificates), and tick who is a director. Dividends are split by these numbers. Someone who is not here yet: add them in <a href="{{ route('admin.accounting.parties.create') }}">Parties Directory</a> first (type "Founder (shareholder)" or "Investor (shareholder)"; a director who holds no shares: "Employee / director without shares"), then add them below.</p>

    @if(session('success'))<div class="alert alert-success"><i class="fas fa-check-circle me-1"></i> {{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-danger"><i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif
    @if(!$hasRegister)
        <div class="alert alert-warning">The register needs a database update first (db_changes_2026_11_28_shareholder_register.sql).</div>
    @endif

    <form method="POST" action="{{ route('admin.accounting.founder_payouts.register_save') }}">
        @csrf
        <div class="card border-0 shadow-sm rounded-3 mb-3">
            <div class="card-body">
                <div class="table-responsive">
                    <table class="table align-middle small mb-0">
                        <thead class="table-light"><tr><th>Name</th><th style="min-width:140px">Shares held</th><th style="min-width:160px">Share class</th><th class="text-end">Holding</th><th class="text-center">Director</th><th style="min-width:130px">DIN</th></tr></thead>
                        <tbody>
                            @php $totals = $hasRegister ? $people->filter(fn ($p) => $p->shares_held > 0)->groupBy(fn ($p) => $p->share_class ?: 'equity')->map(fn ($g) => (float) $g->sum('shares_held')) : collect(); @endphp
                            @forelse($people as $p)
                                @php $cls = $p->share_class ?: 'equity'; $pc = $hasRegister && $p->shares_held > 0 && ($totals[$cls] ?? 0) > 0 ? $p->shares_held * 100 / $totals[$cls] : 0; @endphp
                                <tr>
                                    <td><strong>{{ $p->name }}</strong><br><span class="text-muted">{{ $p->party_type }}</span></td>
                                    <td><input type="number" step="1" min="0" name="rows[{{ $p->id }}][shares_held]" class="form-control form-control-sm" value="{{ old('rows.' . $p->id . '.shares_held', $hasRegister && $p->shares_held !== null ? rtrim(rtrim(number_format((float) $p->shares_held, 2, '.', ''), '0'), '.') : '') }}" {{ $hasRegister ? '' : 'disabled' }}></td>
                                    <td><select name="rows[{{ $p->id }}][share_class]" class="form-select form-select-sm" {{ $hasRegister ? '' : 'disabled' }}>
                                        @foreach($classes as $k => $label)<option value="{{ $k }}" {{ old('rows.' . $p->id . '.share_class', $hasRegister ? $cls : 'equity') === $k ? 'selected' : '' }}>{{ $label }}</option>@endforeach
                                    </select></td>
                                    <td class="text-end">{{ $pc ? number_format($pc, 2) . '%' : '-' }}</td>
                                    <td class="text-center">
                                        <input type="hidden" name="rows[{{ $p->id }}][is_director]" value="0">
                                        <input type="checkbox" class="form-check-input" name="rows[{{ $p->id }}][is_director]" value="1" {{ old('rows.' . $p->id . '.is_director', $hasRegister && $p->is_director) ? 'checked' : '' }} {{ $hasRegister ? '' : 'disabled' }}>
                                    </td>
                                    <td><input type="text" inputmode="numeric" maxlength="8" placeholder="8 digits" name="rows[{{ $p->id }}][din]" class="form-control form-control-sm" value="{{ old('rows.' . $p->id . '.din', $hasRegister ? $p->din : '') }}" {{ $hasRegister ? '' : 'disabled' }}></td>
                                </tr>
                            @empty
                                <tr><td colspan="6" class="text-center text-muted py-3">Nobody on the register yet. Add a person below.</td></tr>
                            @endforelse
                            @foreach($totals as $cls => $t)
                                <tr class="table-light fw-bold"><td>Total {{ strtolower($classes[$cls] ?? $cls) }}</td><td>{{ number_format($t) }}</td><td colspan="4"></td></tr>
                            @endforeach
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        <div class="card border-0 shadow-sm rounded-3 mb-3">
            <div class="card-body d-flex flex-wrap align-items-end gap-2">
                <div style="min-width:260px">
                    <label class="form-label small fw-bold">Add a person to the register</label>
                    <select name="add_party_id" class="form-select form-select-sm" {{ $hasRegister ? '' : 'disabled' }}>
                        <option value="">Select from Parties Directory</option>
                        @foreach($others as $o)<option value="{{ $o->id }}">{{ $o->name }} ({{ $o->party_type }})</option>@endforeach
                    </select>
                </div>
                <small class="text-muted">They appear in the table after saving; then fill in their shares / director tick and save again.</small>
            </div>
        </div>
        <div class="d-flex justify-content-end">
            <button type="submit" class="btn btn-primary" {{ $hasRegister ? '' : 'disabled' }}><i class="fas fa-save me-1"></i> Save register</button>
        </div>
    </form>
</div>
@endsection
