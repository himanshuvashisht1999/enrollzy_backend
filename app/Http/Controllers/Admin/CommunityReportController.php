<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CommunityQuestion;
use App\Models\CommunityReply;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Community > Reports: posts that website visitors reported (Ask Enrollzy "Report"). One row per reported post with
 * its reasons. Three reports from different accounts hide the post (back to Pending) until the team decides:
 *  - Keep: the reports are closed and the post is shown again;
 *  - Remove: the post is rejected (hidden) and the reports are closed.
 */
class CommunityReportController extends Controller
{
    public const REASONS = [
        'spam' => 'Spam or advertising', 'rude' => 'Rude, abusive or hateful', 'wrong' => 'Wrong or misleading information',
        'personal' => 'Shares personal details', 'off_topic' => 'Not about education or careers', 'other' => 'Something else',
    ];

    public function index(Request $request)
    {
        $status = in_array($request->input('status'), ['open', 'dismissed', 'removed'], true) ? $request->input('status') : 'open';
        $groups = DB::table('community_reports')->where('status', $status)
            ->selectRaw('reportable_type, reportable_id, COUNT(*) n, MAX(created_at) last_at')
            ->groupBy('reportable_type', 'reportable_id')->orderByDesc('n')->orderByDesc('last_at')
            ->paginate(20)->withQueryString();

        $rows = collect($groups->items());
        $questions = CommunityQuestion::with('user')->whereIn('id', $rows->where('reportable_type', 'question')->pluck('reportable_id'))->get()->keyBy('id');
        $replies = CommunityReply::with(['user', 'question'])->whereIn('id', $rows->where('reportable_type', 'reply')->pluck('reportable_id'))->get()->keyBy('id');
        $details = DB::table('community_reports')->where('status', $status)
            ->where(fn ($w) => $rows->each(fn ($r) => $w->orWhere(fn ($x) => $x->where('reportable_type', $r->reportable_type)->where('reportable_id', $r->reportable_id))))
            ->orderBy('created_at')->get()->groupBy(fn ($r) => $r->reportable_type . ':' . $r->reportable_id);
        $counts = DB::table('community_reports')->selectRaw('status, COUNT(DISTINCT reportable_type, reportable_id) n')->groupBy('status')->pluck('n', 'status');
        $reasons = self::REASONS;

        return view('admin.community.reports.index', compact('groups', 'questions', 'replies', 'details', 'counts', 'status', 'reasons'));
    }

    /** Keep (dismiss the reports) or remove the post. */
    public function decide(Request $request)
    {
        $data = $request->validate([
            'type' => 'required|in:question,reply',
            'id' => 'required|integer',
            'decision' => 'required|in:keep,remove',
        ]);
        $post = $data['type'] === 'question' ? CommunityQuestion::find($data['id']) : CommunityReply::find($data['id']);
        if ($post) {
            if ($data['decision'] === 'remove') {
                $post->update(['status' => 'rejected']);
            } elseif ($post->status === 'pending') {
                // only reported while it was public: show it again
                $post->update(['status' => 'approved']);
            }
        }
        DB::table('community_reports')->where(['reportable_type' => $data['type'], 'reportable_id' => $data['id'], 'status' => 'open'])
            ->update(['status' => $data['decision'] === 'remove' ? 'removed' : 'dismissed', 'handled_by' => Auth::guard('admin')->id(), 'handled_at' => now(), 'updated_at' => now()]);

        return back()->with('success', $data['decision'] === 'remove' ? 'Post removed from Ask Enrollzy.' : 'Reports closed; the post stays on Ask Enrollzy.');
    }
}
