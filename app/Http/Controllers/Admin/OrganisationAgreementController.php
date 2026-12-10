<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\Organisation;
use App\Models\OrganisationAgreement;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * CRM > Agreements & MOUs (4 Dec 2026, owner): official use only.
 *  - all():           every agreement, with the ones ending soon / ended on top of the counts.
 *  - organisation():  one university's / institution's agreements + the form to add one.
 *  - file():          opens the signed file from the private disk (never by a web address); every open is logged.
 * Permissions (module "Agreements & MOUs"): organisation-agreements-browse / -add / -edit / -delete. Admin and super admin have
 * them all (Gate::before in AppServiceProvider); other staff only when a role is given them in CRM > Roles.
 */
class OrganisationAgreementController extends Controller
{
    private const DISK = 'local';   // storage/app/.private (the web server refuses dot folders)
    private const MAX_KB = 20480;   // 20 MB
    private const MIMES = 'pdf,doc,docx,jpg,jpeg,png';

    private function ready(): void
    {
        abort_unless(Schema::hasTable('organisation_agreements'), 404, 'Import database/db_changes_2026_12_04_organisation_agreements.sql first.');
    }

    public function all(Request $request)
    {
        $this->ready();
        $q = OrganisationAgreement::with('organisation:id,name,slug')->orderByRaw('valid_until IS NULL')->orderBy('valid_until')->orderByDesc('id');
        if ($term = trim((string) $request->query('q'))) {
            $q->where(fn ($w) => $w->where('title', 'like', "%$term%")->orWhere('reference_no', 'like', "%$term%")
                ->orWhereHas('organisation', fn ($o) => $o->where('name', 'like', "%$term%")));
        }
        if ($type = $request->query('type')) $q->where('agreement_type', $type);
        $view = $request->query('view');
        $today = now()->toDateString();
        $soon = now()->addDays(60)->toDateString();
        if ($view === 'ending') $q->where('status', 'active')->whereBetween('valid_until', [$today, $soon]);
        if ($view === 'ended') $q->where(fn ($w) => $w->where('status', 'expired')->orWhere(fn ($e) => $e->where('status', 'active')->where('auto_renew', 0)->where('valid_until', '<', $today)));
        if ($view === 'active') $q->where('status', 'active')->where(fn ($w) => $w->whereNull('valid_until')->orWhere('valid_until', '>=', $today)->orWhere('auto_renew', 1));
        if ($status = $request->query('status')) $q->where('status', $status);

        $counts = [
            'all' => OrganisationAgreement::count(),
            'active' => OrganisationAgreement::where('status', 'active')->where(fn ($w) => $w->whereNull('valid_until')->orWhere('valid_until', '>=', $today)->orWhere('auto_renew', 1))->count(),
            'ending' => OrganisationAgreement::where('status', 'active')->whereBetween('valid_until', [$today, $soon])->count(),
            'ended' => OrganisationAgreement::where(fn ($w) => $w->where('status', 'expired')->orWhere(fn ($e) => $e->where('status', 'active')->where('auto_renew', 0)->where('valid_until', '<', $today)))->count(),
            'organisations' => OrganisationAgreement::distinct('organisation_id')->count('organisation_id'),
        ];

        return view('admin.organisation_agreements.all', [
            'agreements' => $q->paginate(30)->withQueryString(), 'counts' => $counts, 'filters' => $request->only(['q', 'type', 'view', 'status']),
        ]);
    }

    public function organisation(Organisation $organisation)
    {
        $this->ready();
        $agreements = OrganisationAgreement::with('creator:id,name')->where('organisation_id', $organisation->id)
            ->orderByDesc('signed_on')->orderByDesc('id')->get();
        $logs = DB::table('organisation_agreement_logs as l')->join('organisation_agreements as a', 'a.id', '=', 'l.agreement_id')
            ->leftJoin('admin as s', 's.id', '=', 'l.admin_id')->where('a.organisation_id', $organisation->id)
            ->orderByDesc('l.id')->limit(30)->get(['l.*', 'a.title', 's.name as staff_name']);

        return view('admin.organisation_agreements.organisation', compact('organisation', 'agreements', 'logs'));
    }

    public function store(Request $request, Organisation $organisation)
    {
        $this->ready();
        $data = $this->validated($request, true);
        $agreement = new OrganisationAgreement($data + ['organisation_id' => $organisation->id, 'created_by' => auth()->id(), 'updated_by' => auth()->id()]);
        $this->attach($agreement, $request);
        $agreement->save();
        $this->log($agreement, 'uploaded', $agreement->file_name);

        return redirect()->route('admin.agreements.organisation', $organisation->id)->with('success', $agreement->typeLabel() . ' saved: ' . $agreement->title . '.');
    }

    public function edit(OrganisationAgreement $agreement)
    {
        $this->ready();
        return view('admin.organisation_agreements.edit', ['agreement' => $agreement, 'organisation' => $agreement->organisation]);
    }

    public function update(Request $request, OrganisationAgreement $agreement)
    {
        $this->ready();
        $data = $this->validated($request, false);
        $agreement->fill($data + ['updated_by' => auth()->id()]);
        $old = $agreement->file_path;
        $replaced = $this->attach($agreement, $request);
        $agreement->save();
        // the earlier file is kept on the private disk (nothing is deleted for good), only the record points to the new one
        $this->log($agreement, 'updated', $replaced ? 'new file ' . $agreement->file_name . ' (earlier file kept: ' . basename((string) $old) . ')' : null);

        return redirect()->route('admin.agreements.organisation', $agreement->organisation_id)->with('success', 'Agreement updated.');
    }

    public function destroy(OrganisationAgreement $agreement)
    {
        $this->ready();
        $this->log($agreement, 'removed', $agreement->title);
        $agreement->delete();   // soft delete: the row and its file stay, an admin can bring it back from the database

        return redirect()->route('admin.agreements.organisation', $agreement->organisation_id)->with('success', 'Agreement removed from the list (the record and its file are kept).');
    }

    /** The signed file, inline (PDF / images) or as a download (?download=1). */
    public function file(Request $request, OrganisationAgreement $agreement)
    {
        $this->ready();
        abort_unless($agreement->file_path && Storage::disk(self::DISK)->exists($agreement->file_path), 404, 'No file is stored for this agreement.');
        $download = $request->boolean('download');
        $this->log($agreement, $download ? 'downloaded' : 'viewed', $agreement->file_name);
        $headers = ['Cache-Control' => 'private, no-store, max-age=0', 'X-Content-Type-Options' => 'nosniff', 'X-Robots-Tag' => 'noindex, nofollow'];
        $inline = !$download && in_array($agreement->file_mime, ['application/pdf', 'image/jpeg', 'image/png'], true);

        return $inline
            ? Storage::disk(self::DISK)->response($agreement->file_path, $agreement->file_name, $headers + ['Content-Type' => $agreement->file_mime])
            : Storage::disk(self::DISK)->download($agreement->file_path, $agreement->file_name, $headers);
    }

    private function validated(Request $request, bool $creating): array
    {
        $data = $request->validate([
            'agreement_type' => 'required|in:' . implode(',', array_keys(OrganisationAgreement::TYPES)),
            'title' => 'required|string|max:255',
            'reference_no' => 'nullable|string|max:120',
            'status' => 'required|in:' . implode(',', array_keys(OrganisationAgreement::STATUSES)),
            'signed_on' => 'nullable|date',
            'valid_from' => 'nullable|date',
            'valid_until' => 'nullable|date|after_or_equal:valid_from',
            'auto_renew' => 'nullable|boolean',
            'notice_days' => 'nullable|integer|min:0|max:3650',
            'partner_signatory' => 'nullable|string|max:190',
            'our_signatory' => 'nullable|string|max:190',
            'commercial_terms' => 'nullable|string|max:5000',
            'notes' => 'nullable|string|max:5000',
            'file' => ($creating ? 'required' : 'nullable') . '|file|mimes:' . self::MIMES . '|max:' . self::MAX_KB,
        ], [
            'file.required' => 'Attach the signed MOU / agreement file (PDF, Word or a scan).',
            'file.mimes' => 'The file must be a PDF, Word document (doc, docx) or a JPG / PNG scan.',
            'file.max' => 'The file can be up to 20 MB.',
            'valid_until.after_or_equal' => 'The end date cannot be before the start date.',
        ]);
        $data['auto_renew'] = $request->boolean('auto_renew');
        unset($data['file']);
        return $data;
    }

    /** Store an uploaded file on the private disk under a random name; true when a file was attached. */
    private function attach(OrganisationAgreement $agreement, Request $request): bool
    {
        if (!$request->hasFile('file')) return false;
        $f = $request->file('file');
        $ext = strtolower($f->getClientOriginalExtension() ?: $f->extension() ?: 'pdf');
        $path = $f->storeAs('agreements/' . (int) ($agreement->organisation_id ?: $request->route('organisation')?->id), Str::random(40) . '.' . $ext, self::DISK);
        $name = preg_replace('/[^\w\s().,&-]+/u', '', pathinfo($f->getClientOriginalName(), PATHINFO_FILENAME)) ?: 'agreement';
        $agreement->fill(['file_path' => $path, 'file_name' => Str::limit(trim($name), 150, '') . '.' . $ext, 'file_mime' => $f->getMimeType(), 'file_size' => $f->getSize()]);
        return true;
    }

    private function log(OrganisationAgreement $agreement, string $action, ?string $detail = null): void
    {
        DB::table('organisation_agreement_logs')->insert([
            'agreement_id' => $agreement->id, 'admin_id' => auth()->id(), 'action' => $action,
            'detail' => $detail ? Str::limit($detail, 250, '') : null, 'ip' => request()->ip(), 'created_at' => now(),
        ]);
    }
}
