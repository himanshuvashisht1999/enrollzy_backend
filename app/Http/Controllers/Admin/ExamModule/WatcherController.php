<?php

namespace App\Http\Controllers\Admin\ExamModule;

use App\Http\Controllers\Controller;
use App\Models\ExamModule\WatchChange;
use App\Models\ExamModule\WatchNotice;
use App\Models\ExamModule\WatchSource;
use App\Services\ExamModule\Watcher\Watcher;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

/**
 * 27 Nov 2026: CRM > Exam Module > Official Site Watcher. Changes waiting for approval (approve / reject), changes made
 * automatically (undo), the official pages watched (add, switch off, check now), the official notices found (show / hide),
 * and the settings (switch, AI engine, daily AI limit, what may go live without approval).
 */
class WatcherController extends Controller
{
    public function __construct(private Watcher $watcher) {}

    public function index(Request $request)
    {
        $tab = in_array($request->tab, ['queue', 'done', 'sources', 'notices', 'settings'], true) ? $request->tab : 'queue';
        $names = $this->names();
        $data = ['tab' => $tab, 'names' => $names, 'set' => $this->watcher->settings(), 'aiToday' => $this->watcher->aiCallsToday(),
            'counts' => ['queue' => WatchChange::where('status', 'pending')->count(), 'sources' => WatchSource::count(), 'notices' => WatchNotice::count()]];
        if ($tab === 'queue') $data['items'] = WatchChange::where('status', 'pending')->latest('id')->paginate(50)->withQueryString();
        if ($tab === 'done') $data['items'] = WatchChange::where('status', '!=', 'pending')->latest('updated_at')->paginate(50)->withQueryString();
        if ($tab === 'sources') $data['items'] = WatchSource::orderBy('entity_type')->orderBy('next_check_at')->paginate(100)->withQueryString();
        if ($tab === 'notices') $data['items'] = WatchNotice::latest('id')->paginate(100)->withQueryString();
        $data['entities'] = $tab === 'sources' ? [
            'exam' => DB::table('exm_exams')->whereNull('deleted_at')->orderBy('name')->pluck('name', 'id'),
            'counselling' => DB::table('cns_counsellings')->whereNull('deleted_at')->orderBy('name')->pluck('name', 'id'),
        ] : [];
        return view('admin.exam-module.watcher', $data);
    }

    public function approve(WatchChange $change)
    {
        if ($change->kind === 'cutoff_file') {
            $change->update(['status' => 'applied', 'status_note' => 'marked as handled', 'decided_by' => auth('admin')->id(), 'decided_at' => now()]);
            return back()->with('success', 'Marked as handled. Import the file with the counselling cut-off import.');
        }
        $ok = $this->watcher->applyChange($change, auth('admin')->id());
        return back()->with($ok ? 'success' : 'error', $ok ? 'Applied: the website shows it within a minute.' : 'Could not apply: ' . ($change->fresh()->status_note ?? 'see the note'));
    }

    public function reject(WatchChange $change)
    {
        if ($change->status === 'pending') $change->update(['status' => 'rejected', 'decided_by' => auth('admin')->id(), 'decided_at' => now()]);
        return back()->with('success', 'Rejected.');
    }

    public function undo(WatchChange $change)
    {
        $ok = $this->watcher->undo($change, auth('admin')->id());
        return back()->with($ok ? 'success' : 'error', $ok ? 'Undone: the old value is back.' : 'This change cannot be undone.');
    }

    public function storeSource(Request $request)
    {
        $d = $request->validate(['entity' => 'required|regex:/^(exam|counselling):\d+$/', 'url' => 'required|url|max:600', 'label' => 'nullable|string|max:190']);
        [$type, $id] = explode(':', $d['entity']);
        WatchSource::create(['entity_type' => $type, 'entity_id' => (int) $id, 'url' => $d['url'], 'label' => $d['label'] ?: 'Added page', 'is_active' => true, 'auto_added' => false]);
        return back()->with('success', 'Page added. It is read on the next run (or press Check now).');
    }

    public function toggleSource(WatchSource $source)
    {
        $source->update(['is_active' => !$source->is_active]);
        return back()->with('success', $source->is_active ? 'Watching this page again.' : 'This page is no longer watched.');
    }

    public function destroySource(WatchSource $source)
    {
        if ($source->auto_added) return back()->with('error', 'This page comes from the official website field: switch it off instead.');
        $source->delete();
        return back()->with('success', 'Page removed.');
    }

    public function checkSource(WatchSource $source)
    {
        @set_time_limit(300);
        $r = $this->watcher->check($source, true);
        $s = $source->fresh();
        $name = $this->names()[$s->entity_type][$s->entity_id] ?? '';
        return back()->with($r['failed'] ? 'error' : 'success', "{$name}: {$s->last_status}");
    }

    public function toggleNotice(WatchNotice $notice)
    {
        $notice->update(['is_visible' => !$notice->is_visible]);
        return back()->with('success', $notice->is_visible ? 'Notice shown on the website.' : 'Notice hidden from the website.');
    }

    public function settings(Request $request)
    {
        $d = $request->validate(['engine' => 'required|in:claude,gemini', 'claude_model' => 'required|string|max:60', 'max_ai_calls_per_day' => 'required|integer|min:0|max:500',
            'min_confidence' => 'required|numeric|min:0.5|max:1', 'notify_email' => 'nullable|email|max:190']);
        $d += ['enabled' => $request->boolean('enabled'), 'auto_apply_dates' => $request->boolean('auto_apply_dates'), 'auto_publish_notices' => $request->boolean('auto_publish_notices'), 'updated_at' => now()];
        DB::table('exm_watch_settings')->where('id', DB::table('exm_watch_settings')->min('id'))->update($d);
        return back()->with('success', 'Settings saved.');
    }

    /** ['exam' => [id => short name], 'counselling' => [...]] */
    private function names(): array
    {
        $n = fn ($t) => DB::table($t)->get(['id', 'name', 'short_name'])->mapWithKeys(fn ($r) => [$r->id => $r->short_name ?: $r->name])->all();
        return ['exam' => $n('exm_exams'), 'counselling' => $n('cns_counsellings')];
    }
}
