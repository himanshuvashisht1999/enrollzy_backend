@extends('admin.layouts.master')

@section('title', 'Moderate Community Questions')

@section('content')
{{-- Community > Questions (Ask Enrollzy): website questions arrive as Pending and show once approved. --}}
<div class="d-flex justify-content-between align-items-center mb-3 flex-wrap gap-2">
    <h3 class="fw-bold mb-0">Community Questions</h3>
    <a href="{{ route('admin.community-questions.create') }}" class="btn btn-primary"><i class="fas fa-plus me-1"></i> Ask as Enrollzy</a>
</div>


<ul class="nav nav-pills mb-3 gap-1">
    @foreach(['' => 'All', 'pending' => 'Waiting for review', 'approved' => 'Approved', 'rejected' => 'Rejected'] as $key => $label)
        <li class="nav-item">
            <a class="nav-link {{ (string) request('status') === (string) $key ? 'active' : '' }}" href="{{ route('admin.community-questions.index', array_filter(['status' => $key, 'search' => request('search'), 'category_id' => request('category_id')])) }}">
                {{ $label }} <span class="badge {{ $key === 'pending' && ($counts['pending'] ?? 0) ? 'bg-warning text-dark' : 'bg-light text-dark' }} ms-1">{{ $key === '' ? $counts->sum() : ($counts[$key] ?? 0) }}</span>
            </a>
        </li>
    @endforeach
</ul>

<div class="card border-0 shadow-sm mb-4">
    <div class="card-body">
        <form action="{{ route('admin.community-questions.index') }}" method="GET" class="row g-3">
            <input type="hidden" name="status" value="{{ request('status') }}">
            <div class="col-md-6">
                <input type="text" name="search" class="form-control" placeholder="Search questions..." value="{{ request('search') }}">
            </div>
            <div class="col-md-4">
                <select name="category_id" class="form-select">
                    <option value="">All Categories</option>
                    @foreach($categories as $cat)
                        <option value="{{ $cat->id }}" {{ request('category_id') == $cat->id ? 'selected' : '' }}>{{ $cat->name }}</option>
                        @foreach($cat->children as $child)
                            <option value="{{ $child->id }}" {{ request('category_id') == $child->id ? 'selected' : '' }}>-- {{ $child->name }}</option>
                        @endforeach
                    @endforeach
                </select>
            </div>
            <div class="col-md-2">
                <button type="submit" class="btn btn-dark w-100">Filter</button>
            </div>
        </form>
    </div>
</div>

<div class="card border-0 shadow-sm">
    <div class="card-body p-0">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0">
                <thead class="bg-light">
                    <tr>
                        <th class="ps-4">Question</th>
                        <th>Asked by</th>
                        <th>Category</th>
                        <th>Answers</th>
                        <th>Status</th>
                        <th class="text-end pe-4">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($questions as $question)
                    <tr>
                        <td class="ps-4" style="max-width: 420px;">
                            <a href="{{ route('admin.community-questions.edit', $question->id) }}" class="d-block fw-bold text-dark text-decoration-none">{{ Str::limit($question->question_text, 100) }}</a>
                            <small class="text-muted">{{ $question->created_at?->format('d M Y, h:i A') }}@if($question->edited_at) · edited by the author @endif</small>
                            @if($question->image)
                                <a href="{{ env('APP_ENV') == 'local' ? 'http://127.0.0.1:8000' : 'https://enrollzy.com' }}/{{ ltrim($question->image, '/') }}" target="_blank" class="text-primary small ms-2">View Image</a>
                            @endif
                            @if($reports[$question->id] ?? 0)
                                <a href="{{ route('admin.community-reports.index') }}" class="badge bg-danger text-decoration-none ms-1"><i class="fas fa-flag"></i> {{ $reports[$question->id] }} {{ Str::plural('report', $reports[$question->id]) }}</a>
                            @endif
                        </td>
                        <td>@if($question->admin_id)<span class="badge bg-primary">Enrollzy</span>@else{{ $question->user->name ?? ($question->user->mobile ?? 'Deleted user') }}@endif</td>
                        <td><span class="badge bg-light text-dark">{{ $question->category->name ?? '-' }}</span></td>
                        <td>
                            {{ $question->answers_count }}
                            @if($question->pending_answers_count)<a href="{{ route('admin.community-replies.index', ['status' => 'pending']) }}" class="badge bg-warning text-dark text-decoration-none ms-1">+{{ $question->pending_answers_count }} waiting</a>@endif
                        </td>
                        <td>
                            @if($question->status == 'approved')
                                <span class="badge bg-success">Approved</span>
                            @elseif($question->status == 'rejected')
                                <span class="badge bg-danger">Rejected</span>
                            @else
                                <span class="badge bg-warning text-dark">Pending</span>
                            @endif
                            @if(!$question->is_active)<span class="badge bg-secondary">Disabled</span>@endif
                            @if($question->is_verified)<span class="badge bg-info text-dark" title="Shows &quot;Checked by Enrollzy&quot; on the website">Verified</span>@endif
                        </td>
                        <td class="text-end pe-4 text-nowrap">
                            @if($question->status !== 'approved')
                                <form action="{{ route('admin.community-questions.moderate', $question->id) }}" method="POST" class="d-inline">@csrf @method('PATCH')
                                    <input type="hidden" name="status" value="approved">
                                    <button type="submit" class="btn btn-sm btn-success me-1" title="Approve: show on the website"><i class="fas fa-check"></i></button>
                                </form>
                            @endif
                            @if($question->status === 'pending')
                                <form action="{{ route('admin.community-questions.moderate', $question->id) }}" method="POST" class="d-inline">@csrf @method('PATCH')
                                    <input type="hidden" name="status" value="rejected">
                                    <button type="submit" class="btn btn-sm btn-outline-danger me-1" title="Reject"><i class="fas fa-ban"></i></button>
                                </form>
                            @endif
                            <form action="{{ route('admin.community-questions.toggle-verify', $question->id) }}" method="POST" class="d-inline">@csrf @method('PATCH')
                                <button type="submit" class="btn btn-sm {{ $question->is_verified ? 'btn-info' : 'btn-outline-info' }} me-1" title="{{ $question->is_verified ? 'Remove the &quot;Checked by Enrollzy&quot; mark' : 'Mark &quot;Checked by Enrollzy&quot;' }}"><i class="fas fa-certificate"></i></button>
                            </form>
                            <form action="{{ route('admin.community-questions.toggle-active', $question->id) }}" method="POST" class="d-inline">@csrf @method('PATCH')
                                <button type="submit" class="btn btn-sm {{ $question->is_active ? 'btn-secondary' : 'btn-outline-secondary' }} me-1" title="{{ $question->is_active ? 'Disable (hide on the website)' : 'Enable' }}"><i class="fas {{ $question->is_active ? 'fa-eye-slash' : 'fa-eye' }}"></i></button>
                            </form>
                            <a href="{{ route('admin.community-questions.edit', $question->id) }}" class="btn btn-sm btn-outline-primary me-1" title="Edit, see answers, answer as Enrollzy"><i class="fas fa-edit"></i></a>
                            <form action="{{ route('admin.community-questions.destroy', $question->id) }}" method="POST" class="d-inline">@csrf @method('DELETE')
                                <button type="submit" class="btn btn-sm btn-outline-danger" onclick="return confirm('Delete this question and all its answers for good?')" title="Delete"><i class="fas fa-trash"></i></button>
                            </form>
                        </td>
                    </tr>
                    @empty
                    <tr><td colspan="6" class="text-center py-5 text-muted">No questions found.</td></tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if($questions->hasPages())
    <div class="card-footer bg-white">{{ $questions->links() }}</div>
    @endif
</div>
@endsection
