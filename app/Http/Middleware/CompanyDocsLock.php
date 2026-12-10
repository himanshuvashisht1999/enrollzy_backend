<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;

/**
 * 6 Dec 2026 (owner): Company Documents open only for the admin and super admin accounts, and only after an OTP sent to the
 * owner's mobile (CompanyDocumentLockController). A permission given to any other role does not open it.
 * The OTP unlocks the documents for 30 minutes in this browser session.
 */
class CompanyDocsLock
{
    public const ROLES = ['admin', 'superadmin'];
    public const SESSION_KEY = 'company_docs_unlocked_until';

    public static function allowed($user): bool
    {
        return $user && method_exists($user, 'hasAnyRole') && $user->hasAnyRole(self::ROLES);
    }

    public static function unlocked(): bool
    {
        return (int) session(self::SESSION_KEY, 0) > now()->timestamp;
    }

    public function handle(Request $request, Closure $next)
    {
        abort_unless(self::allowed($request->user()), 403, 'Company Documents can be opened only from an admin or super admin account.');
        if (!self::unlocked()) {
            if ($request->isMethod('get') && !$request->expectsJson()) session(['company_docs_intended' => $request->fullUrl()]);
            return redirect()->route('admin.company-documents.lock')
                ->with('lock_note', session()->has(self::SESSION_KEY) ? 'The 30 minutes are over: verify again to continue.' : null);
        }
        return $next($request);
    }
}
