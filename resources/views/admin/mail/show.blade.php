@extends('admin.layouts.master')

@section('title', $msg->header('subject') ?: 'Email')

@section('content')
<div class="container-fluid">
    @include('admin.mail._top')
    @php
        $staffQ = ($other ? ['staff' => $owner->id] : []) + ['box' => $box->id];
        $fmt = fn ($v) => collect(\App\Support\Mail\MimeMessage::addresses($v))->map(fn ($a) => $a['name'] ? $a['name'] . ' <' . $a['email'] . '>' : $a['email'])->implode(', ');
        // the email's HTML in a sandboxed frame: no scripts, no access to the CRM; links open in a new tab
        $html = $msg->html !== '' ? $msg->html : '<pre style="white-space:pre-wrap;font-family:Arial,sans-serif;font-size:14px">' . e($msg->text) . '</pre>';
        $doc = '<!DOCTYPE html><html><head><meta charset="utf-8"><base target="_blank"><style>body{font-family:Arial,sans-serif;font-size:14px;color:#222;margin:12px;word-wrap:break-word}img{max-width:100%;height:auto}</style></head><body>' . $html . '</body></html>';
    @endphp
    <div class="d-flex flex-wrap gap-2 mb-2">
        <a href="{{ route('admin.mail.index', $staffQ + ['folder' => $folder]) }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-arrow-left me-1"></i> Back</a>
        @if(!$other)
            <a href="{{ route('admin.mail.compose', ['box' => $box->id, 'uid' => $uid, 'folder' => $folder, 'mode' => 'reply']) }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-reply me-1"></i> Reply</a>
            <a href="{{ route('admin.mail.compose', ['box' => $box->id, 'uid' => $uid, 'folder' => $folder, 'mode' => 'all']) }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-reply-all me-1"></i> Reply all</a>
            <a href="{{ route('admin.mail.compose', ['box' => $box->id, 'uid' => $uid, 'folder' => $folder, 'mode' => 'forward']) }}" class="btn btn-outline-primary btn-sm"><i class="fas fa-share me-1"></i> Forward</a>
        @endif
    </div>
    <div class="card border-0 shadow-sm rounded-4">
        <div class="card-body">
            <h5 class="fw-bold mb-2">{{ $msg->header('subject') ?: '(no subject)' }}</h5>
            <div class="small"><b>From:</b> {{ $fmt($msg->header('from')) }}</div>
            <div class="small"><b>To:</b> {{ $fmt($msg->header('to')) }}</div>
            @if($msg->header('cc'))<div class="small"><b>Cc:</b> {{ $fmt($msg->header('cc')) }}</div>@endif
            <div class="small text-muted mb-3">{{ rescue(fn () => \Carbon\Carbon::parse($msg->header('date'))->setTimezone(config('app.timezone'))->format('d M Y, H:i'), $msg->header('date'), false) }}</div>
            @if($files = $msg->files())
                <div class="mb-3 d-flex flex-wrap gap-2">
                    @foreach($files as $a)
                        <a href="{{ route('admin.mail.attachment', $staffQ + ['uid' => $uid, 'part' => $a['part'], 'folder' => $folder]) }}" target="_blank" rel="noopener" class="btn btn-light btn-sm border">
                            <i class="fas fa-paperclip me-1"></i>{{ $a['name'] }} <span class="text-muted">({{ $a['size'] >= 1048576 ? number_format($a['size'] / 1048576, 1) . ' MB' : max(1, round($a['size'] / 1024)) . ' KB' }})</span></a>
                    @endforeach
                </div>
            @endif
            <iframe sandbox="allow-popups allow-popups-to-escape-sandbox" srcdoc="{{ $doc }}" style="width:100%;min-height:520px;border:1px solid #eef0f3;border-radius:10px;background:#fff" title="Email" onload="try{this.style.height=Math.max(520,this.contentWindow.document.body.scrollHeight+40)+'px'}catch(e){}"></iframe>
        </div>
    </div>
</div>
@endsection
