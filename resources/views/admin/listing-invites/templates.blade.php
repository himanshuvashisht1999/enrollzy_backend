@extends('admin.layouts.master')

@section('title', 'Listing email texts')

@section('content')
<div class="d-flex justify-content-between align-items-start mb-3 flex-wrap gap-2">
    <div>
        <h4 class="mb-0 fw-bold">Listing email texts</h4>
        <p class="text-muted mb-0">One text per organisation type and level. Staff can still edit each email before sending, and the AI can personalise it.</p>
    </div>
    <a href="{{ route('listing-invites.index') }}" class="btn btn-light border">Listing Emails log</a>
</div>

<div class="card border-0 shadow-sm rounded-4 mb-3"><div class="card-body small">
    <b>Words that are filled in for each listing:</b>
    <div class="d-flex flex-wrap gap-2 mt-2">
        @foreach(\App\Support\ListingInvites\Invites::PLACEHOLDERS as $k => $v)<span class="badge bg-light text-dark border fw-normal"><code>{{ $k }}</code> {{ $v }}</span>@endforeach
    </div>
    <p class="text-muted mb-0 mt-2">Every text must keep <code>{claim_link}</code>. An unsubscribe line is added to every email automatically.</p>
</div></div>

<div class="accordion" id="tpl">
@foreach($rows as $i => $r)
    <div class="accordion-item border-0 shadow-sm rounded-4 mb-2 overflow-hidden">
        <h2 class="accordion-header"><button class="accordion-button {{ $i ? 'collapsed' : '' }}" type="button" data-bs-toggle="collapse" data-bs-target="#tpl{{ $i }}">
            <b class="me-2">{{ $r['title'] }}</b> · {{ $r['levelTitle'] }}
            <span class="badge ms-2 {{ $r['custom'] ? 'bg-primary' : 'bg-light text-muted border' }}">{{ $r['custom'] ? 'changed by staff' : 'built-in text' }}</span></button></h2>
        <div id="tpl{{ $i }}" class="accordion-collapse collapse {{ $i ? '' : 'show' }}" data-bs-parent="#tpl"><div class="accordion-body">
            <form method="POST" action="{{ route('listing-invites.templates.save') }}">
                @csrf
                <input type="hidden" name="type" value="{{ $r['type'] }}"><input type="hidden" name="level" value="{{ $r['level'] }}">
                <label class="form-label fw-semibold mb-1">Subject</label>
                <input type="text" name="subject" class="form-control mb-2" value="{{ $r['s'] }}" maxlength="250" required>
                <label class="form-label fw-semibold mb-1">Message</label>
                <textarea name="body" class="form-control mb-2" rows="16" maxlength="15000" required>{{ $r['b'] }}</textarea>
                <div class="d-flex gap-2 justify-content-end">
                    @if($r['custom'])<button type="submit" name="reset" value="1" formnovalidate class="btn btn-light border" onclick="return confirm('Go back to the built-in text?')">Use built-in text</button>@endif
                    <button type="submit" class="btn btn-primary">Save text</button>
                </div>
            </form>
        </div></div>
    </div>
@endforeach
</div>
@endsection
