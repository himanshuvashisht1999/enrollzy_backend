@extends('admin.layouts.master')

@section('title', 'Community Rules')

@section('content')
{{-- Community > Rules: the numbered rules beside the questions on Ask Enrollzy. Empty rows are left out. --}}
<div class="mb-3">
    <h3 class="fw-bold mb-1">Ask Enrollzy rules</h3>
    <p class="text-muted mb-0">Shown beside the questions on the website, in this order. Up to {{ $max }} rules; leave a title empty to drop that rule.</p>
</div>

@if($errors->any())<div class="alert alert-danger">{{ $errors->first() }}</div>@endif

<form action="{{ route('admin.community-rules.update') }}" method="POST" class="card border-0 shadow-sm" style="max-width: 900px;">
    @csrf
    @method('PUT')
    <div class="card-body">
        @php($rows = old('title') ? collect(old('title'))->map(fn ($t, $i) => ['title' => $t, 'body' => old('body')[$i] ?? ''])->all() : $rules)
        @for($i = 0; $i < $max; $i++)
            <div class="row g-2 mb-3 pb-3 border-bottom">
                <div class="col-md-1 fw-bold pt-2">{{ $i + 1 }}.</div>
                <div class="col-md-11">
                    <label class="visually-hidden" for="rt{{ $i }}">Rule {{ $i + 1 }} title</label>
                    <input type="text" name="title[]" id="rt{{ $i }}" class="form-control mb-2" maxlength="150" placeholder="Rule title, e.g. Keep personal details private" value="{{ $rows[$i]['title'] ?? '' }}">
                    <label class="visually-hidden" for="rb{{ $i }}">Rule {{ $i + 1 }} explanation</label>
                    <textarea name="body[]" id="rb{{ $i }}" class="form-control" rows="2" maxlength="600" placeholder="A sentence or two explaining the rule">{{ $rows[$i]['body'] ?? '' }}</textarea>
                </div>
            </div>
        @endfor
        <button type="submit" class="btn btn-primary px-4">Save rules</button>
    </div>
</form>
@endsection
