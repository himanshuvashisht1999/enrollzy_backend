{{-- 2 Dec 2026 (owner): the submitted daily calls reports (for the report accounts): lines x callers + total, and who has not submitted.
     $inbox = DailyCallReport::inbox($day); $compact = true on dashboards (link to the full page with the date picker). --}}
@php $C = \App\Support\Calling\DailyCallReport::class; @endphp
<div style="overflow-x:auto">
    @if($inbox['rows'])
        <table class="table table-sm table-bordered mb-2" style="font-size:13px;min-width:420px">
            <thead>
                <tr style="background:#f1f5f9">
                    <th>Report</th>
                    @foreach($inbox['rows'] as $r)<th class="text-end" title="Submitted {{ $r['submitted_at']->format('d M, g:i A') }}">{{ $r['name'] }}<div class="small text-muted fw-normal">{{ $r['submitted_at']->format('g:i A') }}</div></th>@endforeach
                    <th class="text-end">Total</th>
                </tr>
            </thead>
            <tbody>
                @foreach($C::COLS as $k => $label)
                    <tr>
                        <td class="fw-semibold" title="{{ $C::HELP[$k] ?? '' }}">{{ $label }}</td>
                        @foreach($inbox['rows'] as $r)<td class="text-end">{{ $C::cell($k, $r[$k]) }}</td>@endforeach
                        <td class="text-end fw-bold">{{ $C::cell($k, $inbox['total'][$k]) }}</td>
                    </tr>
                @endforeach
            </tbody>
        </table>
    @else
        <div class="text-muted small mb-2">No report submitted for {{ $inbox['day']->isToday() ? 'today' : $inbox['day']->format('d M Y') }} yet.</div>
    @endif
    @if($inbox['missing'])
        <div class="small"><span class="text-muted">Not submitted:</span>
            @foreach($inbox['missing'] as $m)<span class="badge {{ $m['calls'] ? 'bg-warning text-dark' : 'bg-light text-muted border' }} me-1" title="{{ $m['calls'] }} calls so far">{{ $m['name'] }}{{ $m['calls'] ? ' · ' . $m['calls'] . ' calls' : '' }}</span>@endforeach
        </div>
    @endif
    @if(!empty($compact))
        <div class="small mt-2"><a href="{{ route('admin.calling.report.show') }}">Older days →</a></div>
    @endif
</div>
