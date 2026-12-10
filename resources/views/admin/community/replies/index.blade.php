@extends('admin.layouts.master')

@section('title', 'Moderate Community Replies')

@section('content')
<div class="d-flex justify-content-between align-items-center mb-3">
    <h3 class="fw-bold mb-0">Community Answers / Replies</h3>
</div>
{{-- Answers from the website arrive as Pending; approving one shows it and emails the asker (when they have an email). --}}
<ul class="nav nav-pills mb-3 gap-1">
    @foreach(["" => "All", "pending" => "Waiting for review", "approved" => "Approved", "rejected" => "Rejected"] as $key => $label)
        <li class="nav-item"><a class="nav-link {{ (string) request("status") === (string) $key ? "active" : "" }}" href="{{ route("admin.community-replies.index", array_filter(["status" => $key, "search" => request("search")])) }}">{{ $label }} <span class="badge {{ $key === "pending" && ($counts["pending"] ?? 0) ? "bg-warning text-dark" : "bg-light text-dark" }} ms-1">{{ $key === "" ? $counts->sum() : ($counts[$key] ?? 0) }}</span></a></li>
    @endforeach
</ul>

<div class="card border-0 shadow-sm mb-4">
    <div class="card-body">
        <form action="{{ route('admin.community-replies.index') }}" method="GET" class="row g-3">
            <div class="col-md-5">
                <input type="text" name="search" class="form-control" placeholder="Search replies..." value="{{ request('search') }}">
            </div>
            <div class="col-md-5">
                <select name="status" class="form-select">
                    <option value="">All Status</option>
                    <option value="pending" {{ request('status') == 'pending' ? 'selected' : '' }}>Pending</option>
                    <option value="approved" {{ request('status') == 'approved' ? 'selected' : '' }}>Approved</option>
                    <option value="rejected" {{ request('status') == 'rejected' ? 'selected' : '' }}>Rejected</option>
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
                        <th class="ps-4">Reply Content</th>
                        <th>Question</th>
                        <th>User</th>
                        <th>Status</th>
                        <th class="text-end pe-4">Actions</th>
                    </tr>
                </thead>
                <tbody>
                    @forelse($replies as $reply)
                    <tr>
                        <td class="ps-4">
                            <span class="d-block" title="{{ $reply->content }}">{{ Str::limit($reply->content, 160) }}</span>
                            <small class="text-muted">{{ $reply->created_at?->format("d M Y, h:i A") }}@if($reply->edited_at) · edited by the author @endif</small>
                            @if($reports[$reply->id] ?? 0)<a href="{{ route("admin.community-reports.index") }}" class="badge bg-danger text-decoration-none ms-1"><i class="fas fa-flag"></i> {{ $reports[$reply->id] }} {{ Str::plural("report", $reports[$reply->id]) }}</a>@endif
                            @if($reply->image)
                                <a href="{{ env('APP_ENV') == 'local' ? 'http://127.0.0.1:8000' : 'https://enrollzy.com' }}/{{ ltrim($reply->image, '/') }}" target="_blank" class="text-primary small mt-1 d-inline-block">View Image</a>
                            @endif
                        </td>
                        <td>
                            @if($reply->question)
                                <a href="{{ route('admin.community-questions.edit', $reply->question_id) }}" class="text-decoration-none">
                                    {{ Str::limit($reply->question->question_text, 50) }}
                                </a>
                            @else
                                <span class="text-muted">Deleted Question</span>
                            @endif
                        </td>
                        <td>@if($reply->admin_id)<span class="badge bg-primary">Enrollzy</span>@else{{ $reply->user->name ?? ($reply->user->mobile ?? 'Deleted user') }}@endif</td>
                        <td>
                            @if($reply->status == 'approved')
                                <span class="badge bg-success">Approved</span>
                            @elseif($reply->status == 'rejected')
                                <span class="badge bg-danger">Rejected</span>
                            @else
                                <span class="badge bg-warning text-dark">Pending</span>
                            @endif
                            
                            @if($reply->is_active)
                                <span class="badge bg-info">Active</span>
                            @else
                                <span class="badge bg-secondary">Disabled</span>
                            @endif
                        </td>
                        <td class="text-end pe-4 text-nowrap">
                            @if($reply->status !== "approved")
                                <form action="{{ route("admin.community-replies.moderate", $reply->id) }}" method="POST" class="d-inline">@csrf @method("PATCH")<input type="hidden" name="status" value="approved"><button type="submit" class="btn btn-sm btn-success me-1" title="Approve: show on the website"><i class="fas fa-check"></i></button></form>
                            @endif
                            @if($reply->status === "pending")
                                <form action="{{ route("admin.community-replies.moderate", $reply->id) }}" method="POST" class="d-inline">@csrf @method("PATCH")<input type="hidden" name="status" value="rejected"><button type="submit" class="btn btn-sm btn-outline-danger me-1" title="Reject"><i class="fas fa-ban"></i></button></form>
                            @endif
                            <form action="{{ route('admin.community-replies.toggle-active', $reply->id) }}" method="POST" class="d-inline" title="Toggle Enable/Disable">
                                @csrf
                                @method('PATCH')
                                <button type="submit" class="btn btn-sm {{ $reply->is_active ? 'btn-secondary' : 'btn-info' }} me-1">
                                    <i class="fas {{ $reply->is_active ? 'fa-eye-slash' : 'fa-eye' }}"></i>
                                </button>
                            </form>
                            <a href="{{ route('admin.community-replies.edit', $reply->id) }}" class="btn btn-sm btn-outline-primary me-1">
                                <i class="fas fa-edit"></i>
                            </a>
                            <form action="{{ route('admin.community-replies.destroy', $reply->id) }}" method="POST" class="d-inline">
                                @csrf
                                @method('DELETE')
                                <button type="submit" class="btn btn-sm btn-outline-danger" onclick="return confirm('Are you sure?')">
                                    <i class="fas fa-trash"></i>
                                </button>
                            </form>
                        </td>
                    </tr>
                    @empty
                    <tr>
                        <td colspan="5" class="text-center py-5 text-muted">No replies found.</td>
                    </tr>
                    @endforelse
                </tbody>
            </table>
        </div>
    </div>
    @if($replies->hasPages())
    <div class="card-footer bg-white">
        {{ $replies->links() }}
    </div>
    @endif
</div>
@endsection
