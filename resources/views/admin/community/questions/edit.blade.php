@extends('admin.layouts.master')

@section('title', 'Edit Community Question')

@section('content')
{{-- One Ask Enrollzy question: edit / approve it, mark it "Checked by Enrollzy", moderate its answers, answer as
     Enrollzy (shown at once), and see what visitors reported. --}}
<div class="mb-4 d-flex justify-content-between align-items-end flex-wrap gap-2">
    <div>
        <a href="{{ route('admin.community-questions.index') }}" class="text-decoration-none text-muted"><i class="fas fa-arrow-left me-1"></i> Back to List</a>
        <h3 class="fw-bold mt-2 mb-0">Community Question</h3>
    </div>
    @if($question->status === 'approved' && $question->is_active)
        <a href="{{ $websiteUrl }}" target="_blank" rel="noopener" class="btn btn-outline-primary btn-sm"><i class="fas fa-external-link-alt me-1"></i> Open on the website</a>
    @endif
</div>


<div class="row g-4">
    <div class="col-lg-8">
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-body p-4">
                <form action="{{ route('admin.community-questions.update', $question->id) }}" method="POST">
                    @csrf
                    @method('PUT')
                    <div class="mb-3">
                        <label class="form-label fw-bold">Question Text</label>
                        <textarea name="question_text" class="form-control @error('question_text') is-invalid @enderror" rows="5" required>{{ old('question_text', $question->question_text) }}</textarea>
                        @error('question_text') <div class="invalid-feedback">{{ $message }}</div> @enderror
                    </div>

                    <div class="row g-3 mb-3">
                        <div class="col-md-6">
                            <label class="form-label fw-bold">Category</label>
                            <select name="category_id" class="form-select @error('category_id') is-invalid @enderror" required>
                                @foreach($categories as $cat)
                                    <option value="{{ $cat->id }}" {{ $question->category_id == $cat->id ? 'selected' : '' }}>{{ $cat->name }}</option>
                                    @foreach($cat->children as $child)
                                        <option value="{{ $child->id }}" {{ $question->category_id == $child->id ? 'selected' : '' }}>-- {{ $child->name }}</option>
                                    @endforeach
                                @endforeach
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label fw-bold">Moderation Status</label>
                            <select name="status" class="form-select">
                                <option value="pending" {{ $question->status == 'pending' ? 'selected' : '' }}>Pending</option>
                                <option value="approved" {{ $question->status == 'approved' ? 'selected' : '' }}>Approved (shown)</option>
                                <option value="rejected" {{ $question->status == 'rejected' ? 'selected' : '' }}>Rejected</option>
                            </select>
                        </div>
                        <div class="col-md-3">
                            <label class="form-label fw-bold">Enable/Disable</label>
                            <select name="is_active" class="form-select">
                                <option value="1" {{ $question->is_active ? 'selected' : '' }}>Active (Visible)</option>
                                <option value="0" {{ !$question->is_active ? 'selected' : '' }}>Disabled (Hidden)</option>
                            </select>
                        </div>
                    </div>
                    <div class="form-check mb-3">
                        <input class="form-check-input" type="checkbox" name="is_verified" value="1" id="qVerified" {{ $question->is_verified ? 'checked' : '' }}>
                        <label class="form-check-label" for="qVerified">Checked by Enrollzy <span class="text-muted small">(a green mark on the website: the team has checked this question and its answers)</span></label>
                    </div>

                    @if($question->image)
                    <div class="mb-3">
                        <label class="form-label fw-bold">Picture</label>
                        <div><img src="{{ env('APP_ENV') == 'local' ? 'http://127.0.0.1:8000' : 'https://enrollzy.com' }}/{{ ltrim($question->image, '/') }}" class="img-fluid rounded border" style="max-height: 300px;" alt=""></div>
                    </div>
                    @endif

                    <button type="submit" class="btn btn-primary px-4">Update Question</button>
                </form>
            </div>
        </div>

        {{-- answers --}}
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3"><h6 class="mb-0 fw-bold">Answers ({{ $answers->count() }})</h6></div>
            <div class="card-body">
                @forelse($answers as $a)
                    <div class="border rounded p-3 mb-3 {{ (int) $question->best_reply_id === (int) $a->id ? 'border-warning' : '' }}">
                        <div class="d-flex justify-content-between flex-wrap gap-2 mb-2">
                            <div class="small">
                                <strong>@if($a->admin_id)Enrollzy Counsellor @else{{ $a->user->name ?? ($a->user->mobile ?? 'Deleted user') }}@endif</strong>
                                <span class="text-muted">· {{ $a->created_at?->format('d M Y, h:i A') }}@if($a->edited_at) · edited @endif · {{ $a->likes_count }} helpful</span>
                                @if((int) $question->best_reply_id === (int) $a->id)<span class="badge bg-warning text-dark ms-1">Best answer</span>@endif
                            </div>
                            <div>
                                @if($a->status == 'approved')<span class="badge bg-success">Approved</span>@elseif($a->status == 'rejected')<span class="badge bg-danger">Rejected</span>@else<span class="badge bg-warning text-dark">Pending</span>@endif
                                @if(!$a->is_active)<span class="badge bg-secondary">Disabled</span>@endif
                            </div>
                        </div>
                        <p class="mb-2" style="white-space: pre-line;">{{ $a->content }}</p>
                        <div class="d-flex gap-1 flex-wrap">
                            @if($a->status !== 'approved')
                                <form action="{{ route('admin.community-replies.moderate', $a->id) }}" method="POST">@csrf @method('PATCH')<input type="hidden" name="status" value="approved"><button class="btn btn-sm btn-success"><i class="fas fa-check me-1"></i>Approve</button></form>
                            @endif
                            @if($a->status === 'pending')
                                <form action="{{ route('admin.community-replies.moderate', $a->id) }}" method="POST">@csrf @method('PATCH')<input type="hidden" name="status" value="rejected"><button class="btn btn-sm btn-outline-danger"><i class="fas fa-ban me-1"></i>Reject</button></form>
                            @endif
                            <a href="{{ route('admin.community-replies.edit', $a->id) }}" class="btn btn-sm btn-outline-primary"><i class="fas fa-edit me-1"></i>Edit</a>
                        </div>
                    </div>
                @empty
                    <p class="text-muted mb-0">No answers yet.</p>
                @endforelse

                <form action="{{ route('admin.community-questions.answer', $question->id) }}" method="POST" class="mt-3">
                    @csrf
                    <label class="form-label fw-bold" for="officialAnswer">Answer as Enrollzy</label>
                    <textarea name="content" id="officialAnswer" class="form-control @error('content') is-invalid @enderror" rows="5" minlength="10" maxlength="5000" placeholder="Shown at once on the website as &quot;Enrollzy Counsellor&quot;" required>{{ old('content') }}</textarea>
                    @error('content')<div class="invalid-feedback">{{ $message }}</div>@enderror
                    <button type="submit" class="btn btn-primary mt-2" @if($question->status !== 'approved') title="Approve the question first so the answer can be seen" @endif><i class="fas fa-reply me-1"></i> Post answer</button>
                </form>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card border-0 shadow-sm mb-4">
            <div class="card-header bg-white py-3"><h6 class="mb-0 fw-bold">Asked by</h6></div>
            <div class="card-body">
                @if($question->admin_id)
                    <p class="fw-bold fs-5 mb-3">Enrollzy Counsellor <span class="text-muted small">(staff)</span></p>
                @else
                    <p class="fw-bold fs-5 mb-1">{{ $question->user->name ?? 'Unknown User' }}</p>
                    <p class="text-muted small mb-3">{{ $question->user->mobile ?? '' }}{{ !empty($question->user->email) ? ' · ' . $question->user->email : '' }}</p>
                @endif
                <p class="mb-1 text-muted small">Asked on</p>
                <p class="mb-2">{{ $question->created_at?->format('d M Y, h:i A') }}</p>
                <p class="mb-1 text-muted small">Views</p>
                <p class="mb-0">{{ $question->views }}</p>
            </div>
        </div>

        <div class="card border-0 shadow-sm">
            <div class="card-header bg-white py-3"><h6 class="mb-0 fw-bold">Reports ({{ $reports->count() }})</h6></div>
            <div class="card-body">
                @forelse($reports as $r)
                    <div class="small mb-2 pb-2 border-bottom">
                        <strong>{{ \App\Http\Controllers\Admin\CommunityReportController::REASONS[$r->reason] ?? $r->reason }}</strong>
                        <span class="badge {{ $r->status === 'open' ? 'bg-danger' : 'bg-light text-dark' }} ms-1">{{ ucfirst($r->status) }}</span>
                        @if($r->note)<div class="text-muted">{{ $r->note }}</div>@endif
                        <div class="text-muted">{{ \Carbon\Carbon::parse($r->created_at)->format('d M Y') }}</div>
                    </div>
                @empty
                    <p class="text-muted small mb-0">Nobody has reported this question.</p>
                @endforelse
                @if($reports->where('status', 'open')->isNotEmpty())
                    <a href="{{ route('admin.community-reports.index') }}" class="btn btn-sm btn-outline-danger mt-2">Review in Reports</a>
                @endif
            </div>
        </div>
    </div>
</div>
@endsection
