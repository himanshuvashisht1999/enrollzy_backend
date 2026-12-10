<?php

namespace App\Support\Listings;

use App\Models\ListingChangeRequest;
use App\Models\ListingClaim;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Mail;

/**
 * Claim your institution, the CRM side (Organisations > Listing claims / Owner change requests).
 *  - Claims: approve (the account becomes an owner of the organisation or campus), reject, or remove access later.
 *  - Change requests: staff tick the fields to apply (and may correct a value first); approving writes them to
 *    organisations / campuses / organisation_courses. Unticked fields are not applied ("partly approved").
 * The owner gets an email at the official address (and the account's email) after every decision.
 * The website side is enrollzy_frontend App\Support\Listings\Claims + ListingClaimController.
 */
class Approvals
{
    // ------------------------------------------------------------------ claims

    public static function approveClaim(ListingClaim $c, ?string $note, int $adminId): void
    {
        $c->update(['status' => 'approved', 'note' => $note, 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
        self::mail($c, 'Your claim of ' . $c->label() . ' is approved',
            "Good news: your claim of " . $c->label() . " on Enrollzy is approved.\n\n"
            . "You can now see every detail we show for it and send corrections (fees, contacts, courses and more). Our team checks each change before it goes live.\n\n"
            . "Manage it here (sign in with your Enrollzy account):\n" . self::site('/user/businesses/' . $c->id)
            . ($note ? "\n\nNote from our team: $note" : ''));
    }

    public static function rejectClaim(ListingClaim $c, string $note, int $adminId): void
    {
        $c->update(['status' => 'rejected', 'note' => $note, 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
        self::mail($c, 'Your claim of ' . $c->label() . ' on Enrollzy',
            "Thank you for claiming " . $c->label() . " on Enrollzy. We could not approve the claim:\n\n$note\n\n"
            . "You can send it again with an email address shown on the listing's official website:\n" . self::site('/user/businesses'));
    }

    /** remove an owner's access (left the institution, disputed claim...); their waiting change requests are closed */
    public static function revokeClaim(ListingClaim $c, string $note, int $adminId): void
    {
        DB::transaction(function () use ($c, $note, $adminId) {
            $c->update(['status' => 'revoked', 'note' => $note, 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
            ListingChangeRequest::where('claim_id', $c->id)->where('status', 'pending')
                ->update(['status' => 'rejected', 'note' => 'Owner access removed.', 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
        });
        self::mail($c, 'Your access to ' . $c->label() . ' on Enrollzy', "Your owner access to " . $c->label() . " on Enrollzy has been removed.\n\n$note\n\nIf you think this is a mistake, reply to info@enrollzy.com.");
    }

    // ------------------------------------------------------------------ change requests

    /** the fields a request can touch, for the request's organisation type and level */
    public static function fields(ListingChangeRequest $r): array
    {
        $type = (int) ($r->organisation->organisation_type_id ?? 0);
        return $r->campus_id ? OwnerFields::campus($type) : OwnerFields::org($type);
    }

    /** the live value now (to show "changed since the request") */
    public static function live(ListingChangeRequest $r, string $field)
    {
        $row = $r->campus_id ? DB::table('campuses')->where('id', $r->campus_id)->first() : DB::table('organisations')->where('id', $r->organisation_id)->first();
        $f = self::fields($r)[$field] ?? null;
        return $f ? (OwnerFields::current($row, [$field => $f])[$field] ?? null) : null;
    }

    /**
     * Apply the ticked fields. $pick: ['listing' => [field => 1], 'programmes' => [id => [field => 1]]];
     * $values: the same shape with values staff corrected (else the requested value is used).
     */
    public static function apply(ListingChangeRequest $r, array $pick, array $values, ?string $note, int $adminId): array
    {
        $fields = self::fields($r);
        $changes = (array) $r->changes;
        $applied = []; $skipped = 0; $total = 0;

        DB::transaction(function () use ($r, $pick, $values, $fields, $changes, &$applied, &$skipped, &$total, $note, $adminId) {
            // the organisation or campus
            $table = $r->campus_id ? 'campuses' : 'organisations';
            $key = $r->campus_id ?: $r->organisation_id;
            $row = DB::table($table)->where('id', $key)->first();
            $set = [];
            foreach ((array) ($changes['listing'] ?? []) as $k => $new) {
                if (!isset($fields[$k])) continue;
                $total++;
                if (empty($pick['listing'][$k])) { $skipped++; continue; }
                $kind = $fields[$k][1];
                $v = OwnerFields::norm(array_key_exists($k, (array) ($values['listing'] ?? [])) ? $values['listing'][$k] : $new, $kind);
                $set[$k] = self::store($table, $k, $v, $kind);
                $applied['listing'][$k] = [OwnerFields::current($row, [$k => $fields[$k]])[$k], $v];
            }
            if ($set) {
                if ($table === 'campuses') $set['last_updated_on'] = now();
                DB::table($table)->where('id', $key)->update($set + ['updated_at' => now()]);
            }

            // programmes (only rows of this organisation and level)
            foreach ((array) ($changes['programmes'] ?? []) as $pid => $vals) {
                $p = DB::table('organisation_courses')->where('id', (int) $pid)->where('organisation_id', $r->organisation_id)
                    ->where(fn ($q) => $r->campus_id ? $q->where('campus_id', $r->campus_id) : $q->whereNull('campus_id'))->first();
                if (!$p) { $total += count((array) $vals); $skipped += count((array) $vals); continue; }
                $pset = [];
                foreach ((array) $vals as $k => $new) {
                    if (!isset(OwnerFields::PROGRAMME[$k])) continue;
                    $total++;
                    if (empty($pick['programmes'][$pid][$k])) { $skipped++; continue; }
                    $kind = OwnerFields::PROGRAMME[$k][1];
                    $v = OwnerFields::norm(array_key_exists($k, (array) ($values['programmes'][$pid] ?? [])) ? $values['programmes'][$pid][$k] : $new, $kind);
                    if ($k === 'discontinued') $pset['status'] = $v ? 0 : 1;
                    else $pset[$k] = $v;
                    $applied['programmes'][$pid][$k] = [OwnerFields::current($p, [$k => OwnerFields::PROGRAMME[$k]])[$k], $v];
                }
                if (array_key_exists('total_fees', $pset) || array_key_exists('fee_after_scholarship', $pset)) {
                    // the fee text the site also shows: the same wording as the official fee check
                    $tot = $pset['total_fees'] ?? $p->total_fees; $sch = array_key_exists('fee_after_scholarship', $pset) ? $pset['fee_after_scholarship'] : $p->fee_after_scholarship;
                    if ($tot) $pset['fees'] = OwnerFields::show($tot, 'money') . ' total' . ($sch && $sch < $tot ? ' (' . OwnerFields::show($sch, 'money') . ' after scholarship)' : '');
                }
                if ($pset) DB::table('organisation_courses')->where('id', $p->id)->update($pset + ['updated_at' => now()]);
            }

            // logo, cover and photos: copied from the private upload into the CRM's public media folders
            $m = (array) ($changes['media'] ?? []);
            $org = DB::table('organisations')->where('id', $r->organisation_id)->first();
            $orgSet = [];
            foreach (['logo' => 'logo_url', 'cover' => 'cover_image_url'] as $k => $col) {
                if (empty($m[$k]) || $r->campus_id) continue;
                $total++;
                if (empty($pick['media'][$k]) || !($url = self::publish($m[$k], self::mediaDir((int) $org->organisation_type_id), $k))) { $skipped++; continue; }
                $orgSet[$col] = $url;
                $applied['media'][$k] = [$org->{$col}, $url];
            }
            if ($orgSet) DB::table('organisations')->where('id', $r->organisation_id)->update($orgSet + ['updated_at' => now()]);
            $mediaCampus = $r->campus_id ?: '';
            $next = (int) DB::table('organisation_media')->where('organisation_id', $r->organisation_id)->where('campus_id', $mediaCampus)->max('sort_order');
            foreach ((array) ($m['photos'] ?? []) as $i => $ph) {
                $total++;
                if (empty($pick['media']['photos'][$i]) || !($url = self::publish($ph['path'] ?? null, $r->campus_id ? 'media/campuses/gallery' : 'media/institutes/gallery', 'owner'))) { $skipped++; continue; }
                $caption = array_key_exists($i, (array) ($values['media']['captions'] ?? [])) ? (trim((string) $values['media']['captions'][$i]) ?: null) : ($ph['caption'] ?? null);
                DB::table('organisation_media')->insert(['organisation_id' => $r->organisation_id, 'campus_id' => $mediaCampus, 'type' => 'photo', 'file_path' => $url,
                    'caption' => $caption, 'sort_order' => ++$next, 'created_at' => now(), 'updated_at' => now()]);
                $applied['media']['photos'][] = $url;
            }
            foreach ((array) ($m['remove'] ?? []) as $mid) {
                $total++;
                $row = DB::table('organisation_media')->where('id', (int) $mid)->where('organisation_id', $r->organisation_id)
                    ->where(fn ($q) => $r->campus_id ? $q->where('campus_id', $r->campus_id) : $q->whereNull('campus_id')->orWhere('campus_id', ''))->first();
                if (!$row || empty($pick['media']['remove'][$mid])) { $skipped++; continue; }
                DB::table('organisation_media')->where('id', $row->id)->delete();
                if ($row->file_path && !str_starts_with($row->file_path, 'http') && is_file(public_path($row->file_path))) @unlink(public_path($row->file_path));
                $applied['media']['removed'][] = $row->file_path;
            }

            $status = !$applied ? 'rejected' : ($skipped ? 'partly' : 'approved');
            $r->update(['status' => $status, 'applied' => $applied ?: null, 'note' => $note, 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
        });

        $r->refresh();
        $n = $total - $skipped;
        $claim = $r->claim;
        if ($claim) {
            self::mail($claim, 'Your changes to ' . self::target($r) . ' on Enrollzy',
                ($r->status === 'approved' ? "Your changes to " . self::target($r) . " are approved and live on Enrollzy."
                    : ($r->status === 'partly' ? "We have applied $n of the " . $total . " changes you sent for " . self::target($r) . "."
                    : "We could not apply the changes you sent for " . self::target($r) . "."))
                . ($note ? "\n\nNote from our team: $note" : '') . ($r->other_changes ? "\n\nYour other notes are with our team; we will update those details by hand where we can." : '')
                . "\n\nSee your listing here:\n" . self::site('/user/businesses/' . $claim->id) . "\n\nIt can take up to an hour for every page to show the new details.");
        }
        return ['applied' => $n, 'skipped' => $skipped, 'status' => $r->status];
    }

    public static function rejectChange(ListingChangeRequest $r, string $note, int $adminId): void
    {
        $r->update(['status' => 'rejected', 'note' => $note, 'reviewed_by' => $adminId, 'reviewed_at' => now()]);
        if ($r->claim) self::mail($r->claim, 'Your changes to ' . self::target($r) . ' on Enrollzy',
            "We could not apply the changes you sent for " . self::target($r) . ":\n\n$note\n\nYou can correct them and send again here:\n" . self::site('/user/businesses/' . $r->claim_id));
    }

    /** email the owner after staff decide on their reply to a review */
    public static function replyDecided(\App\Models\ListingReviewReply $r, bool $approved): void
    {
        if (!$r->claim) return;
        $where = trim((string) $r->organisation?->name) . ($r->campus_id ? ', ' . (trim((string) ($r->campus?->campus_name ?: $r->campus?->city)) ?: 'campus') : '');
        self::mail($r->claim, 'Your reply to a review of ' . $where,
            ($approved ? "Your reply to a review of $where is now live on Enrollzy, under the review."
                : "We could not publish your reply to a review of $where:\n\n" . $r->note . "\n\nYou can change it and send it again.")
            . ($r->review_excerpt ? "\n\nThe review: \"" . $r->review_excerpt . '"' : '')
            . "\n\n" . self::site('/user/businesses/' . $r->claim_id . ($r->campus_id && !$r->claim->campus_id ? '?campus=' . $r->campus_id : '') . '#cl-reviews'));
    }

    // ------------------------------------------------------------------ helpers

    /** the public media folder for an organisation type's logo / cover (as on the organisation form) */
    private static function mediaDir(int $type): string
    {
        return match ($type) { 3 => 'media/institutes', 4 => 'media/schools', default => 'media/universities' };
    }

    /** copy a private upload into public/<dir> and return its path for the website, or null when the file is missing */
    private static function publish(?string $private, string $dir, string $tag): ?string
    {
        $src = \App\Support\Experts\Docs::absolute($private);
        if (!$src) return null;
        $ext = strtolower(pathinfo($src, PATHINFO_EXTENSION)) ?: 'jpg';
        if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'], true)) return null;
        if (!is_dir(public_path($dir))) @mkdir(public_path($dir), 0755, true);
        $name = time() . '_' . $tag . '_' . \Illuminate\Support\Str::random(8) . '.' . $ext;
        if (!@copy($src, public_path($dir . '/' . $name))) return null;
        \App\Support\Experts\Docs::delete($private);
        return $dir . '/' . $name;
    }

    /** the organisation or campus a request is for */
    public static function target(ListingChangeRequest $r): string
    {
        $o = trim((string) $r->organisation?->name);
        return $r->campus_id ? $o . ', ' . (trim((string) ($r->campus?->campus_name ?: $r->campus?->city)) ?: 'campus') : $o;
    }

    /** a value as the column wants it: long texts become HTML paragraphs, times HH:MM:00, empty NOT NULL columns 0 / '' */
    private static function store(string $table, string $col, $v, string $kind)
    {
        if ($v !== null && $kind === 'long') {
            $paras = preg_split("/\n\s*\n/", trim((string) $v));
            $v = implode('', array_map(fn ($p) => '<p>' . nl2br(e(trim($p)), false) . '</p>', array_filter($paras, fn ($p) => trim($p) !== '')));
        }
        if ($v !== null && $kind === 'time') $v .= ':00';
        if ($v === null && !self::nullable($table, $col)) $v = in_array($kind, ['bool', 'int', 'money', 'year'], true) ? 0 : '';
        return $v;
    }

    private static function nullable(string $table, string $col): bool
    {
        static $cols = [];
        $cols[$table] ??= collect(DB::select('SHOW COLUMNS FROM `' . $table . '`'))->mapWithKeys(fn ($c) => [$c->Field => $c->Null === 'YES'])->all();
        return $cols[$table][$col] ?? true;
    }

    private static function site(string $path): string
    {
        return rtrim((string) config('cns.frontend_url', 'https://enrollzy.com'), '/') . $path;
    }

    /** email the owner: the official address and the account's own email */
    private static function mail(ListingClaim $c, string $subject, string $body): void
    {
        $to = array_values(array_unique(array_filter([mb_strtolower((string) $c->official_email), mb_strtolower((string) $c->user?->email)],
            fn ($e) => filter_var($e, FILTER_VALIDATE_EMAIL))));
        if (!$to) return;
        $hi = 'Dear ' . (trim((string) $c->claimant_name) ?: 'Sir / Madam') . ",\n\n";
        app()->terminating(fn () => rescue(fn () => Mail::raw($hi . $body . "\n\n- Team Enrollzy", fn ($m) => $m->to($to)->subject($subject)), null, false));
    }
}
