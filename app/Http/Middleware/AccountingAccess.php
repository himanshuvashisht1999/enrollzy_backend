<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpFoundation\Response;

/**
 * Permission gate for every Accounting & Finance address (admin.accounting.*), 24 Nov 2026.
 * Before this, any CRM login (tele-callers too) could read the books and post journals.
 * - Each address needs one of its accounting-* permissions (HR > Roles). Admin / superadmin pass through Gate::before.
 * - "Save and post" / "Pay now" on a create form also need the post / pay permission.
 * - An address not listed here is refused, so a new route can't be left open by mistake.
 */
class AccountingAccess
{
    private const PREFIX = 'admin.accounting.';

    /** Resource name in the route => permission word. */
    private const RESOURCES = [
        'chart_of_accounts' => 'chart-of-accounts',
        'parties' => 'parties',
        'vendor_types' => 'parties', // 29 Nov 2026: Vendor Types master uses the Parties permissions
        'invoices' => 'invoices',
        'bills' => 'bills',
        'expenses' => 'expenses',
        'funding' => 'funding',
        'banking' => 'banking',
        'journals' => 'journals',
    ];

    /** Resource action => permission suffixes (any of). */
    private const ACTIONS = [
        'index' => ['browse'],
        'show' => ['read', 'browse'],
        'create' => ['add'],
        'store' => ['add'],
        'edit' => ['edit'],
        'update' => ['edit'],
        'destroy' => ['delete'],
    ];

    /** Other addresses => any of these permissions (without "accounting-"). */
    private const OTHER = [
        'dashboard' => ['dashboard-browse', 'dashboard-view', 'dashboard-read'],
        'chart_of_accounts.index' => ['chart-of-accounts-browse', 'coa-browse'],
        'invoices.post' => ['invoices-post'],
        'invoices.record_payment' => ['invoices-receive-payment'],
        'invoices.print' => ['invoices-read', 'invoices-browse'],
        'bills.post' => ['bills-post'],
        'bills.record_payment' => ['bills-make-payment'],
        'expenses.submit' => ['expenses-submit', 'expenses-add'],
        'expenses.approve' => ['expenses-approve'],
        'expenses.reject' => ['expenses-approve'],
        'expenses.pay' => ['expenses-post'],
        'expenses.receipt' => ['expenses-read', 'expenses-browse'],
        'funding.post' => ['funding-post'],
        'banking.transfer' => ['banking-transfer'],
        'journals.reverse' => ['journals-reverse'],
        'reports.index' => ['reports-browse', 'reports-read'],
        'reports.trial_balance' => ['trial-balance-browse'],
        'reports.profit_loss' => ['profit-loss-browse'],
        'reports.balance_sheet' => ['balance-sheet-browse'],
        'reports.general_ledger' => ['general-ledger-browse'],
        'reports.customer_ageing' => ['customer-ageing-browse'],
        'reports.vendor_ageing' => ['vendor-ageing-browse'],
        'reports.gst_report' => ['gst-report-browse'],
        'reports.tds_report' => ['tds-report-browse'],
        // 24 Nov 2026 (Phase 3)
        'invoices.cancel' => ['invoices-delete'],
        'bills.cancel' => ['bills-delete'],
        'expenses.cancel' => ['expenses-delete'],
        'funding.cancel' => ['funding-delete'],
        'journals.approve' => ['journals-post'],
        // no such permissions exist, so only admin / superadmin (Gate::before) can open these
        'settings.edit' => ['settings-manage'],
        'settings.update' => ['settings-manage'],
        'recalculate' => ['settings-manage'],
        // 28 Nov 2026 (Phase 4)
        'reports.day_book' => ['general-ledger-browse'],
        'reports.party_statement' => ['general-ledger-browse', 'parties-read'],
        'reports.cash_flow' => ['profit-loss-browse', 'balance-sheet-browse'],
        'founder_payouts.index' => ['funding-browse'],
        'founder_payouts.create' => ['funding-post'],
        'founder_payouts.store' => ['funding-post'],
        'founder_payouts.cancel' => ['funding-delete'],
        'founder_payouts.register' => ['funding-browse'],
        'founder_payouts.register_save' => ['settings-manage'],
        'opening_balances.index' => ['settings-manage'],
        'opening_balances.store' => ['settings-manage'],
        'opening_balances.cancel' => ['settings-manage'],
        'links.sync' => ['settings-manage'],
        'bills.debit_note' => ['bills-post'],
        'invoices.credit_note' => ['invoices-post'],
    ];

    /** A create form that posts straight away needs the post / pay permission as well. */
    private const POST_NOW = [
        'invoices.store' => ['save_and_post' => ['invoices-post']],
        'bills.store' => ['save_and_post' => ['bills-post']],
        'funding.store' => ['save_and_post' => ['funding-post']],
        'expenses.store' => ['pay_now' => ['expenses-post'], 'submit' => ['expenses-submit', 'expenses-add']],
    ];

    public function handle(Request $request, Closure $next): Response
    {
        // 24 Nov 2026 (Phase 3): only CRM staff logins (admin guard). A website account with admin rights used to get in
        // too, and its actions were recorded as admin #1 in the audit trail.
        $user = \Illuminate\Support\Facades\Auth::guard('admin')->user();
        $name = (string) optional($request->route())->getName();
        if (!$user) {
            return $this->deny($request, 'Accounting & Finance needs your CRM staff login. Please sign in with your staff account.');
        }
        if (!str_starts_with($name, self::PREFIX)) {
            return $this->deny($request);
        }
        $key = substr($name, strlen(self::PREFIX));

        $needed = self::OTHER[$key] ?? null;
        if ($needed === null && str_contains($key, '.')) {
            [$resource, $action] = explode('.', $key, 2);
            if (isset(self::RESOURCES[$resource], self::ACTIONS[$action])) {
                $needed = array_map(fn ($a) => self::RESOURCES[$resource] . '-' . $a, self::ACTIONS[$action]);
            }
        }
        if ($needed === null || !$this->any($user, $needed)) {
            return $this->deny($request);
        }

        $extra = self::POST_NOW[$key][(string) $request->input('action')] ?? null;
        if ($extra !== null && !$this->any($user, $extra)) {
            return $this->deny($request, 'You can save this as a draft, but posting it needs the matching permission. Please ask an admin.');
        }

        return $next($request);
    }

    private function any($user, array $perms): bool
    {
        return Gate::forUser($user)->any(array_map(fn ($p) => 'accounting-' . $p, $perms));
    }

    private function deny(Request $request, ?string $msg = null): Response
    {
        $msg = $msg ?: 'You do not have permission for this part of Accounting & Finance. Please ask an admin to add it to your role.';
        if ($request->expectsJson() || $request->ajax()) {
            return response()->json(['status' => 0, 'message' => $msg], 403);
        }
        abort(403, $msg);
    }
}
