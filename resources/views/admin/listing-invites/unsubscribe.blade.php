<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1"><meta name="robots" content="noindex, nofollow">
    <title>Email preferences · Enrollzy</title>
    <style>
        body{margin:0;font-family:Arial,sans-serif;background:#f4f6fb;color:#1f2937;display:flex;min-height:100vh;align-items:center;justify-content:center;padding:16px}
        .box{background:#fff;border-radius:16px;box-shadow:0 4px 24px rgba(15,23,42,.08);max-width:440px;width:100%;padding:28px;text-align:center}
        h1{font-size:20px;margin:0 0 10px} p{color:#4b5563;line-height:1.5;margin:0 0 18px}
        button{background:#1d4ed8;color:#fff;border:0;border-radius:10px;padding:12px 20px;font-size:15px;cursor:pointer}
        a{color:#1d4ed8}
    </style>
</head>
<body>
<div class="box">
    @if($done || $already)
        <h1>You will not get these emails again</h1>
        <p><b>{{ $email }}</b> will get no more listing emails from Enrollzy. If this was a mistake, write to <a href="mailto:info@enrollzy.com">info@enrollzy.com</a>.</p>
    @else
        <h1>Stop listing emails?</h1>
        <p>Enrollzy will stop sending emails about your listing to <b>{{ $email }}</b>.</p>
        <form method="POST" action="{{ request()->fullUrl() }}">@csrf<button type="submit">Yes, stop these emails</button></form>
    @endif
    <p style="margin:18px 0 0;font-size:13px"><a href="https://enrollzy.com">enrollzy.com</a></p>
</div>
</body>
</html>
