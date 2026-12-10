<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\ListingChangeRequest;
use App\Models\ListingClaim;
use App\Models\ListingReviewReply;
use App\Support\Experts\Docs;
use App\Support\Listings\Approvals;
use App\Support\Listings\OwnerFields;
use Illuminate\Http\Request;

/**
 * Organisations > Listing claims and Owner change requests (Claim your institution, App\Support\Listings\Approvals).
 * Claims come from enrollzy.com/claim-your-institution; owners send change requests from My account > My institutions.
 */
class ListingClaimController extends Controller
{
    // ------------------------------------------------------------------ claims

    public function index(Request $request)
    {
        $status = array_key_exists((string) $request->status, ListingClaim::STATUSES) ? $request->status : 'pending';
        $q = trim((string) $request->q);
        $claims = ListingClaim::with(['organisation:id,name,slug,organisation_type_id', 'campus:id,campus_name,city', 'user:id,name,email,mobile', 'reviewer:id,name'])
            ->where('status', $status)
            ->when($q !== '', fn ($w) => $w->where(fn ($x) => $x->where('official_email', 'like', "%$q%")->orWhere('claimant_name', 'like', "%$q%")
                ->orWhereHas('organisation', fn ($o) => $o->where('name', 'like', "%$q%"))))
            ->orderBy($status === 'pending' ? 'created_at' : 'reviewed_at', $status === 'pending' ? 'asc' : 'desc')->paginate(25)->withQueryString();
        $counts = ListingClaim::selectRaw('status, count(*) n')->groupBy('status')->pluck('n', 'status');
        $openChanges = ListingChangeRequest::where('status', 'pending')->count();
        return view('admin.listing-claims.index', compact('claims', 'counts', 'status', 'q', 'openChanges'));
    }

    public function show(ListingClaim $claim)
    {
        $claim->load(['organisation', 'campus', 'user', 'reviewer']);
        abort_unless($claim->organisation, 404);
        // other claims of the same listing (an existing owner, competing claims) and the account's other claims
        $same = ListingClaim::with('user:id,name,email')->where('organisation_id', $claim->organisation_id)->where('id', '!=', $claim->id)
            ->where(fn ($q) => $claim->campus_id ? $q->where('campus_id', $claim->campus_id)->orWhereNull('campus_id') : $q->whereNull('campus_id'))
            ->orderByDesc('id')->get();
        $theirs = ListingClaim::with(['organisation:id,name', 'campus:id,campus_name,city'])->where('user_id', $claim->user_id)->where('id', '!=', $claim->id)->orderByDesc('id')->limit(10)->get();
        $requests = $claim->changeRequests()->orderByDesc('id')->limit(20)->get();
        return view('admin.listing-claims.show', compact('claim', 'same', 'theirs', 'requests') + ['type' => OwnerFields::TYPES[$claim->organisation->organisation_type_id] ?? '']);
    }

    public function approve(Request $request, ListingClaim $claim)
    {
        abort_unless($claim->status === 'pending', 422, 'This claim is no longer waiting.');
        $data = $request->validate(['note' => 'nullable|string|max:1000']);
        Approvals::approveClaim($claim, $data['note'] ?? null, (int) auth('admin')->id());
        return redirect()->route('listing-claims.index')->with('success', 'Approved: ' . $claim->claimant_name . ' now manages ' . $claim->label() . '. They have been emailed.');
    }

    public function reject(Request $request, ListingClaim $claim)
    {
        abort_unless($claim->status === 'pending', 422, 'This claim is no longer waiting.');
        $data = $request->validate(['note' => 'required|string|max:1000'], ['note.required' => 'Tell the claimant why, so they can send it again correctly.']);
        Approvals::rejectClaim($claim, $data['note'], (int) auth('admin')->id());
        return redirect()->route('listing-claims.index')->with('success', 'Rejected. The claimant has been emailed your reason.');
    }

    public function revoke(Request $request, ListingClaim $claim)
    {
        abort_unless($claim->status === 'approved', 422, 'Only an approved owner can lose access.');
        $data = $request->validate(['note' => 'required|string|max:1000'], ['note.required' => 'Say why the access is removed.']);
        Approvals::revokeClaim($claim, $data['note'], (int) auth('admin')->id());
        return redirect()->route('listing-claims.show', $claim)->with('success', 'Access removed. The owner has been emailed.');
    }

    public function document(ListingClaim $claim)
    {
        return Docs::response($claim->document, 'claim-' . $claim->id . '-proof');
    }

    // ------------------------------------------------------------------ change requests

    public function changes(Request $request)
    {
        $status = array_key_exists((string) $request->status, ListingChangeRequest::STATUSES) ? $request->status : 'pending';
        $changes = ListingChangeRequest::with(['organisation:id,name,organisation_type_id', 'campus:id,campus_name,city', 'claim:id,claimant_name,official_email', 'reviewer:id,name'])
            ->where('status', $status)->orderBy($status === 'pending' ? 'updated_at' : 'reviewed_at', $status === 'pending' ? 'asc' : 'desc')->paginate(25)->withQueryString();
        $counts = ListingChangeRequest::selectRaw('status, count(*) n')->groupBy('status')->pluck('n', 'status');
        return view('admin.listing-claims.changes', compact('changes', 'counts', 'status'));
    }

    public function change(ListingChangeRequest $change)
    {
        $change->load(['organisation', 'campus', 'claim', 'reviewer']);
        abort_unless($change->organisation, 404);
        $programmes = collect();
        if ($ids = array_keys((array) ($change->changes['programmes'] ?? []))) {
            $programmes = \Illuminate\Support\Facades\DB::table('organisation_courses as oc')->join('courses as c', 'c.id', '=', 'oc.course_id')
                ->whereIn('oc.id', $ids)->get(['oc.*', 'c.name as course'])->keyBy('id');
        }
        return view('admin.listing-claims.change', ['r' => $change, 'fields' => Approvals::fields($change), 'programmes' => $programmes]);
    }

    public function applyChange(Request $request, ListingChangeRequest $change)
    {
        abort_unless($change->status === 'pending', 422, 'This request is no longer waiting.');
        $data = $request->validate(['note' => 'nullable|string|max:1000', 'pick' => 'nullable|array', 'val' => 'nullable|array']);
        if (empty($data['pick'])) return back()->with('error', 'Tick at least one change to apply, or reject the request with a note.');
        $res = Approvals::apply($change, (array) $data['pick'], (array) ($data['val'] ?? []), $data['note'] ?? null, (int) auth('admin')->id());
        return redirect()->route('listing-changes.index')->with('success', "Applied {$res['applied']} change(s)" . ($res['skipped'] ? ", left out {$res['skipped']}" : '') . ' to ' . Approvals::target($change) . '. The owner has been emailed.');
    }

    public function rejectChange(Request $request, ListingChangeRequest $change)
    {
        abort_unless($change->status === 'pending', 422, 'This request is no longer waiting.');
        $data = $request->validate(['note' => 'required|string|max:1000'], ['note.required' => 'Tell the owner why, so they can correct it.']);
        Approvals::rejectChange($change, $data['note'], (int) auth('admin')->id());
        return redirect()->route('listing-changes.index')->with('success', 'Rejected. The owner has been emailed your reason.');
    }

    public function changeFile(ListingChangeRequest $change, int $n)
    {
        $f = ((array) $change->attachments)[$n] ?? abort(404);
        return Docs::response($f['path'] ?? null, $f['name'] ?? null);
    }

    /** an image the owner uploaded with the request: logo, cover or photo {n} (private until applied) */
    public function changeImage(ListingChangeRequest $change, string $key)
    {
        $m = (array) ($change->changes['media'] ?? []);
        $path = match (true) {
            $key === 'logo', $key === 'cover' => $m[$key] ?? null,
            (bool) preg_match('/^p(\d+)$/', $key, $x) => $m['photos'][(int) $x[1]]['path'] ?? null,
            default => null,
        };
        abort_unless($path, 404);
        return Docs::response($path, $key);
    }

    // ------------------------------------------------------------------ enquiry access

    /** let an owner see the enquiries sent from their listing's pages (partner plan), or stop it */
    public function leadsAccess(Request $request, ListingClaim $claim)
    {
        abort_unless($claim->status === 'approved', 422, 'Only an approved owner can see enquiries.');
        $on = $request->boolean('on');
        $claim->update(['leads_access' => $on]);
        return back()->with('success', $on ? 'Enquiry access is on: ' . $claim->claimant_name . ' now sees the enquiries from ' . $claim->label() . ' pages.' : 'Enquiry access is off.');
    }

    // ------------------------------------------------------------------ owners' replies to reviews

    public function replies(Request $request)
    {
        $status = array_key_exists((string) $request->status, ListingReviewReply::STATUSES) ? $request->status : 'pending';
        $replies = ListingReviewReply::with(['organisation:id,name', 'campus:id,campus_name,city', 'claim:id,claimant_name,designation,official_email', 'reviewer:id,name'])
            ->where('status', $status)->orderBy($status === 'pending' ? 'updated_at' : 'reviewed_at', $status === 'pending' ? 'asc' : 'desc')->paginate(25)->withQueryString();
        $counts = ListingReviewReply::selectRaw('status, count(*) n')->groupBy('status')->pluck('n', 'status');
        return view('admin.listing-claims.replies', compact('replies', 'counts', 'status'));
    }

    public function approveReply(Request $request, ListingReviewReply $reply)
    {
        abort_unless($reply->status === 'pending', 422, 'This reply is no longer waiting.');
        $data = $request->validate(['reply' => 'required|string|max:2000']);
        \Illuminate\Support\Facades\DB::transaction(function () use ($reply, $data) {
            // one live reply per review: an earlier approved reply of this owner is replaced
            ListingReviewReply::where('review_key', $reply->review_key)->where('claim_id', $reply->claim_id)->where('status', 'approved')->where('id', '!=', $reply->id)
                ->update(['status' => 'withdrawn']);
            $reply->update(['reply' => trim($data['reply']), 'status' => 'approved', 'reviewed_by' => (int) auth('admin')->id(), 'reviewed_at' => now()]);
        });
        Approvals::replyDecided($reply->fresh(), true);
        return back()->with('success', 'The reply is live under the review.');
    }

    public function rejectReply(Request $request, ListingReviewReply $reply)
    {
        abort_unless($reply->status === 'pending', 422, 'This reply is no longer waiting.');
        $data = $request->validate(['note' => 'required|string|max:1000'], ['note.required' => 'Tell the owner why, so they can change it.']);
        $reply->update(['status' => 'rejected', 'note' => $data['note'], 'reviewed_by' => (int) auth('admin')->id(), 'reviewed_at' => now()]);
        Approvals::replyDecided($reply->fresh(), false);
        return back()->with('success', 'Rejected. The owner has been emailed your reason.');
    }
}
