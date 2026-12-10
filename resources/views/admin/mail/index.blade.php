@extends('admin.layouts.master')

@section('title', 'Mail')

@section('content')
<div class="container-fluid">
    @include('admin.mail._top')
    @php
        $staffQ = ($other ? ['staff' => $owner->id] : []) + ['box' => $box->id];
        $roleOrder = ['inbox' => 1, 'starred' => 2, 'important' => 3, 'sent' => 4, 'drafts' => 5, 'all' => 6, 'spam' => 7, 'trash' => 8];
        $icons = ['inbox' => 'fa-inbox', 'starred' => 'fa-star', 'important' => 'fa-bookmark', 'sent' => 'fa-paper-plane', 'drafts' => 'fa-file-alt', 'all' => 'fa-archive', 'spam' => 'fa-ban', 'trash' => 'fa-trash'];
        $sorted = collect($folders)->sortBy(fn ($f, $n) => [$roleOrder[$f['role']] ?? 50, $f['label']]);
    @endphp
    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error') || $error)<div class="alert alert-danger py-2">{{ session('error') ?: $error }}
        @if(!$other && ($box->status ?? '') === 'login_failed') <a href="#ml-settings" data-bs-toggle="collapse">Enter a new app password</a>@endif</div>@endif

    <div class="ml-wrap">
        <div>
            <div class="card border-0 shadow-sm rounded-4 p-2 ml-folders">
                @foreach($sorted as $name => $f)
                    <a href="{{ route('admin.mail.index', $staffQ + ['folder' => $name]) }}" class="{{ $name === $folder ? 'on' : '' }}"><i class="fas {{ $icons[$f['role']] ?? 'fa-folder' }}" style="width:16px"></i> {{ $f['label'] === 'INBOX' ? 'Inbox' : $f['label'] }}</a>
                @endforeach
            </div>
            @if(!$other)
                <div class="mt-2 small"><a href="#ml-settings" data-bs-toggle="collapse"><i class="fas fa-cog me-1"></i> Mail settings ({{ $box->email }})</a></div>
                <div class="collapse mt-2" id="ml-settings">
                    <div class="card border-0 shadow-sm rounded-4 p-3">
                        <form method="POST" action="{{ route('admin.mail.settings') }}" autocomplete="off">
                            @csrf<input type="hidden" name="box" value="{{ $box->id }}">
                            <label class="form-label small fw-bold">Name on emails</label>
                            <input name="display_name" class="form-control form-control-sm mb-2" value="{{ $box->display_name }}" maxlength="120">
                            <label class="form-label small fw-bold">Signature</label>
                            <textarea name="signature" class="form-control form-control-sm mb-2" rows="3" maxlength="2000">{{ $box->signature }}</textarea>
                            <label class="form-label small fw-bold">New app password (only if changed)</label>
                            <input type="password" name="app_password" class="form-control form-control-sm mb-2" autocomplete="new-password">
                            <button class="btn btn-primary btn-sm w-100">Save</button>
                        </form>
                        <form method="POST" action="{{ route('admin.mail.disconnect') }}" class="mt-2" onsubmit="return confirm('Disconnect {{ $box->email }} from the CRM? Your mail stays in Gmail.');">
                            @csrf<input type="hidden" name="box" value="{{ $box->id }}"><button class="btn btn-outline-danger btn-sm w-100">Disconnect {{ $box->email }}</button>
                        </form>
                    </div>
                </div>
            @endif
        </div>
        <div>
            <form method="GET" class="d-flex gap-2 mb-2">
                @if($other)<input type="hidden" name="staff" value="{{ $owner->id }}">@endif
                <input type="hidden" name="box" value="{{ $box->id }}">
                <input type="hidden" name="folder" value="{{ $folder }}">
                <input name="q" value="{{ $q }}" class="form-control form-control-sm" placeholder="Search mail (Gmail search: from:name, subject:fees, has:attachment ...)">
                <button class="btn btn-outline-secondary btn-sm px-3"><i class="fas fa-search"></i></button>
            </form>
            <div class="card border-0 shadow-sm rounded-4 overflow-hidden ml-list">
                @forelse($messages as $m)
                    @php
                        $people = ($folders[$folder]['role'] ?? '') === 'sent' ? $m['to'] : $m['from'];
                        $who = collect($people)->map(fn ($a) => $a['name'] ?: $a['email'])->implode(', ');
                    @endphp
                    <a href="{{ route('admin.mail.show', $staffQ + ['uid' => $m['uid'], 'folder' => $folder]) }}" class="row-link {{ $m['seen'] ? 'read' : 'unread' }}">
                        <span class="who">{{ $who ?: '(no sender)' }}</span>
                        <span class="subj">{{ $m['subject'] ?: '(no subject)' }} @if($m['attachment'])<i class="fas fa-paperclip text-muted ms-1"></i>@endif</span>
                        <span class="when">{{ $m['date'] ? ($m['date']->isToday() ? $m['date']->format('H:i') : $m['date']->format('d M')) : '' }}</span>
                    </a>
                @empty
                    <div class="p-4 text-center text-muted">{{ $error ? 'Could not load mail.' : ($q !== '' ? 'No email matches this search.' : 'No email in this folder.') }}</div>
                @endforelse
            </div>
            @if($pages > 1)
                <div class="d-flex justify-content-between align-items-center mt-2 small">
                    <span class="text-muted">{{ number_format($total) }} emails · page {{ $page }} of {{ $pages }}</span>
                    <span class="d-flex gap-2">
                        @if($page > 1)<a class="btn btn-outline-secondary btn-sm" href="{{ route('admin.mail.index', $staffQ + array_filter(['folder' => $folder, 'q' => $q, 'page' => $page - 1])) }}">Newer</a>@endif
                        @if($page < $pages)<a class="btn btn-outline-secondary btn-sm" href="{{ route('admin.mail.index', $staffQ + array_filter(['folder' => $folder, 'q' => $q, 'page' => $page + 1])) }}">Older</a>@endif
                    </span>
                </div>
            @endif
        </div>
    </div>
</div>
@endsection
