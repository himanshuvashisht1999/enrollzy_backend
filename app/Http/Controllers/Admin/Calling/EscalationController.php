<?php

namespace App\Http\Controllers\Admin\Calling;

use App\Http\Controllers\Controller;
use App\Support\Calling\Escalations;
use Illuminate\Http\Request;

/**
 * 2 Dec 2026 (owner): CRM > Escalations. Open: the escalations I raised or that came to me (managers: their team's,
 * admins: all) as live threads. History: every one I may see, by name / CRM id / words and a date range (quick
 * picks: 3 months, this month, this week, today). One escalation: the thread, a comment box, "Update status"
 * (optional, opens the student's status form) and "Close" (by hand; it then leaves Open for both and stays in History).
 * The Calling App has the same pages (MobileController::escalations) and posts to the same comment / close routes.
 */
class EscalationController extends Controller
{
    public function __construct(private Escalations $esc)
    {
    }

    public function index(Request $request)
    {
        abort_unless(Escalations::ready(), 404);
        $me = $request->user();
        $tab = $request->input('tab') === 'history' ? 'history' : 'open';
        [$from, $to] = self::range($request);
        $open = $this->esc->open($me);
        $history = $tab === 'history'
            ? $this->esc->history($me, (string) $request->input('q', ''), $from, $to, (string) $request->input('state', 'all'))->paginate(30)->withQueryString()
            : null;
        return view('admin.calling.escalations', [
            'tab' => $tab, 'open' => $open, 'unread' => $this->esc->unreadFor($me, $open), 'history' => $history,
            'q' => (string) $request->input('q', ''), 'from' => $from, 'to' => $to, 'state' => (string) $request->input('state', 'all'), 'me' => $me,
        ]);
    }

    public function show(Request $request, int $escalation)
    {
        abort_unless(Escalations::ready(), 404);
        $e = $this->esc->find($escalation);
        abort_unless($e && $this->esc->canSee($request->user(), $e), 404);
        $this->esc->markRead($escalation, $request->user());
        return view('admin.calling.escalation', ['e' => $e, 'thread' => $this->esc->thread($e), 'me' => $request->user(),
            'forwardTo' => $e->status === 'open' ? $this->esc->forwardOptions($e, $request->user()) : collect()]);
    }

    public function comment(Request $request, int $escalation)
    {
        // 3 Dec 2026: one image or document may go with the comment (private storage, see Escalations::reply)
        if ($request->hasFile('file')) {
            $v = \Illuminate\Support\Facades\Validator::make($request->all(), ['file' => 'file|max:' . Escalations::FILE_MAX_KB . '|mimes:' . implode(',', Escalations::FILE_TYPES)],
                ['file.max' => 'The file is larger than 10 MB.', 'file.mimes' => 'Attach an image (JPG, PNG, WEBP, GIF), a PDF, a Word or Excel file, CSV or text.']);
            if ($v->fails()) return $this->back($request, $v->errors()->first(), '');
        }
        $err = $this->esc->reply($escalation, $request->user(), (string) $request->input('body', ''), 'comment', $request->file('file'));
        return $this->back($request, $err, 'Comment added.');
    }

    /** 3 Dec 2026 (owner): escalate further to another staff member */
    public function forward(Request $request, int $escalation)
    {
        $err = $this->esc->forward($escalation, $request->user(), (int) $request->input('to_id'), (string) $request->input('reason', ''));
        return $this->back($request, $err, 'Escalated further. They have been notified.');
    }

    public function close(Request $request, int $escalation)
    {
        $err = $this->esc->close($escalation, $request->user(), $request->input('note'));
        return $this->back($request, $err, 'Escalation closed. It stays in History.');
    }

    private function back(Request $request, ?string $err, string $ok)
    {
        if ($request->expectsJson()) return response()->json(['ok' => !$err, 'message' => $err ?: $ok], $err ? 422 : 200);
        return back()->with($err ? 'error' : 'success', $err ?: $ok);
    }

    /** an attachment, only for staff who may see this escalation; images and PDFs open in the browser, other files download */
    public function file(Request $request, int $escalation, int $message)
    {
        $m = $this->esc->file($escalation, $message, $request->user());
        abort_unless($m, 404);
        $inline = preg_match('#^(image/(jpeg|png|webp|gif)|application/pdf)$#', (string) $m->file_mime);
        $headers = ['X-Content-Type-Options' => 'nosniff', 'Cache-Control' => 'private, max-age=0, no-store', 'Content-Security-Policy' => "default-src 'none'; img-src 'self'; style-src 'unsafe-inline'"];
        return $inline
            ? \Illuminate\Support\Facades\Storage::disk('local')->response($m->file_path, $m->file_name, $headers + ['Content-Type' => $m->file_mime])
            : \Illuminate\Support\Facades\Storage::disk('local')->download($m->file_path, $m->file_name, $headers);
    }

    /** the notification bell: escalations with something new for me */
    public function pulse(Request $request)
    {
        return response()->json($this->esc->pulse($request->user()))->header('Cache-Control', 'no-store, private');
    }

    /** the date range of History: given dates, else the last 3 months */
    public static function range(Request $request): array
    {
        $ok = fn ($d) => is_string($d) && preg_match('/^\d{4}-\d{2}-\d{2}$/', $d) ? $d : null;
        $from = $ok($request->input('from')) ?: now()->subMonthsNoOverflow(3)->addDay()->toDateString();
        $to = $ok($request->input('to')) ?: now()->toDateString();
        if ($to < $from) [$from, $to] = [$to, $from];
        return [$from, $to];
    }
}
