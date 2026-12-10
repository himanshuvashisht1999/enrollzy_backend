<?php

namespace App\Support\Calling;

use App\Models\Admin;
use Carbon\Carbon;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;
use Illuminate\Support\Str;

/**
 * 2 Dec 2026 (owner): an escalation is a live thread between the caller who raised it and the person it went to.
 * - Both see it (CRM > Escalations and the Calling App), both can write comments, either can open the status form.
 * - It stays open until someone closes it by hand (the raiser, the person it went to, anyone above them, or an admin);
 *   a call by the manager no longer closes it, the call's status and comment go into the thread instead.
 * - Closed escalations stay searchable (History: name, CRM id or words, date range).
 * Tables: lead_escalations (one row per escalation) + lead_escalation_messages (the thread).
 */
class Escalations
{
    public function __construct(private CommandCenter $cc)
    {
    }

    public static function ready(): bool
    {
        return Schema::hasTable('lead_escalations') && Schema::hasTable('lead_escalation_messages');
    }

    /** the raiser, the person it is with now, anyone who wrote in the thread (3 Dec: also whoever passed it on), anyone above them, or an admin */
    public function canSee(Admin $u, object $e): bool
    {
        if ($this->cc->role($u) === 'admin' || (int) $e->raised_by === (int) $u->id || (int) $e->team_lead_id === (int) $u->id) return true;
        $below = $this->cc->below((int) $u->id);
        if (in_array((int) $e->raised_by, $below, true) || ($e->team_lead_id && in_array((int) $e->team_lead_id, $below, true))) return true;
        return DB::table('lead_escalation_messages')->where('escalation_id', $e->id)->whereIn('admin_id', array_merge([(int) $u->id], $below))->exists();
    }

    /**
     * 7 Dec 2026 (owner: "need call button in the escalation"): may $u ring this student because of an OPEN escalation about
     * them that $u can see (raiser, the person it is with, anyone in the thread, their managers, admins)? Closed ones do not count.
     */
    public static function allowsCall(Admin $u, int $customerId): bool
    {
        if (!self::ready()) return false;
        $open = DB::table('lead_escalations')->where('customer_id', $customerId)->where('status', 'open')->get(['id', 'raised_by', 'team_lead_id']);
        if ($open->isEmpty()) return false;
        $esc = app(self::class);
        if ($esc->cc->role($u) === 'admin') return true;
        // 7 Dec 2026 (owner, Manpreet refused): "anyone who assigned or to whom it is being assigned or further assigned, anyone who
        // is in the loop can call on escalation": raiser, the person it is with now, everyone who passed it on or wrote in the
        // thread, the student's assigned caller and whoever assigned the student - and the managers above any of them.
        $loop = array_merge($open->pluck('raised_by')->all(), $open->pluck('team_lead_id')->all(),
            DB::table('lead_escalation_messages')->whereIn('escalation_id', $open->pluck('id'))->pluck('admin_id')->all(),
            DB::table('lead_assignments')->where('customer_id', $customerId)->pluck('staff_id')->all(),
            DB::table('lead_assignments')->where('customer_id', $customerId)->pluck('assigned_by')->all());
        $loop = array_values(array_unique(array_filter(array_map('intval', $loop))));
        if (in_array((int) $u->id, $loop, true)) return true;
        return (bool) array_intersect($loop, $esc->cc->below((int) $u->id));
    }

    public function find(int $id): ?object
    {
        return $this->base()->where('e.id', $id)->first();
    }

    private function base()
    {
        return DB::table('lead_escalations as e')
            ->leftJoin('users as c', 'c.id', '=', 'e.customer_id')
            ->leftJoin('admin as rb', 'rb.id', '=', 'e.raised_by')
            ->leftJoin('admin as tl', 'tl.id', '=', 'e.team_lead_id')
            ->leftJoin('admin as cb', 'cb.id', '=', 'e.resolved_by')
            ->select(['e.*', 'c.name as lead', 'rb.name as raised_by_name', 'tl.name as team_lead_name', 'cb.name as closed_by_name'])
            ->selectRaw('(SELECT COUNT(*) FROM lead_escalation_messages m WHERE m.escalation_id = e.id) AS messages')
            ->selectRaw('(SELECT MAX(m.created_at) FROM lead_escalation_messages m WHERE m.escalation_id = e.id) AS last_message_at');
    }

    /** limit a query to the escalations this person may see */
    private function scoped($q, Admin $u)
    {
        if ($this->cc->role($u) === 'admin') return $q; // admins see every escalation
        $ids = array_values(array_unique(array_merge([(int) $u->id], $this->cc->below((int) $u->id))));
        return $q->where(fn ($w) => $w->whereIn('e.raised_by', $ids)->orWhereIn('e.team_lead_id', $ids)
            ->orWhereIn('e.id', DB::table('lead_escalation_messages')->whereIn('admin_id', $ids)->select('escalation_id')));
    }

    /** open escalations I raised or that came to me (managers: their team's too), latest activity first */
    public function open(Admin $u, int $limit = 100): Collection
    {
        return $this->scoped($this->base()->where('e.status', 'open'), $u)
            ->orderByRaw('COALESCE((SELECT MAX(m.created_at) FROM lead_escalation_messages m WHERE m.escalation_id = e.id), e.created_at) DESC')
            ->limit($limit)->get();
    }

    /** History: every escalation I may see (open and closed), by student name / CRM id / words, raised in a date range */
    public function history(Admin $u, string $search = '', ?string $from = null, ?string $to = null, string $state = 'all')
    {
        $q = $this->scoped($this->base(), $u);
        if ($state === 'open' || $state === 'closed') $q->where('e.status', $state === 'open' ? 'open' : 'resolved');
        if ($from) $q->whereDate('e.created_at', '>=', $from);
        if ($to) $q->whereDate('e.created_at', '<=', $to);
        $search = trim($search);
        if ($search !== '') {
            $q->where(function ($w) use ($search) {
                if (ctype_digit($search)) $w->orWhere('e.customer_id', (int) $search)->orWhere('e.id', (int) $search);
                $like = '%' . str_replace(['%', '_'], ['\%', '\_'], $search) . '%';
                $w->orWhere('c.name', 'like', $like)->orWhere('e.reason', 'like', $like)->orWhere('e.resolution', 'like', $like)
                    ->orWhereExists(fn ($m) => $m->from('lead_escalation_messages as m')->whereColumn('m.escalation_id', 'e.id')->where('m.body', 'like', $like));
            });
        }
        return $q->orderByDesc('e.id');
    }

    /** the thread: the reason first, then every comment */
    public function thread(object $e): array
    {
        $out = [['who' => $e->raised_by_name ?: 'Caller', 'admin_id' => (int) $e->raised_by, 'body' => $e->reason, 'at' => Carbon::parse($e->created_at), 'kind' => 'reason']];
        $rows = DB::table('lead_escalation_messages as m')->leftJoin('admin as a', 'a.id', '=', 'm.admin_id')
            ->where('m.escalation_id', $e->id)->orderBy('m.id')->get(['m.*', 'a.name']);
        foreach ($rows as $r) {
            $out[] = ['who' => $r->name ?: 'Staff', 'admin_id' => (int) $r->admin_id, 'body' => $r->body, 'at' => Carbon::parse($r->created_at), 'kind' => $r->kind ?? 'comment',
                'id' => (int) $r->id, 'file' => !empty($r->file_path) ? ['name' => $r->file_name ?: 'file', 'mime' => (string) $r->file_mime, 'size' => (int) $r->file_size,
                    'image' => str_starts_with((string) $r->file_mime, 'image/'), 'url' => route('admin.calling.escalations.file', ['escalation' => $e->id, 'message' => $r->id])] : null];
        }
        if ($e->status === 'resolved') {
            $out[] = ['who' => $e->closed_by_name ?: 'Staff', 'admin_id' => (int) $e->resolved_by, 'body' => 'Closed the escalation' . ($e->resolution ? ': ' . $e->resolution : ''),
                'at' => $e->resolved_at ? Carbon::parse($e->resolved_at) : Carbon::parse($e->updated_at), 'kind' => 'closed'];
        }
        return $out;
    }

    /** 3 Dec 2026: images and documents a comment may carry (no SVG / HTML: they can run script) */
    public const FILE_TYPES = ['jpg', 'jpeg', 'png', 'webp', 'gif', 'pdf', 'doc', 'docx', 'xls', 'xlsx', 'csv', 'txt'];
    public const FILE_MAX_KB = 10240;

    public static function filesReady(): bool
    {
        return Schema::hasColumn('lead_escalation_messages', 'file_path');
    }

    public function reply(int $id, Admin $u, string $body, string $kind = 'comment', ?\Illuminate\Http\UploadedFile $file = null): ?string
    {
        $e = $this->find($id);
        if (!$e || !$this->canSee($u, $e)) return 'This escalation is not yours.';
        if ($e->status !== 'open') return 'This escalation is closed.';
        $body = mb_substr(trim(strip_tags($body)), 0, 1000);
        if ($body === '' && !$file) return 'Write a comment or attach a file.';
        $row = ['escalation_id' => $id, 'admin_id' => $u->id, 'kind' => $kind, 'body' => $body !== '' ? $body : 'Attached a file', 'created_at' => now(), 'updated_at' => now()];
        if ($file) {
            if (!self::filesReady()) return 'Attachments are not set up yet.';
            $ext = strtolower($file->getClientOriginalExtension() ?: $file->extension() ?: '');
            if (!$file->isValid() || !in_array($ext, self::FILE_TYPES, true) || !in_array(strtolower((string) $file->extension()), self::FILE_TYPES, true)) {
                return 'Attach an image (JPG, PNG, WEBP, GIF), a PDF, a Word or Excel file, CSV or text.';
            }
            if ($file->getSize() > self::FILE_MAX_KB * 1024) return 'The file is larger than 10 MB.';
            // private disk (storage/app/private): never reachable by URL; served only through the checked file route
            $path = $file->storeAs('escalations/' . now()->format('Y-m'), $id . '_' . bin2hex(random_bytes(8)) . '.' . $ext, 'local');
            if (!$path) return 'The file could not be saved. Try again.';
            $row += ['file_path' => $path, 'file_name' => mb_substr(preg_replace('/[^\w .()-]+/u', '_', $file->getClientOriginalName()), 0, 190),
                'file_mime' => mb_substr((string) $file->getMimeType(), 0, 100), 'file_size' => (int) $file->getSize()];
        }
        DB::table('lead_escalation_messages')->insert($row);
        DB::table('lead_escalations')->where('id', $id)->update(['updated_at' => now()]);
        $this->markRead($id, $u);
        $this->log((int) $e->customer_id, $u->id, 'escalation_comment', 'Escalation comment: ' . $row['body'] . (isset($row['file_name']) ? ' [file: ' . $row['file_name'] . ']' : ''));
        return null;
    }

    /** the attachment of a comment, for someone who may see the escalation; null otherwise */
    public function file(int $id, int $messageId, Admin $u): ?object
    {
        $e = $this->find($id);
        if (!$e || !$this->canSee($u, $e) || !self::filesReady()) return null;
        $m = DB::table('lead_escalation_messages')->where('id', $messageId)->where('escalation_id', $id)->whereNotNull('file_path')->first(['file_path', 'file_name', 'file_mime']);
        return $m && \Illuminate\Support\Facades\Storage::disk('local')->exists($m->file_path) ? $m : null;
    }

    public function markRead(int $id, Admin $u): void
    {
        if (!Schema::hasTable('lead_escalation_reads')) return;
        DB::table('lead_escalation_reads')->updateOrInsert(['escalation_id' => $id, 'admin_id' => $u->id], ['read_at' => now()]);
    }

    /** 3 Dec 2026 (owner): staff an open escalation can be passed on to (everyone active except the person it is with now) */
    public function forwardOptions(object $e, Admin $u)
    {
        return Admin::where('status', 'active')->where('id', '<>', (int) $e->team_lead_id)->orderBy('name')->get(['id', 'name']);
    }

    /**
     * 3 Dec 2026 (owner): escalate further. The escalation moves to another staff member (they get the notification); the
     * thread records who passed it on, to whom and why, and everyone already in it keeps seeing it.
     */
    public function forward(int $id, Admin $u, int $toId, string $reason): ?string
    {
        $e = $this->find($id);
        if (!$e || !$this->canSee($u, $e)) return 'This escalation is not yours.';
        if ($e->status !== 'open') return 'This escalation is already closed.';
        $to = Admin::where('status', 'active')->find($toId);
        if (!$to) return 'Choose a staff member to escalate to.';
        if ((int) $to->id === (int) $e->team_lead_id) return 'It is already with ' . $to->name . '.';
        $reason = mb_substr(trim(strip_tags($reason)), 0, 500);
        if ($reason === '') return 'Write why you are escalating it further.';
        $body = 'Escalated further to ' . $to->name . ($e->team_lead_name ? ' (was with ' . $e->team_lead_name . ')' : '') . ': ' . $reason;
        DB::table('lead_escalation_messages')->insert(['escalation_id' => $id, 'admin_id' => $u->id, 'kind' => 'forward', 'body' => $body, 'created_at' => now(), 'updated_at' => now()]);
        DB::table('lead_escalations')->where('id', $id)->update(['team_lead_id' => $to->id, 'updated_at' => now()]);
        $this->markRead($id, $u);
        $this->log((int) $e->customer_id, $u->id, 'escalation_forwarded', $body);
        return null;
    }

    public function close(int $id, Admin $u, ?string $note): ?string
    {
        $e = $this->find($id);
        if (!$e || !$this->canSee($u, $e)) return 'This escalation is not yours.';
        if ($e->status !== 'open') return 'This escalation is already closed.';
        $note = $note !== null ? mb_substr(trim(strip_tags($note)), 0, 500) : null;
        DB::table('lead_escalations')->where('id', $id)->update(['status' => 'resolved', 'resolved_by' => $u->id, 'resolved_at' => now(),
            'resolution' => $note ?: null, 'updated_at' => now()]);
        $this->log((int) $e->customer_id, $u->id, 'escalation_resolved', 'Closed the escalation' . ($note ? ': ' . $note : ''));
        return null;
    }

    /** a call saved on an escalated lead by either side goes into its thread (status + comment) */
    public function addCall(int $customerId, Admin $caller, ?string $statusName, ?string $comment): int
    {
        if (!self::ready()) return 0;
        $n = 0;
        foreach (DB::table('lead_escalations')->where('customer_id', $customerId)->where('status', 'open')->get() as $e) {
            $e->raised_by_name = null; $e->team_lead_name = null;
            if (!$this->canSee($caller, $e)) continue;
            $body = trim('Saved a call' . ($statusName ? ': ' . $statusName : '') . ($comment ? ' — ' . mb_substr(trim(strip_tags($comment)), 0, 800) : ''));
            DB::table('lead_escalation_messages')->insert(['escalation_id' => $e->id, 'admin_id' => $caller->id, 'kind' => 'call', 'body' => $body, 'created_at' => now(), 'updated_at' => now()]);
            DB::table('lead_escalations')->where('id', $e->id)->update(['updated_at' => now()]);
            $n++;
        }
        return $n;
    }

    /** escalations with a comment from someone else since I last wrote (or since it was raised): the "new" dot */
    public function unreadFor(Admin $u, Collection $list): array
    {
        $out = [];
        $reads = Schema::hasTable('lead_escalation_reads')
            ? DB::table('lead_escalation_reads')->where('admin_id', $u->id)->whereIn('escalation_id', $list->pluck('id')->all() ?: [0])->pluck('read_at', 'escalation_id') : collect();
        foreach ($list as $e) {
            $read = $reads[$e->id] ?? null;
            // something from someone else since I last opened it (or ever, if I never did)
            $newer = DB::table('lead_escalation_messages')->where('escalation_id', $e->id)->where('admin_id', '<>', $u->id)
                ->when($read, fn ($q) => $q->where('created_at', '>=', $read))->exists(); // same second counts as new: never miss one
            // a new escalation sent to me that I have not opened yet
            $newToMe = !$read && (int) $e->team_lead_id === (int) $u->id && (int) $e->raised_by !== (int) $u->id;
            $out[$e->id] = $newer || $newToMe;
        }
        return $out;
    }

    /**
     * 3 Dec 2026 (owner): notifications. The open escalations I take part in (raised, sent to me, or commented on) that
     * have something new for me: a new escalation sent to me, or a comment / call from someone else since I last opened it.
     */
    public function pulse(Admin $u): array
    {
        if (!self::ready()) return ['on' => false];
        $mine = DB::table('lead_escalation_messages')->where('admin_id', $u->id)->select('escalation_id');
        $list = $this->base()->where('e.status', 'open')
            ->where(fn ($w) => $w->where('e.raised_by', $u->id)->orWhere('e.team_lead_id', $u->id)->orWhereIn('e.id', $mine))
            ->orderByDesc('e.updated_at')->limit(50)->get();
        $unread = $this->unreadFor($u, $list);
        $items = [];
        foreach ($list as $e) {
            if (empty($unread[$e->id])) continue;
            $last = DB::table('lead_escalation_messages as m')->leftJoin('admin as a', 'a.id', '=', 'm.admin_id')
                ->where('m.escalation_id', $e->id)->where('m.admin_id', '<>', $u->id)->orderByDesc('m.id')->first(['m.id', 'm.body', 'm.created_at', 'a.name']);
            $items[] = ['id' => (int) $e->id, 'key' => $e->id . ':' . ($last->id ?? 0), 'lead' => $e->lead ?: 'Lead #' . $e->customer_id,
                'what' => $last ? trim(($last->name ?: 'Staff') . ': ' . Str::limit((string) $last->body, 70)) : 'New escalation from ' . ($e->raised_by_name ?: 'a caller') . ': ' . Str::limit((string) $e->reason, 60),
                'ago' => Carbon::parse($last->created_at ?? $e->created_at)->diffForHumans(),
                'url' => route('admin.calling.escalations.show', $e->id), 'app_url' => route('admin.mobile.escalation', $e->id)];
        }
        return ['on' => true, 'count' => count($items), 'items' => array_slice($items, 0, 8), 'all_url' => route('admin.calling.escalations.index')];
    }

    private function log(int $customerId, int $adminId, string $type, string $text): void
    {
        DB::table('lead_activity_logs')->insert(['customer_id' => $customerId, 'admin_id' => $adminId, 'action_type' => $type, 'description' => mb_substr($text, 0, 500),
            'properties' => json_encode([]), 'created_at' => now(), 'updated_at' => now()]);
    }
}
