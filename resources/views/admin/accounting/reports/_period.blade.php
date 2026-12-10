{{-- 28 Nov 2026 (Phase 4): period filter for reports. Quick periods follow the Indian financial year (1 April - 31 March).
     Params: $route (route name), $fromDate/$toDate (or $asOfDate for a single date), $extra (hidden fields), $fieldsHtml (extra field HTML) --}}
@php
    $fy = \App\Support\Accounting\AccountingSettings::fyStart();
    $lastFy = \App\Support\Accounting\AccountingSettings::fyStart(\Carbon\Carbon::parse($fy)->subDay()->toDateString());
    $extra = $extra ?? [];
    $single = isset($asOfDate);
    $quick = $single
        ? ['Today' => ['as_of_date' => now()->toDateString()], 'End of last year (31 Mar)' => ['as_of_date' => \Carbon\Carbon::parse($fy)->subDay()->toDateString()]]
        : [
            'This year (' . \App\Support\Accounting\AccountingSettings::fyLabel() . ')' => ['from_date' => $fy, 'to_date' => now()->toDateString()],
            'Last year (' . \App\Support\Accounting\AccountingSettings::fyLabel($lastFy) . ')' => ['from_date' => $lastFy, 'to_date' => \Carbon\Carbon::parse($fy)->subDay()->toDateString()],
            'This month' => ['from_date' => now()->startOfMonth()->toDateString(), 'to_date' => now()->toDateString()],
            'Last month' => ['from_date' => now()->subMonthNoOverflow()->startOfMonth()->toDateString(), 'to_date' => now()->subMonthNoOverflow()->endOfMonth()->toDateString()],
        ];
@endphp
<div class="card border-0 shadow-sm rounded-3 mb-4 d-print-none">
    <div class="card-body">
        <form method="GET" action="{{ route($route) }}" class="row g-3 align-items-end">
            @foreach($extra as $k => $v)<input type="hidden" name="{{ $k }}" value="{{ $v }}">@endforeach
            {!! $fieldsHtml ?? "" !!}
            @if($single)
                <div class="col-md-4">
                    <label class="form-label small fw-bold">As of date</label>
                    <input type="date" name="as_of_date" class="form-control" value="{{ $asOfDate }}">
                </div>
            @else
                <div class="col-md-3">
                    <label class="form-label small fw-bold">From</label>
                    <input type="date" name="from_date" class="form-control" value="{{ $fromDate }}">
                </div>
                <div class="col-md-3">
                    <label class="form-label small fw-bold">To</label>
                    <input type="date" name="to_date" class="form-control" value="{{ $toDate }}">
                </div>
            @endif
            <div class="col-md-auto">
                <button type="submit" class="btn btn-primary"><i class="fas fa-filter me-1"></i> Show</button>
            </div>
            <div class="col-md-auto ms-md-auto d-flex flex-wrap gap-2">
                <a href="{{ request()->fullUrlWithQuery(['export' => 'csv']) }}" class="btn btn-outline-success"><i class="fas fa-file-excel me-1"></i> Download Excel</a>
                <button type="button" class="btn btn-outline-dark" onclick="window.print()"><i class="fas fa-print me-1"></i> Print</button>
            </div>
            <div class="col-12 d-flex flex-wrap gap-2">
                @foreach($quick as $label => $q)
                    <a href="{{ route($route, array_merge($extra, $q)) }}" class="btn btn-light btn-sm border">{{ $label }}</a>
                @endforeach
            </div>
        </form>
    </div>
</div>
