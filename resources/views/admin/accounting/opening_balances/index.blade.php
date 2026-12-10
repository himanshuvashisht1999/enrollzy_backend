@extends('admin.layouts.master')

@section('title', 'Opening Balances')

@section('content')
{{-- 28 Nov 2026: opening balances for any account (admins only) --}}
<div class="container-fluid px-4 py-3">
    <a href="{{ route('admin.accounting.dashboard') }}" class="btn btn-outline-secondary btn-sm mb-2"><i class="fas fa-arrow-left me-1"></i> Accounting</a>
    <h3 class="fw-bold mb-1"><i class="fas fa-flag-checkered text-primary me-2"></i>Opening Balances</h3>
    <p class="text-muted small mb-3">What the company had and owed on the day before the books start: cash, bank, equipment, founder capital and loans, money customers owed, bills not yet paid. Assets are usually a <strong>debit</strong>; capital, loans and amounts owed to others a <strong>credit</strong>. Bank accounts and parties added with an opening amount on their own forms already appear below, so don't enter those twice.</p>

    @if(session('success'))<div class="alert alert-success"><i class="fas fa-check-circle me-1"></i> {{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-danger"><i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}</div>@endif
    @if($errors->any())<div class="alert alert-danger"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>@endif

    <div class="alert {{ abs($obeBalance) < 0.01 ? 'alert-success' : 'alert-warning' }} small">
        <strong>Opening Balance Equity:</strong> ₹{{ number_format($obeBalance, 2) }} {{ $obeBalance < 0 ? '(debit)' : '' }}.
        @if(abs($obeBalance) < 0.01)
            The opening amounts balance.
        @else
            When everything is in, this should be zero. If a difference is left, it is usually last years' profit or loss: move it to Retained Earnings with a journal (or ask your CA).
        @endif
        @if(!$booksStart) <br>Tip: set the <a href="{{ route('admin.accounting.settings.edit') }}">books start date</a> in Accounting settings. @endif
    </div>

    <div class="card border-0 shadow-sm rounded-3 mb-4">
        <div class="card-body p-4">
            <form method="POST" action="{{ route('admin.accounting.opening_balances.store') }}">
                @csrf
                <div class="row g-3 mb-3">
                    <div class="col-md-4">
                        <label class="form-label fw-bold">Opening date <span class="text-danger">*</span></label>
                        <input type="date" name="date" class="form-control" value="{{ old('date', $defaultDate) }}" max="{{ now()->toDateString() }}" required>
                        <small class="text-muted">Usually the day before the books start (for example 31 March).</small>
                    </div>
                </div>
                <div class="table-responsive">
                    <table class="table table-sm align-middle" id="ezObRows">
                        <thead class="table-light"><tr><th style="min-width:240px">Account</th><th style="min-width:180px">Party (optional)</th><th>Debit</th><th>Credit</th><th style="min-width:160px">Note</th></tr></thead>
                        <tbody>
                            @for($i = 0; $i < max(6, count(old('rows', []))); $i++)
                                <tr>
                                    <td><select name="rows[{{ $i }}][account_id]" class="form-select form-select-sm">
                                        <option value="">-</option>
                                        @foreach($accounts as $a)
                                            <option value="{{ $a->id }}" {{ (string) old("rows.$i.account_id") === (string) $a->id ? 'selected' : '' }}>{{ $a->account_code }} {{ $a->name }} ({{ $a->account_type }})</option>
                                        @endforeach
                                    </select></td>
                                    <td><select name="rows[{{ $i }}][party_id]" class="form-select form-select-sm">
                                        <option value="">-</option>
                                        @foreach($parties as $p)
                                            <option value="{{ $p->id }}" {{ (string) old("rows.$i.party_id") === (string) $p->id ? 'selected' : '' }}>{{ $p->name }}</option>
                                        @endforeach
                                    </select></td>
                                    <td><input type="number" step="0.01" min="0" name="rows[{{ $i }}][debit]" value="{{ old("rows.$i.debit") }}" class="form-control form-control-sm ez-dr"></td>
                                    <td><input type="number" step="0.01" min="0" name="rows[{{ $i }}][credit]" value="{{ old("rows.$i.credit") }}" class="form-control form-control-sm ez-cr"></td>
                                    <td><input type="text" maxlength="150" name="rows[{{ $i }}][note]" value="{{ old("rows.$i.note") }}" class="form-control form-control-sm"></td>
                                </tr>
                            @endfor
                        </tbody>
                        <tfoot><tr class="fw-bold"><td colspan="2" class="text-end">Totals</td><td>₹<span id="ezDr">0.00</span></td><td>₹<span id="ezCr">0.00</span></td><td></td></tr></tfoot>
                    </table>
                </div>
                <div class="d-flex justify-content-between gap-2">
                    <button type="button" class="btn btn-outline-secondary btn-sm" id="ezAddRow"><i class="fas fa-plus me-1"></i> Add row</button>
                    <button type="submit" class="btn btn-primary" onclick="return confirm('Post these opening balances?');"><i class="fas fa-check me-1"></i> Post opening balances</button>
                </div>
            </form>
        </div>
    </div>

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-body">
            <h6 class="fw-bold mb-3">Opening balances in the books</h6>
            <div class="table-responsive">
                <table class="table table-sm table-hover small align-middle">
                    <thead class="table-light"><tr><th>Date</th><th>Number</th><th>Account</th><th>Party</th><th class="text-end">Debit</th><th class="text-end">Credit</th><th>Status</th><th></th></tr></thead>
                    <tbody>
                        @forelse($entries as $t)
                            @php $je = $t->journalEntries->first(); $line = $je?->lines->first(fn ($l) => !$obe || $l->account_id !== $obe->id); @endphp
                            <tr>
                                <td>{{ \Carbon\Carbon::parse($t->transaction_date)->format('d M Y') }}</td>
                                <td class="font-monospace">@if($je)<a href="{{ route('admin.accounting.journals.show', $je->id) }}">{{ $t->transaction_number }}</a>@endif</td>
                                <td>{{ $line?->account ? $line->account->account_code . ' ' . $line->account->name : '-' }}</td>
                                <td>{{ $line?->party->name ?? '' }}</td>
                                <td class="text-end">{{ $line && $line->debit > 0 ? '₹' . number_format($line->debit, 2) : '' }}</td>
                                <td class="text-end">{{ $line && $line->credit > 0 ? '₹' . number_format($line->credit, 2) : '' }}</td>
                                <td><span class="badge {{ $t->status === 'posted' ? 'bg-success' : 'bg-secondary' }}">{{ $t->status === 'reversed' ? 'removed' : $t->status }}</span></td>
                                <td class="text-end">
                                    @if($t->status === 'posted')
                                        @include('admin.accounting.partials._cancel_delete', ['deleteUrl' => null, 'cancelUrl' => route('admin.accounting.opening_balances.cancel', $t->id), 'cancelLabel' => 'Remove'])
                                    @endif
                                </td>
                            </tr>
                        @empty
                            <tr><td colspan="8" class="text-center text-muted py-3">No opening balances yet.</td></tr>
                        @endforelse
                    </tbody>
                </table>
            </div>
        </div>
    </div>
</div>
<script>
(function () {
    var body = document.querySelector('#ezObRows tbody');
    function n(v) { return parseFloat(v) || 0; }
    function sum() {
        var d = 0, c = 0;
        body.querySelectorAll('.ez-dr').forEach(function (i) { d += n(i.value); });
        body.querySelectorAll('.ez-cr').forEach(function (i) { c += n(i.value); });
        document.getElementById('ezDr').textContent = d.toFixed(2); document.getElementById('ezCr').textContent = c.toFixed(2);
    }
    body.addEventListener('input', sum); sum();
    document.getElementById('ezAddRow').addEventListener('click', function () {
        var rows = body.querySelectorAll('tr'), last = rows[rows.length - 1], idx = rows.length, tr = last.cloneNode(true);
        tr.querySelectorAll('[name]').forEach(function (e) { e.name = e.name.replace(/rows\[\d+\]/, 'rows[' + idx + ']'); e.value = ''; });
        body.appendChild(tr);
    });
})();
</script>
@endsection
