<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CommunityCategory;
use App\Models\CommunityQuestion;
use App\Models\CommunityReply;
use App\Support\Community\CommunityNotify;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;

/**
 * Community > Questions (Ask Enrollzy). Questions from the website arrive as Pending and show there once approved.
 * The team can also post a question or an official answer as "Enrollzy Counsellor", mark a question
 * "Checked by Enrollzy" (Verify), and switch a question off without deleting it (Enable / Disable).
 */
class CommunityQuestionController extends Controller
{
    public function index(Request $request)
    {
        $query = CommunityQuestion::with(['user', 'category'])
            ->withCount([
                'replies as answers_count' => fn ($q) => $q->where('status', 'approved')->where('is_active', 1),
                'replies as pending_answers_count' => fn ($q) => $q->where('status', 'pending')->where('is_active', 1),
            ])
            ->latest();

        if ($request->filled('search')) {
            $query->where('question_text', 'like', '%' . $request->search . '%');
        }
        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }
        if ($request->filled('status')) {
            $query->where('status', $request->status);
        }

        $questions = $query->paginate(15)->withQueryString();
        $reports = DB::table('community_reports')->where('reportable_type', 'question')->where('status', 'open')
            ->whereIn('reportable_id', $questions->getCollection()->pluck('id'))
            ->selectRaw('reportable_id, COUNT(*) n')->groupBy('reportable_id')->pluck('n', 'reportable_id');
        $counts = CommunityQuestion::selectRaw('status, COUNT(*) n')->groupBy('status')->pluck('n', 'status');
        $categories = CommunityCategory::with('children')->whereNull('parent_id')->get();

        return view('admin.community.questions.index', compact('questions', 'categories', 'reports', 'counts'));
    }

    /** A question posted by the team (shown as "Enrollzy Counsellor"). */
    public function create()
    {
        $categories = CommunityCategory::with('children')->whereNull('parent_id')->get();
        return view('admin.community.questions.create', compact('categories'));
    }

    public function store(Request $request)
    {
        $data = $request->validate([
            'question_text' => 'required|string|min:15|max:1000',
            'category_id' => 'required|exists:community_categories,id',
        ]);
        $q = CommunityQuestion::create($data + [
            'user_id' => null,
            'admin_id' => Auth::guard('admin')->id(),
            'status' => 'approved',
            'is_active' => 1,
            'is_verified' => 1,
            'views' => 0,
        ]);
        return redirect()->route('admin.community-questions.edit', $q->id)->with('success', 'Question posted on Ask Enrollzy.');
    }

    public function edit(CommunityQuestion $community_question)
    {
        $categories = CommunityCategory::with('children')->whereNull('parent_id')->get();
        $answers = $community_question->replies()->with('user')->withCount('likes')->oldest()->get();
        $reports = DB::table('community_reports')->where('reportable_type', 'question')->where('reportable_id', $community_question->id)
            ->latest()->get();
        return view('admin.community.questions.edit', [
            'question' => $community_question,
            'categories' => $categories,
            'answers' => $answers,
            'reports' => $reports,
            'websiteUrl' => CommunityNotify::url($community_question),
        ]);
    }

    public function update(Request $request, CommunityQuestion $community_question)
    {
        $data = $request->validate([
            'question_text' => 'required|string',
            'category_id' => 'required|exists:community_categories,id',
            'status' => 'required|in:pending,approved,rejected',
            'is_active' => 'required|boolean',
            'is_verified' => 'nullable|boolean',
        ]);
        $data['is_verified'] = $request->boolean('is_verified');
        $wasApproved = $community_question->status === 'approved';
        $community_question->update($data);
        if (!$wasApproved && $community_question->status === 'approved') {
            CommunityNotify::questionApproved($community_question);
        }

        return redirect()->route('admin.community-questions.index', array_filter(['status' => $request->input('back_status')]))->with('success', 'Question updated successfully.');
    }

    /** Approve or reject straight from the list. */
    public function moderate(Request $request, CommunityQuestion $question)
    {
        $request->validate(['status' => 'required|in:approved,rejected']);
        $wasApproved = $question->status === 'approved';
        $question->update(['status' => $request->status]);
        if (!$wasApproved && $question->status === 'approved') CommunityNotify::questionApproved($question);
        return back()->with('success', $question->status === 'approved' ? 'Question approved: it is now on Ask Enrollzy.' : 'Question rejected.');
    }

    /** "Checked by Enrollzy" mark on the website. */
    public function toggleVerify(CommunityQuestion $question)
    {
        $question->update(['is_verified' => !$question->is_verified]);
        return back()->with('success', $question->is_verified ? 'Question marked "Checked by Enrollzy".' : 'Verified mark removed.');
    }

    /** Switch a question off (hidden on the website) or on again, without deleting it. */
    public function toggleActive(CommunityQuestion $question)
    {
        $question->update(['is_active' => !$question->is_active]);
        return back()->with('success', 'Question ' . ($question->is_active ? 'enabled' : 'disabled') . '.');
    }

    /** An official answer from the team, shown at once as "Enrollzy Counsellor". */
    public function answer(Request $request, CommunityQuestion $question)
    {
        $request->validate(['content' => 'required|string|min:10|max:5000']);
        $reply = CommunityReply::create([
            'user_id' => null,
            'admin_id' => Auth::guard('admin')->id(),
            'question_id' => $question->id,
            'content' => trim($request->content),
            'status' => 'approved',
            'is_active' => 1,
        ]);
        CommunityNotify::answerApproved($reply);
        return redirect()->route('admin.community-questions.edit', $question->id)->with('success', 'Your answer is now on Ask Enrollzy.');
    }

    public function destroy(CommunityQuestion $community_question)
    {
        $community_question->delete();
        return redirect()->route('admin.community-questions.index')->with('success', 'Question deleted successfully.');
    }
}
