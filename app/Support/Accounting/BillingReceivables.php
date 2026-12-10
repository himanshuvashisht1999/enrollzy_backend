<?php

namespace App\Support\Accounting;

use Illuminate\Support\Collection;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Route;

/**
 * Unpaid Billing-module invoices (29 Nov 2026). Customer invoices are made in Billing, not in Accounting > Sales Invoices,
 * so the Customer Ageing report and the dashboard receivables read them from here as well.
 * Balance = invoice total minus the Billing payments (TDS deductions included) dated up to $asOf.
 */
class BillingReceivables
{
    /** @return Collection<int, array{key:string,id:int,number:string,name:string,issue_date:string,due_date:string,total:float,paid:float,balance:float,url:?string}> */
    public static function open(?string $asOf = null): Collection
    {
        $asOf = $asOf ?: now()->toDateString();
        if (!\Illuminate\Support\Facades\Schema::hasTable('billing_invoices')) {
            return collect();
        }
        $invoices = DB::table('billing_invoices')->whereNull('deleted_at')
            ->whereNotIn('status', ['draft', 'cancelled'])
            ->where('issue_date', '<=', $asOf)->get();
        if ($invoices->isEmpty()) {
            return collect();
        }
        $paid = DB::table('billing_payments')->whereIn('invoice_id', $invoices->pluck('id'))->where('payment_date', '<=', $asOf)
            ->groupBy('invoice_id')->selectRaw('invoice_id, SUM(amount) s')->pluck('s', 'invoice_id');
        $orgs = DB::table('organisations')->whereIn('id', $invoices->pluck('organisation_id')->filter()->unique())->get(['id', 'name', 'registered_entity_name'])->keyBy('id');
        $clients = DB::table('billing_clients')->whereIn('id', $invoices->pluck('billing_client_id')->filter()->unique())->pluck('name', 'id');
        $canLink = Route::has('admin.billing.invoices.show');

        return $invoices->map(function ($inv) use ($paid, $orgs, $clients, $canLink) {
            $isOrg = $inv->client_type === 'organisation' && $inv->organisation_id;
            $name = $isOrg
                ? (trim((string) ($orgs[$inv->organisation_id]->registered_entity_name ?? '')) ?: ($orgs[$inv->organisation_id]->name ?? "Institution #{$inv->organisation_id}"))
                : ($clients[$inv->billing_client_id] ?? "Billing client #{$inv->billing_client_id}");
            $p = round((float) ($paid[$inv->id] ?? 0), 2);
            return [
                'key' => $isOrg ? 'org' . $inv->organisation_id : 'cl' . $inv->billing_client_id,
                'id' => (int) $inv->id,
                'number' => $inv->invoice_number,
                'name' => $name,
                'issue_date' => substr((string) $inv->issue_date, 0, 10),
                'due_date' => substr((string) $inv->due_date, 0, 10),
                'total' => round((float) $inv->total_amount, 2),
                'paid' => $p,
                'balance' => round((float) $inv->total_amount - $p, 2),
                'url' => $canLink ? route('admin.billing.invoices.show', $inv->id) : null,
            ];
        })->filter(fn ($r) => $r['balance'] > 0.004)->values();
    }
}
