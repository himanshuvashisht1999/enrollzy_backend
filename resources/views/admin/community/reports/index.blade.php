@extends('admin.layouts.master')

@section('title', 'Community Reports')

@section('content')
{{-- Community > Reports: posts website visitors reported. Three reports from different accounts hide a post until
     the team decides here: Keep (shown again) or Remove (rejected). --}}
<div class="mb-3">
    <h3 class="fw-bold mb-1">Reported posts</h3>
    <p class="text-muted mb-0">A post reported by three different visitors is hidden from the website until you decide here.</p>
</div>


<ul class="nav nav-pills mb-3 gap-1">
    @foreach(['open' => 'To review', 'dismissed' => 'Kept', 'removed' => 'Removed'] as $key => $label)
        <li class="nav-item"><a class="nav-link {{ $status === $key ? 'active' : '' }}" href="{{ route('admin.community-reports.index', ['status' => $key]) }}">{{ $label }} <span class="badge {{ $key === 'open' && ($counts['open'] ?? 0) ? 'bg-danger' : 'bg-light text-dark' }} ms-1">{{ $counts[$key] ?? 0 }}</span></a></li>
    @endforeach
</ul>

@forelse($groups as $g)
    @php
        $post = $g->reportable_type === 'question' ? ($questions[$g->reportable_id] ?? null) : ($replies[$g->reportable_id] ?? null);
        $list = $details[$g->reportable_type . ':' . $g->reportable_id] ?? collect();
        $question = $g->reportable_type === 'question' ? $post : optional($post)->question;
    @endphp
    <div class="card border-0 shadow-sm mb-3">
        <div class="card-body">
            <div class="d-flex justify-content-between flex-wrap gap-2 mb-2">
                <div>
                    <span class="badge bg-dark">{{ $g->reportable_type === 'question' ? 'Question' : 'Answer' }}</span>
                    <span class="badge bg-danger">{{ $g->n }} {{ Str::plural('report', $g->n) }}</span>
                    @if($post)
                        @if($post->status === 'approved')<span class="badge bg-success">Shown</span>@elseif($post->status === 'pending')<span class="badge bg-warning text-dark">Hidden until you decide</span>@else<span class="badge bg-secondary">Rejected</span>@endif
                    @endif
                </div>
                <small class="text-muted">Last report {{ \Carbon\Carbon::parse($g->last_at)->diffForHumans() }}</small>
            </div>
            @if($post)
                <p class="mb-1" style="white-space: pre-line;">{{ Str::limit($g->reportable_type === 'question' ? $post->question_text : $post->content, 600) }}</p>
                <p class="small text-muted mb-2">
                    By @if($post->admin_id)Enrollzy Counsellor @else{{ $post->user->name ?? ($post->user->mobile ?? 'deleted user') }}@endif
                    @if($question) · <a href="{{ route('admin.community-questions.edit', $question->id) }}">open the question</a>@endif
                </p>
            @else
                <p class="text-muted">This post has been deleted.</p>
            @endif
            <ul class="small mb-3">
                @foreach($list as $r)
                    <li><strong>{{ $reasons[$r->reason] ?? $r->reason }}</strong>@if($r->note): {{ $r->note }}@endif <span class="text-muted">({{ \Carbon\Carbon::parse($r->created_at)->format('d M Y') }})</span></li>
                @endforeach
            </ul>
            @if($status === 'open')
                <div class="d-flex gap-2">
                    <form action="{{ route('admin.community-reports.decide') }}" method="POST">@csrf
                        <input type="hidden" name="type" value="{{ $g->reportable_type }}"><input type="hidden" name="id" value="{{ $g->reportable_id }}"><input type="hidden" name="decision" value="keep">
                        <button class="btn btn-sm btn-outline-success"><i class="fas fa-check me-1"></i> Keep the post</button>
                    </form>
                    <form action="{{ route('admin.community-reports.decide') }}" method="POST">@csrf
                        <input type="hidden" name="type" value="{{ $g->reportable_type }}"><input type="hidden" name="id" value="{{ $g->reportable_id }}"><input type="hidden" name="decision" value="remove">
                        <button class="btn btn-sm btn-danger" onclick="return confirm('Remove this post from the website?')"><i class="fas fa-ban me-1"></i> Remove the post</button>
                    </form>
                </div>
            @endif
        </div>
    </div>
@empty
    <div class="card border-0 shadow-sm"><div class="card-body text-center text-muted py-5">{{ $status === 'open' ? 'Nothing to review. No open reports.' : 'Nothing here.' }}</div></div>
@endforelse

{{ $groups->links() }}
@endsection
