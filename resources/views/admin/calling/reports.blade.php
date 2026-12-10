@extends('admin.layouts.master')

@section('title', 'Daily calls reports')

{{-- 2 Dec 2026 (owner): the daily calls reports the callers submitted (CallReportController::show) --}}
@section('content')
@include('admin.calling._styles')
<div class="cc">
    <div class="top">
        <div><h1>Daily calls reports</h1><div class="sub">Submitted by the callers with one click · {{ $inbox['day']->format('l, d M Y') }}</div></div>
        <div class="grow"></div>
        <form method="GET" class="row" style="gap:6px">
            <input type="date" name="date" value="{{ $inbox['day']->toDateString() }}" max="{{ now()->toDateString() }}" class="form-control form-control-sm" style="width:auto" onchange="this.form.submit()">
            <a class="btn sm" href="{{ route('admin.calling.report.show', ['date' => $inbox['day']->copy()->subDay()->toDateString()]) }}">← Previous day</a>
            @unless($inbox['day']->isToday())<a class="btn sm" href="{{ route('admin.calling.report.show') }}">Today</a>@endunless
        </form>
    </div>
    <div class="card"><div class="bd">@include('admin.calling._report_inbox', ['inbox' => $inbox])</div></div>
    <p class="xs muted">@foreach(\App\Support\Calling\DailyCallReport::HELP as $k => $h)<b>{{ \App\Support\Calling\DailyCallReport::COLS[$k] }}</b> = {{ $h }}. @endforeach Each report shows the numbers as they were when submitted; reports from before 3 Dec show – for Incoming calls (not counted then).</p>
</div>
@endsection
