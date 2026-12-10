@extends('admin.layouts.master')

@section('title', 'Ask as Enrollzy')

@section('content')
{{-- A question posted by the team: shown at once on Ask Enrollzy as "Enrollzy Counsellor", marked "Checked by Enrollzy". --}}
<div class="mb-4">
    <a href="{{ route('admin.community-questions.index') }}" class="text-decoration-none text-muted"><i class="fas fa-arrow-left me-1"></i> Back to List</a>
    <h3 class="fw-bold mt-2">Ask a question as Enrollzy</h3>
    <p class="text-muted mb-0">It shows on Ask Enrollzy straight away, from "Enrollzy Counsellor". Add the answer from the next page.</p>
</div>

<div class="card border-0 shadow-sm" style="max-width: 760px;">
    <div class="card-body p-4">
        <form action="{{ route('admin.community-questions.store') }}" method="POST">
            @csrf
            <div class="mb-3">
                <label class="form-label fw-bold" for="qCat">Category</label>
                <select name="category_id" id="qCat" class="form-select @error('category_id') is-invalid @enderror" required>
                    <option value="">Choose a category</option>
                    @foreach($categories as $cat)
                        <option value="{{ $cat->id }}" {{ old('category_id') == $cat->id ? 'selected' : '' }}>{{ $cat->name }}</option>
                        @foreach($cat->children as $child)
                            <option value="{{ $child->id }}" {{ old('category_id') == $child->id ? 'selected' : '' }}>-- {{ $child->name }}</option>
                        @endforeach
                    @endforeach
                </select>
                @error('category_id')<div class="invalid-feedback">{{ $message }}</div>@enderror
            </div>
            <div class="mb-3">
                <label class="form-label fw-bold" for="qText">Question</label>
                <textarea name="question_text" id="qText" class="form-control @error('question_text') is-invalid @enderror" rows="4" minlength="15" maxlength="1000" required>{{ old('question_text') }}</textarea>
                @error('question_text')<div class="invalid-feedback">{{ $message }}</div>@enderror
            </div>
            <button type="submit" class="btn btn-primary px-4">Post question</button>
        </form>
    </div>
</div>
@endsection
