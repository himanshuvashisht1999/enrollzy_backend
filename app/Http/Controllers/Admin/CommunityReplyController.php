<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CommunityReply;
use App\Support\Community\CommunityNotify;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * Community > Answers (Ask Enrollzy). Answers from the website arrive as Pending; approving one shows it on the
 * website and emails the asker and the person who answered (when they have an email address).
 */
class CommunityReplyController extends Controller
{
    public function index(Request $request)
    {
        $query = CommunityReply::with(['user', 'question'])->latest();

        if ($request->filled('search')) {
            $query->where('content', 'like', '%' . $request->search . '%');
        }
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $replies = $query->paginate(15)->withQueryString();
        $reports = DB::table('community_reports')->where('reportable_type', 'reply')->where('status', 'open')
            ->whereIn('reportable_id', $replies->getCollection()->pluck('id'))
            ->selectRaw('reportable_id, COUNT(*) n')->groupBy('reportable_id')->pluck('n', 'reportable_id');
        $counts = CommunityReply::selectRaw('status, COUNT(*) n')->groupBy('status')->pluck('n', 'status');

        return view('admin.community.replies.index', compact('replies', 'reports', 'counts'));
    }

    public function edit(CommunityReply $community_reply)
    {
        return view('admin.community.replies.edit', [
            'reply' => $community_reply
        ]);
    }

    public function update(Request $request, CommunityReply $community_reply)
    {
        $data = $request->validate([
            'content' => 'required|string',
            'status' => 'required|in:pending,approved,rejected',
            'is_active' => 'required|boolean',
        ]);
        $wasApproved = $community_reply->status === 'approved';
        $community_reply->update($data);
        if (!$wasApproved && $community_reply->status === 'approved') CommunityNotify::answerApproved($community_reply);

        return redirect()->route('admin.community-replies.index')->with('success', 'Reply updated successfully.');
    }

    /** Approve or reject straight from the list. */
    public function moderate(Request $request, CommunityReply $reply)
    {
        $request->validate(['status' => 'required|in:approved,rejected']);
        $wasApproved = $reply->status === 'approved';
        $reply->update(['status' => $request->status]);
        if (!$wasApproved && $reply->status === 'approved') CommunityNotify::answerApproved($reply);
        return back()->with('success', $reply->status === 'approved' ? 'Answer approved: it is now on Ask Enrollzy.' : 'Answer rejected.');
    }

    public function toggleActive(CommunityReply $reply)
    {
        $reply->is_active = !$reply->is_active;
        $reply->save();

        $status = $reply->is_active ? 'enabled' : 'disabled';
        return back()->with('success', "Reply {$status}.");
    }

    public function destroy(CommunityReply $community_reply)
    {
        $community_reply->delete();
        return redirect()->route('admin.community-replies.index')->with('success', 'Reply deleted successfully.');
    }
}
