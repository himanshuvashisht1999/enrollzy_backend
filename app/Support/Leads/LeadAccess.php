<?php

namespace App\Support\Leads;

use App\Models\Admin;
use Illuminate\Support\Collection;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Schema;

/**
 * Who may see and get which leads (28 Nov 2026, Lead Hub; plan LEAD_HUB_PLAN_2026_11_28.md).
 *
 * Every student is in one pool (users.lead_pool_id; empty = "Existing students"): existing, website enquiries, website sign-ups,
 * Meta ads, Google ads, surveys, WhatsApp, other. CRM > Lead Hub > Lead access ticks which staff have which pools.
 *  - admin / superadmin: every pool;
 *  - staff with nothing ticked: Existing students only, i.e. exactly what they had before the Lead Hub;
 *  - leads of a pool can be given (assign, reassign, bulk, automatic) only to staff who have that pool.
 * Before the Lead Hub SQL is imported every check lets everything through (old behaviour).
 */
final class LeadAccess
{
    private static ?Collection $pools = null;
    private static array $allowed = [];

    public static function ready(): bool
    {
        return (bool) rescue(fn () => Cache::remember('leadhub-ready:v1', 300,
            fn () => Schema::hasTable('lead_pools') && Schema::hasColumn('users', 'lead_pool_id') ? 1 : 0), 0, false);
    }

    /** id => pool row (slug, name, description, assign_mode, is_active, sort). */
    public static function pools(): Collection
    {
        if (self::$pools === null) {
            self::$pools = self::ready() ? DB::table('lead_pools')->orderBy('sort')->get()->keyBy('id') : collect();
        }
        return self::$pools;
    }

    public static function existingId(): int
    {
        return (int) (self::pools()->firstWhere('slug', 'existing')->id ?? 1);
    }

    public static function poolName(?int $poolId): string
    {
        $poolId = $poolId ?: self::existingId();
        return self::pools()->get($poolId)->name ?? 'Existing students';
    }

    public static function isTop($admin): bool
    {
        if (!$admin) return false;
        if (!empty($admin->is_admin)) return true;
        return method_exists($admin, 'hasRole') && ($admin->hasRole('admin') || $admin->hasRole('superadmin'));
    }

    /** Pool ids this staff member may see; null = all of them. */
    public static function allowedPoolIds($admin): ?array
    {
        if (!self::ready() || !$admin) return null;
        if (self::isTop($admin)) return null;
        return self::$allowed[$admin->id] ??= (function () use ($admin) {
            $ids = DB::table('lead_pool_staff')->where('admin_id', $admin->id)->pluck('lead_pool_id')->map(fn ($v) => (int) $v)->all();
            return $ids ?: [self::existingId()];
        })();
    }

    /** Pools this staff member may see, for dropdowns. */
    public static function poolsFor($admin): Collection
    {
        $ids = self::allowedPoolIds($admin);
        return self::pools()->filter(fn ($p) => $ids === null || in_array((int) $p->id, $ids, true));
    }

    /** Limit a users / customers query to the pools of $admin (default: who is signed in). */
    public static function scope($query, $admin = null, string $column = 'users.lead_pool_id')
    {
        $ids = self::allowedPoolIds($admin ?? auth()->user());
        if ($ids === null) return $query;
        return self::wherePools($query, $ids, $column);
    }

    /** Only students of these pools (the existing pool also covers students with no pool set). */
    public static function wherePools($query, array $ids, string $column = 'users.lead_pool_id')
    {
        $existing = in_array(self::existingId(), $ids, true);
        return $query->where(function ($q) use ($ids, $existing, $column) {
            $q->whereIn($column, $ids ?: [0]);
            if ($existing) $q->orWhereNull($column);
        });
    }

    /** May $admin open this student? */
    public static function canSee($admin, int $customerId): bool
    {
        $ids = self::allowedPoolIds($admin);
        if ($ids === null) return true;
        return self::wherePools(DB::table('users')->where('id', $customerId), $ids)->exists();
    }

    /** Of these students, the ones $staffId may NOT be given (their pool is not ticked for that staff member). */
    public static function notAllowedFor(int $staffId, array $customerIds): array
    {
        $staff = Admin::find($staffId);
        $ids = self::allowedPoolIds($staff);
        if ($ids === null || !$customerIds) return [];
        $ok = self::wherePools(DB::table('users')->whereIn('id', $customerIds), $ids)->pluck('id')->map(fn ($v) => (int) $v)->all();
        return array_values(array_diff(array_map('intval', $customerIds), $ok));
    }

    /** "Name has no access to Website enquiries leads" for a refusal message. */
    public static function refusal(int $staffId, array $customerIds): string
    {
        $pool = DB::table('users')->whereIn('id', $customerIds)->value('lead_pool_id');
        $name = Admin::find($staffId)->name ?? 'This staff member';
        return $name . ' has no access to "' . self::poolName($pool ? (int) $pool : null) . '" leads. Give access in Lead Hub > Lead access first.';
    }
}
