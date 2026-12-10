{{-- 6 Dec 2026: shared look of the Company Documents pages --}}
@push('css')
<style>
    .cd-official { background: #1f2a44; color: #fff; font-size: .7rem; letter-spacing: .04em; padding: 3px 8px; border-radius: 6px; text-transform: uppercase; }
    .cd-wrap { display: grid; grid-template-columns: 260px minmax(0, 1fr); gap: 16px; }
    @media (max-width: 992px) { .cd-wrap { grid-template-columns: 1fr; } }
    .cd-folders a { display: flex; align-items: center; gap: 9px; padding: 7px 10px; border-radius: 10px; color: #344054; text-decoration: none; font-size: .88rem; }
    .cd-folders a:hover { background: #f2f4f7; } .cd-folders a.on { background: #e8f0fe; color: #1d4ed8; font-weight: 600; }
    .cd-folders a .n { margin-left: auto; font-size: .75rem; color: #667085; background: #f2f4f7; border-radius: 20px; padding: 1px 8px; }
    .cd-folders a.on .n { background: #fff; }
    .cd-cards { display: grid; grid-template-columns: repeat(4, minmax(0, 1fr)); gap: 12px; }
    @media (max-width: 768px) { .cd-cards { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
    .cd-card { display: block; background: #fff; border: 1px solid #e9ecef; border-radius: 14px; padding: 12px 14px; text-decoration: none; color: inherit; }
    .cd-card:hover, .cd-card.on { border-color: #0d6efd; box-shadow: 0 2px 10px rgba(13,110,253,.12); }
    .cd-card .n { font-size: 1.45rem; font-weight: 700; line-height: 1.1; } .cd-card .t { font-size: .74rem; color: #6c757d; text-transform: uppercase; font-weight: 600; }
    .cd-badge { font-size: .72rem; font-weight: 600; padding: 3px 9px; border-radius: 20px; white-space: nowrap; display: inline-block; }
    .cd-meeting { background: #eef2ff; color: #3730a3; } .cd-due { background: #fff4e5; color: #9a5b00; } .cd-expired { background: #fde8e8; color: #b42318; } .cd-ok { background: #e6f6ec; color: #18794e; }
    .cd-table td { vertical-align: top; font-size: .88rem; }
    .cd-pre { white-space: pre-wrap; font-size: .9rem; margin: 0; }
    @media (max-width: 576px) { .cd-head { text-align: center; justify-content: center !important; } }
</style>
@endpush
