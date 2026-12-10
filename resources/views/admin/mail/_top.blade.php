{{-- 5 Dec 2026: top bar of the Mail pages. $owner, $box (nullable), $boxes (the owner's mailboxes), $other (an admin looking at someone else's mailbox) --}}
@push('css')
<style>
    .ml-wrap { display: grid; grid-template-columns: 210px minmax(0, 1fr); gap: 16px; }
    @media (max-width: 900px) { .ml-wrap { grid-template-columns: 1fr; } }
    .ml-folders a { display: flex; align-items: center; gap: 8px; padding: 7px 12px; border-radius: 10px; color: #344054; text-decoration: none; font-size: .9rem; }
    .ml-folders a:hover { background: #f2f4f7; } .ml-folders a.on { background: #fde8e8; color: #b42318; font-weight: 600; }
    .ml-list a.row-link { display: grid; grid-template-columns: 210px minmax(0, 1fr) 90px; gap: 12px; padding: 10px 14px; border-bottom: 1px solid #f0f1f3; color: #344054; text-decoration: none; align-items: center; }
    .ml-list a.row-link:hover { background: #f8f9fb; } .ml-list a.unread { font-weight: 700; color: #101828; background: #fff; }
    .ml-list a.read { background: #fbfbfc; }
    .ml-list .who, .ml-list .subj { white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }
    .ml-list .when { text-align: right; font-size: .8rem; color: #667085; }
    @media (max-width: 700px) { .ml-list a.row-link { grid-template-columns: 1fr; gap: 2px; } .ml-list .when { text-align: left; } }
    .ml-banner { background: #fff4e5; border: 1px solid #f5d39b; color: #7a4b00; border-radius: 12px; padding: 8px 14px; font-size: .88rem; }
    .ml-boxes { display: flex; flex-wrap: wrap; gap: 6px; }
    .ml-boxes a { display: inline-flex; align-items: center; gap: 6px; padding: 5px 12px; border-radius: 999px; border: 1px solid #e4e7ec; background: #fff; color: #344054; font-size: .85rem; text-decoration: none; }
    .ml-boxes a.on { background: #b42318; border-color: #b42318; color: #fff; font-weight: 600; }
    .ml-boxes a .dot { width: 7px; height: 7px; border-radius: 50%; background: #12b76a; } .ml-boxes a .dot.bad { background: #f04438; }
    @media (max-width: 576px) { .ml-boxes { justify-content: center; } }
</style>
@endpush
@php $boxes = $boxes ?? collect(); $staffQ = ($other ?? false) ? ['staff' => $owner->id] : []; @endphp
<div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-2">
    <div>
        <h4 class="mb-0 fw-bold"><i class="fas fa-envelope text-danger me-1"></i> {{ $other ? 'Mail of ' . $owner->name : 'My Mail' }}</h4>
        @if($box ?? null)<div class="text-muted small">{{ $box->email }} · read and sent through Gmail</div>@endif
    </div>
    <div class="d-flex gap-2">
        @if(!$other && ($box ?? null))<a href="{{ route('admin.mail.compose', ['box' => $box->id]) }}" class="btn btn-danger btn-sm"><i class="fas fa-pen me-1"></i> Compose</a>@endif
        @if(\App\Http\Controllers\Admin\MailController::canAdmin(auth()->user()))<a href="{{ route('admin.mailboxes.index') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-inbox me-1"></i> Staff mailboxes</a>@endif
    </div>
</div>
@if($boxes->count() > 1 || (!$other && ($box ?? null)))
    {{-- mailbox switcher: every Gmail connected to this CRM account --}}
    <div class="ml-boxes mb-3">
        @foreach($boxes as $b)
            <a href="{{ route('admin.mail.index', $staffQ + ['box' => $b->id]) }}" class="{{ ($box ?? null) && $b->id === $box->id ? 'on' : '' }}" title="{{ $b->status === 'ok' ? 'Connected' : ($b->last_error ?: 'Problem') }}">
                <span class="dot {{ $b->status === 'ok' ? '' : 'bad' }}"></span>{{ $b->email }}</a>
        @endforeach
        @if(!$other)<a href="{{ route('admin.mail.index', ['add' => 1]) }}"><i class="fas fa-plus"></i> Connect another Gmail</a>@endif
    </div>
@endif
@if($other)
    <div class="ml-banner mb-3"><i class="fas fa-user-shield me-1"></i> You are reading {{ $owner->name }}'s mailbox as an admin (read only). This visit is recorded.
        <a href="{{ route('admin.mail.index') }}" class="ms-2">Back to my mail</a></div>
@endif
