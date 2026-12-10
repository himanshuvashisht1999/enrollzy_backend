<?php

namespace App\Http\Controllers\Admin;

use App\Http\Controllers\Controller;
use App\Models\CompanyDocument;
use App\Models\CompanyDocumentCategory;
use App\Models\CompanyDocumentFile;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Facades\Storage;
use Illuminate\Support\Str;

/**
 * CRM > Company Documents (6 Dec 2026, owner): soft copies of all company documents, including the minutes of every meeting.
 *  - index():  folders (categories) with counts, search, financial-year filter, renewals due / expired.
 *  - show():   one document or meeting: details, its files (view / download), add files, activity log.
 *  - file():   opens a file from the private disk (never by a web address); every view / download is logged.
 * Nothing is deleted for good: removing a document or a file only hides it (soft delete); the file stays on the private disk.
 * Permissions (module "Company Documents"): company-documents-browse / -add / -edit / -delete. Admin and super admin have them
 * all (Gate::before); other staff only when a role is given them in CRM > Roles.
 */
class CompanyDocumentController extends Controller
{
    private const DISK = 'local';   // storage/app/.private (the web server refuses dot folders)
    private const MAX_KB = 20480;   // 20 MB a file
    private const MIMES = 'pdf,doc,docx,xls,xlsx,csv,jpg,jpeg,png';

    private function ready(): void
    {
        abort_unless(Schema::hasTable('company_documents'), 404, 'Import database/db_changes_2026_12_06_company_documents.sql first.');
    }

    public function index(Request $request)
    {
        $this->ready();
        $categories = CompanyDocumentCategory::withCount('documents')->orderBy('sort_order')->orderBy('name')->get();
        $q = CompanyDocument::with(['category:id,name,icon,is_meeting'])->withCount('files');
        $cat = $categories->firstWhere('id', (int) $request->query('category'));
        if ($cat) $q->where('category_id', $cat->id);
        if ($term = trim((string) $request->query('q'))) {
            $q->where(fn ($w) => $w->where('title', 'like', "%$term%")->orWhere('reference_no', 'like', "%$term%")
                ->orWhere('issued_by', 'like', "%$term%")->orWhere('tags', 'like', "%$term%")->orWhere('meeting_no', 'like', "%$term%")
                ->orWhere('notes', 'like', "%$term%")->orWhere('decisions', 'like', "%$term%")
                ->orWhereHas('files', fn ($f) => $f->where('original_name', 'like', "%$term%")));
        }
        if (preg_match('/^(\d{4})-\d{2}$/', (string) $request->query('fy'), $m)) {
            $q->whereBetween('doc_date', [$m[1] . '-04-01', ($m[1] + 1) . '-03-31']);
        }
        $today = now()->toDateString();
        $view = $request->query('view');
        if ($view === 'due') $q->whereNotNull('valid_until')->where('valid_until', '>=', $today)->whereRaw('valid_until <= DATE_ADD(CURDATE(), INTERVAL remind_days DAY)');
        if ($view === 'expired') $q->whereNotNull('valid_until')->where('valid_until', '<', $today);
        $q->orderByRaw('doc_date IS NULL')->orderByDesc('doc_date')->orderByDesc('id');

        $years = CompanyDocument::whereNotNull('doc_date')->pluck('doc_date')->map(fn ($d) => CompanyDocument::financialYear($d))->unique()->sortDesc()->values();
        $counts = [
            'all' => CompanyDocument::count(),
            'due' => CompanyDocument::whereNotNull('valid_until')->where('valid_until', '>=', $today)->whereRaw('valid_until <= DATE_ADD(CURDATE(), INTERVAL remind_days DAY)')->count(),
            'expired' => CompanyDocument::whereNotNull('valid_until')->where('valid_until', '<', $today)->count(),
            'files' => CompanyDocumentFile::count(),
        ];

        return view('admin.company_documents.index', [
            'categories' => $categories, 'category' => $cat, 'documents' => $q->paginate(30)->withQueryString(),
            'years' => $years, 'counts' => $counts, 'filters' => $request->only(['q', 'category', 'fy', 'view']),
        ]);
    }

    public function create(Request $request)
    {
        $this->ready();
        $categories = $this->categories();
        $doc = new CompanyDocument(['category_id' => (int) $request->query('category') ?: null, 'doc_date' => now(), 'remind_days' => 30]);
        $cat = $categories->firstWhere('id', $doc->category_id);
        if ($cat?->is_meeting) {
            $doc->meeting_type = $cat->slug === 'general-meetings' ? 'agm' : 'board';
            $doc->meeting_no = $this->nextMeetingNo($doc->meeting_type);
        }
        return view('admin.company_documents.form', ['doc' => $doc, 'categories' => $categories, 'nextNos' => $this->nextNos()]);
    }

    public function store(Request $request)
    {
        $this->ready();
        $data = $this->validated($request, true);
        $doc = CompanyDocument::create($data + ['created_by' => auth()->id(), 'updated_by' => auth()->id()]);
        $this->log($doc, 'created', $doc->title);
        $n = $this->attach($doc, $request);
        return redirect()->route('admin.company-documents.show', $doc->id)->with('success', 'Saved: ' . $doc->title . ($n ? ' (' . $n . ' file' . ($n > 1 ? 's' : '') . ')' : '') . '.');
    }

    public function show(CompanyDocument $document)
    {
        $this->ready();
        $document->load(['category', 'files.uploader:id,name', 'creator:id,name']);
        $logs = DB::table('company_document_logs as l')->leftJoin('admin as s', 's.id', '=', 'l.admin_id')->where('l.document_id', $document->id)
            ->orderByDesc('l.id')->limit(40)->get(['l.*', 's.name as staff_name']);
        return view('admin.company_documents.show', ['doc' => $document, 'logs' => $logs]);
    }

    public function edit(CompanyDocument $document)
    {
        $this->ready();
        return view('admin.company_documents.form', ['doc' => $document, 'categories' => $this->categories(), 'nextNos' => $this->nextNos()]);
    }

    public function update(Request $request, CompanyDocument $document)
    {
        $this->ready();
        $data = $this->validated($request, false);
        $document->fill($data + ['updated_by' => auth()->id()]);
        $changed = array_keys($document->getDirty());
        $document->save();
        $this->log($document, 'updated', $changed ? 'changed: ' . implode(', ', array_diff($changed, ['updated_by', 'updated_at'])) : null);
        $this->attach($document, $request);
        return redirect()->route('admin.company-documents.show', $document->id)->with('success', 'Saved.');
    }

    public function destroy(CompanyDocument $document)
    {
        $this->ready();
        $this->log($document, 'removed', $document->title);
        $document->delete();   // soft delete: the record and its files stay (an admin can bring it back from the database)
        return redirect()->route('admin.company-documents.index')->with('success', '"' . $document->title . '" removed from the list (the record and its files are kept).');
    }

    /** Add files to a document (any number, up to 10 at a time). */
    public function addFiles(Request $request, CompanyDocument $document)
    {
        $this->ready();
        $request->validate($this->fileRules(true), $this->fileMessages());
        $n = $this->attach($document, $request);
        return redirect()->route('admin.company-documents.show', $document->id)->with('success', $n . ' file' . ($n > 1 ? 's' : '') . ' added.');
    }

    public function removeFile(CompanyDocumentFile $file)
    {
        $this->ready();
        $doc = CompanyDocument::withTrashed()->findOrFail($file->document_id);
        $this->log($doc, 'file removed', $file->original_name, $file->id);
        $file->delete();       // soft delete: the file stays on the private disk
        return redirect()->route('admin.company-documents.show', $doc->id)->with('success', $file->original_name . ' removed from the list (the file is kept).');
    }

    /** A file, inline (PDF / images) or as a download (?download=1). */
    public function file(Request $request, CompanyDocumentFile $file)
    {
        $this->ready();
        $doc = CompanyDocument::find($file->document_id);
        abort_unless($doc && Storage::disk(self::DISK)->exists($file->path), 404, 'This file is not stored.');
        $download = $request->boolean('download') || !$file->viewable();
        $this->log($doc, $download ? 'downloaded' : 'viewed', $file->original_name, $file->id);
        $headers = ['Cache-Control' => 'private, no-store, max-age=0', 'X-Content-Type-Options' => 'nosniff', 'X-Robots-Tag' => 'noindex, nofollow'];
        return $download
            ? Storage::disk(self::DISK)->download($file->path, $file->original_name, $headers)
            : Storage::disk(self::DISK)->response($file->path, $file->original_name, $headers + ['Content-Type' => $file->mime]);
    }

    /** Add a folder (category). */
    public function storeCategory(Request $request)
    {
        $this->ready();
        $data = $request->validate(['name' => 'required|string|max:120', 'is_meeting' => 'nullable|boolean'], ['name.required' => 'Type a name for the folder.']);
        $name = trim($data['name']);
        $slug = Str::slug($name) ?: 'folder';
        if (CompanyDocumentCategory::where('slug', $slug)->orWhere('name', $name)->exists()) {
            return back()->with('error', 'A folder called "' . $name . '" is already there.');
        }
        $cat = CompanyDocumentCategory::create(['name' => $name, 'slug' => $slug, 'icon' => $request->boolean('is_meeting') ? 'fa-users' : 'fa-folder',
            'is_meeting' => $request->boolean('is_meeting'), 'sort_order' => 500]);
        return redirect()->route('admin.company-documents.index', ['category' => $cat->id])->with('success', 'Folder "' . $name . '" added.');
    }

    private function categories()
    {
        return CompanyDocumentCategory::orderBy('sort_order')->orderBy('name')->get();
    }

    /** "BM 3/2026-27": the next number for a meeting type in the current financial year. */
    private function nextMeetingNo(string $type): string
    {
        $prefix = ['board' => 'BM', 'agm' => 'AGM', 'egm' => 'EGM', 'committee' => 'CM', 'partners' => 'FM'][$type] ?? 'M';
        $fy = CompanyDocument::financialYear(now());
        $start = substr($fy, 0, 4) . '-04-01';
        $n = CompanyDocument::where('meeting_type', $type)->where('doc_date', '>=', $start)->where('doc_date', '<=', (substr($fy, 0, 4) + 1) . '-03-31')->count();
        return $prefix . ' ' . ($n + 1) . '/' . $fy;
    }

    private function nextNos(): array
    {
        return collect(array_keys(CompanyDocument::MEETING_TYPES))->mapWithKeys(fn ($t) => [$t => $this->nextMeetingNo($t)])->all();
    }

    private function validated(Request $request, bool $creating): array
    {
        $data = $request->validate([
            'category_id' => 'required|integer|exists:company_document_categories,id',
            'title' => 'required|string|max:255',
            'doc_date' => 'nullable|date',
            'reference_no' => 'nullable|string|max:120',
            'issued_by' => 'nullable|string|max:190',
            'valid_until' => 'nullable|date',
            'remind_days' => 'nullable|integer|min:0|max:3650',
            'tags' => 'nullable|string|max:255',
            'notes' => 'nullable|string|max:10000',
            'meeting_type' => 'nullable|in:' . implode(',', array_keys(CompanyDocument::MEETING_TYPES)),
            'meeting_no' => 'nullable|string|max:60',
            'meeting_venue' => 'nullable|string|max:190',
            'attendees' => 'nullable|string|max:5000',
            'agenda' => 'nullable|string|max:20000',
            'decisions' => 'nullable|string|max:20000',
        ] + $this->fileRules(false), [
            'category_id.required' => 'Choose a folder.',
            'title.required' => 'Type a title, e.g. "Certificate of incorporation" or "Board meeting – appointment of auditor".',
        ] + $this->fileMessages());
        $data['remind_days'] = (int) ($data['remind_days'] ?? 30);
        $cat = CompanyDocumentCategory::find($data['category_id']);
        if ($cat?->is_meeting && empty($data['meeting_type'])) $data['meeting_type'] = $cat->slug === 'general-meetings' ? 'agm' : 'board';
        unset($data['files'], $data['file_kind']);
        return $data;
    }

    private function fileRules(bool $required): array
    {
        return [
            'files' => ($required ? 'required' : 'nullable') . '|array|max:10',
            'files.*' => 'file|mimes:' . self::MIMES . '|max:' . self::MAX_KB,
            'file_kind' => 'nullable|in:' . implode(',', array_keys(CompanyDocumentFile::KINDS)),
        ];
    }

    private function fileMessages(): array
    {
        return [
            'files.required' => 'Choose at least one file.',
            'files.max' => 'Up to 10 files at a time.',
            'files.*.mimes' => 'Files can be PDF, Word, Excel / CSV or a JPG / PNG scan.',
            'files.*.max' => 'Each file can be up to 20 MB.',
        ];
    }

    /** Store uploaded files on the private disk under random names; returns how many were stored. */
    private function attach(CompanyDocument $doc, Request $request): int
    {
        $kind = (string) $request->input('file_kind', 'document');
        if (!isset(CompanyDocumentFile::KINDS[$kind])) $kind = 'document';
        $n = 0;
        foreach ((array) $request->file('files', []) as $f) {
            if (!$f || !$f->isValid()) continue;
            $ext = strtolower($f->getClientOriginalExtension() ?: $f->extension() ?: 'pdf');
            $path = $f->storeAs('company-docs/' . $doc->id, Str::random(40) . '.' . $ext, self::DISK);
            $name = preg_replace('/[^\w\s().,&-]+/u', '', pathinfo($f->getClientOriginalName(), PATHINFO_FILENAME)) ?: 'document';
            $row = CompanyDocumentFile::create([
                'document_id' => $doc->id, 'kind' => $kind, 'path' => $path, 'original_name' => Str::limit(trim($name), 150, '') . '.' . $ext,
                'mime' => $f->getMimeType(), 'size' => $f->getSize(), 'uploaded_by' => auth()->id(),
            ]);
            $this->log($doc, 'file added', $row->kindLabel() . ': ' . $row->original_name, $row->id);
            $n++;
        }
        return $n;
    }

    private function log(CompanyDocument $doc, string $action, ?string $detail = null, ?int $fileId = null): void
    {
        DB::table('company_document_logs')->insert([
            'document_id' => $doc->id, 'file_id' => $fileId, 'admin_id' => auth()->id(), 'action' => $action,
            'detail' => $detail ? Str::limit($detail, 250, '') : null, 'ip' => request()->ip(), 'created_at' => now(),
        ]);
    }
}
