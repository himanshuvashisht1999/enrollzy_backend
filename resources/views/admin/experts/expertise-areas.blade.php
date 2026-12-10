@extends('admin.layouts.master')

@section('title', 'Expertise Areas')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-4 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Expertise Areas</h4>
        <p class="text-muted mb-0">What experts pick on their profile and application, and what the website's experts page filters by. Renaming an area renames it on every expert. An area in use can be hidden (untick Active), not deleted.
            @if($hasParents ?? false) Sub-categories appear under their area on the application and profile forms once the area is ticked.@endif</p>
    </div>
    <div class="d-flex gap-2">
        <a href="{{ route('expert-applications.index') }}" class="btn btn-light border">Applications</a>
        <a href="{{ route('experts.index') }}" class="btn btn-light border">Experts</a>
    </div>
</div>

@if(session('error'))<div class="alert alert-danger py-2">{{ session('error') }}</div>@endif
@if($errors->any())<div class="alert alert-danger py-2">{{ $errors->first() }}</div>@endif

<div class="card border-0 shadow-sm rounded-4 mb-4"><div class="card-body">
    <form action="{{ route('expertise-areas.store') }}" method="POST" class="row g-2 align-items-end">
        @csrf
        <div class="col-md-5"><label class="form-label fw-bold">New expertise area or sub-category</label><input type="text" name="name" class="form-control" maxlength="100" placeholder="e.g. MBBS Abroad, After Class 12" required></div>
        @if($hasParents ?? false)
        <div class="col-md-4"><label class="form-label fw-bold">Under</label>
            <select name="parent_id" class="form-select">
                <option value="">— a main area (no parent) —</option>
                @foreach($areas as $a)<option value="{{ $a->id }}" @selected(old('parent_id') == $a->id)>Sub-category of: {{ $a->name }}</option>@endforeach
            </select></div>
        @endif
        <div class="col-md-2"><button class="btn btn-primary w-100"><i class="fas fa-plus me-1"></i> Add</button></div>
    </form>
</div></div>

<div class="card border-0 shadow-sm rounded-4"><div class="table-responsive">
    <table class="table align-middle mb-0">
        <thead class="bg-light"><tr><th class="ps-4">Name</th><th style="width:110px">Order</th><th style="width:120px">Used by</th><th style="width:90px">Active</th><th class="text-end pe-4" style="width:140px">Actions</th></tr></thead>
        <tbody>
        @forelse($areas as $a)
            @foreach(collect([$a])->merge($a->subs ?? []) as $r)
            @php $isSub = (bool) ($r->parent_id ?? false); @endphp
            <tr @if($isSub) class="bg-light-subtle" @endif>
                <form action="{{ route('expertise-areas.update', $r) }}" method="POST" id="ea{{ $r->id }}">@csrf @method('PUT')</form>
                <td class="ps-4">
                    <div class="d-flex align-items-center gap-2 @if($isSub) ps-4 @endif">
                        @if($isSub)<i class="fas fa-level-up-alt fa-rotate-90 text-muted small"></i>@endif
                        <input form="ea{{ $r->id }}" type="text" name="name" value="{{ $r->name }}" maxlength="100" class="form-control form-control-sm @unless($isSub) fw-bold @endunless" required>
                    </div>
                </td>
                <td><input form="ea{{ $r->id }}" type="number" name="sort_order" value="{{ $r->sort_order }}" min="0" class="form-control form-control-sm"></td>
                <td>{{ $r->used }} {{ Str::plural('expert', $r->used) }}</td>
                <td><div class="form-check form-switch"><input form="ea{{ $r->id }}" class="form-check-input" type="checkbox" name="status" value="1" @checked($r->status)></div></td>
                <td class="text-end pe-4 text-nowrap">
                    <button form="ea{{ $r->id }}" class="btn btn-sm btn-light border" title="Save"><i class="fas fa-save text-primary"></i></button>
                    @if(!$r->used && ($isSub || ($a->subs ?? collect())->isEmpty()))
                    <form action="{{ route('expertise-areas.destroy', $r) }}" method="POST" class="d-inline" data-confirm="Delete this {{ $isSub ? 'sub-category' : 'expertise area' }}?">@csrf @method('DELETE')
                        <button class="btn btn-sm btn-light border text-danger" title="Delete"><i class="fas fa-trash-alt"></i></button></form>
                    @endif
                </td>
            </tr>
            @endforeach
        @empty
            <tr><td colspan="5" class="text-center text-muted py-4">No expertise areas yet.</td></tr>
        @endforelse
        </tbody>
    </table>
</div></div>
@endsection
