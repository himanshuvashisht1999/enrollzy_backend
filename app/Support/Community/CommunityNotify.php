<?php

namespace App\Support\Community;

use App\Models\CommunityQuestion;
use App\Models\CommunityReply;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;

/**
 * Ask Enrollzy emails sent from the CRM when the team approves something (best effort, after the page is sent):
 *  - the asker: "your question is now live", "your question has a new answer";
 *  - the person who answered: "your answer is now live".
 * Only to accounts that have an email address (many sign in with mobile only; they see the news on the website).
 * Also the counts the CRM menu shows next to Questions / Answers / Reports.
 */
class CommunityNotify
{
    /** The website address of a question: /ask-enrollzy/question/{id}/{words} (same as the website's AskData::url). */
    public static function url(CommunityQuestion $q): string
    {
        $slug = Str::slug(Str::limit(strip_tags((string) $q->question_text), 80, '')) ?: 'question';
        return rtrim((string) config('cns.frontend_url', 'https://enrollzy.com'), '/') . '/ask-enrollzy/question/' . $q->id . '/' . $slug;
    }

    public static function questionApproved(CommunityQuestion $q): void
    {
        self::send(optional($q->user)->email, 'Your question is live on Ask Enrollzy',
            "Good news: your question is now live on Ask Enrollzy.\n\n\"" . Str::limit($q->question_text, 300) . "\"\n\nSee it and its answers here:\n" . self::url($q));
    }

    public static function answerApproved(CommunityReply $r): void
    {
        $q = $r->question;
        if (!$q) return;
        // the person who answered
        if ($r->user_id) {
            self::send(optional($r->user)->email, 'Your answer is live on Ask Enrollzy',
                "Thank you for helping. Your answer to \"" . Str::limit($q->question_text, 150) . "\" is now live:\n" . self::url($q) . '#answer-' . $r->id);
        }
        // the person who asked (not when they answered themselves)
        if ($q->user_id && (int) $q->user_id !== (int) $r->user_id) {
            self::send(optional($q->user)->email, 'New answer to your question on Ask Enrollzy',
                "Your question \"" . Str::limit($q->question_text, 150) . "\" has a new answer:\n\n" . Str::limit($r->content, 400) . "\n\nRead it here:\n" . self::url($q) . '#answer-' . $r->id);
        }
    }

    private static function send(?string $to, string $subject, string $body): void
    {
        if (!$to || !filter_var($to, FILTER_VALIDATE_EMAIL) || app()->runningUnitTests()) return;
        app()->terminating(fn () => rescue(fn () => Mail::raw($body . "\n\n- Team Enrollzy", fn ($m) => $m->to($to)->subject($subject)), null, false));
    }

    /** What waits for the team: ['questions' => n, 'replies' => n, 'reports' => n] (for the menu badges). */
    public static function waiting(): array
    {
        static $n = null;
        return $n ??= rescue(fn () => [
            'questions' => CommunityQuestion::where('status', 'pending')->where('is_active', 1)->count(),
            'replies' => CommunityReply::where('status', 'pending')->where('is_active', 1)->count(),
            'reports' => DB::table('community_reports')->where('status', 'open')->distinct()->count(DB::raw("CONCAT(reportable_type, ':', reportable_id)")),
        ], ['questions' => 0, 'replies' => 0, 'reports' => 0], false);
    }
}
