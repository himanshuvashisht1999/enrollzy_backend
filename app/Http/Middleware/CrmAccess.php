<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Gate;
use Symfony\Component\HttpFoundation\Response;

/**
 * Permission check for CRM pages that had none (29 Nov 2026 security audit: 375 of 1,391 CRM addresses only checked
 * that someone was logged in, so any staff login, e.g. a tele-caller, could open or change them by typing the address).
 *
 * Each route name (exact, or a prefix ending in ".") needs ANY ONE of the listed permissions: the same permission the
 * sidebar uses to show that module. Admin / superadmin pass through Gate::before. Permission names that no role has
 * (e.g. languages-browse) mean "admins only", exactly like the menu today.
 * Route names not listed here are untouched: they already have their own check, or are meant for every staff member
 * (dashboard, attendance punch in / out, form helpers).
 */
class CrmAccess
{
    // (pages that already accepted department-browse keep it, so nobody loses access)
    private const ORGS = ['organisations-browse', 'organisations-edit', 'organisation-courses-browse', 'faculties-browse'];

    /** route name or prefix => any of these permissions */
    private const MAP = [
        // website content
        'admin.about_us.' => ['about-us-browse'],
        'admin.contact-us.' => ['contact-us-browse'],
        'admin.settings.' => ['settings-browse'],
        'admin.seo_defaults.' => ['seo-defaults-browse'],
        'admin.seo_homepage.' => ['seo-homepage-browse'],
        'admin.seo_organization.' => ['seo-organization-browse'],
        'admin.hero-sliders.' => ['hero-sliders-browse', 'department-browse'],
        'admin.institute-marquees.' => ['institute-marquees-browse', 'department-browse'],
        'admin.school-marquees.' => ['school-marquees-browse', 'department-browse'],
        'admin.mega-menu.' => ['mega-menu-browse', 'department-browse'],
        'admin.filtered-pages.' => ['pages-browse', 'seo-pages-browse', 'homepage-sections-browse'],
        'admin.languages.' => ['languages-browse'],
        'admin.sports.' => ['sports-browse'],
        'admin.scholarships.' => ['scholarships-browse', 'department-browse'],
        'blogs.' => ['blogs-browse'],
        'faqs.' => ['faqs-browse'],
        'testimonials.' => ['testimonials-browse'],
        'admin.alumni.' => ['alumni-browse'],
        'alumni.' => ['alumni-browse'],
        'admin.community-questions.toggle-verify' => ['community-questions-browse'],
        'admin.community-replies.toggle-active' => ['community-questions-browse', 'department-browse'],
        'admin.academic-classes.' => ['campus-types-browse'],

        // academics: organisations, campuses, departments, courses, faculty (the "Academics" menu)
        'admin.academic-directory.' => self::ORGS,
        'admin.organisations.' => self::ORGS,
        'organisations.' => self::ORGS,
        'admin.organisation-awards.' => self::ORGS,
        'admin.organisation-sports.' => self::ORGS,
        'admin.organisation-sub-types.' => ['organisation-types-browse', 'organisations-edit'],
        'admin.organisation-fields.' => ['organisations-edit'],
        'admin.ai-organisations.' => ['organisations-edit', 'organisations-add'],
        'admin.departments.' => [...self::ORGS, 'department-browse'],
        'admin.organisation-courses.' => self::ORGS,
        'organisation-courses.' => self::ORGS,
        'admin.courses.' => ['courses-browse', 'organisation-courses-browse', 'organisations-edit'],
        'courses.' => ['courses-browse', 'organisation-courses-browse', 'organisations-edit'],
        'admin.faculties.' => self::ORGS,
        'admin.faculty-designations.' => ['faculty-designations-browse', 'organisations-edit'],
        'admin.faculty-types.' => ['faculty-types-browse', 'organisations-edit'],

        // experts & mentors
        'experts.' => ['experts-browse'],
        'experts.commission.' => ['commission-browse', 'experts-browse'],
        'admin.slots.' => ['experts-browse'],
        'admin.mentor.profiles.' => ['mentor-profiles-browse'],
        'admin.mentor.verifications.' => ['mentor-verifications-browse'],
        'admin.mentor.languages.' => ['mentor-languages-browse'],
        'admin.mentor.degrees.' => ['mentor-degrees-browse'],
        'admin.mentor.industries.' => ['mentor-industries-browse'],
        'admin.mentor.mentee_levels.' => ['mentor-mentee-levels-browse'],
        'admin.mentor.commissions.' => ['mentor-commissions-browse', 'commission-browse'],

        // digital cards: admins only (owner, 29 Nov 2026); no role has this permission, Gate::before lets admin / superadmin in
        'admin.digital-cards.' => ['digital-cards-manage'],

        // billing
        'admin.billing.invoices.pdf' => ['billing-invoices-browse'],

        // customers / leads (calling team keeps access through its own permissions)
        'admin.customer-categories.' => ['customer-category-browse'],
        'admin.quick-add-category' => ['customer-category-browse', 'customer-browse', 'calling-module-browse'],
        'admin.quick-add-interest' => ['interested-ins-browse', 'customer-browse', 'calling-module-browse'],
        'admin.quick-add-session' => ['customer-sessions-browse', 'customer-browse', 'calling-module-browse'],
        'admin.customers.main.get-sub-categories' => ['customer-browse', 'customer-category-browse', 'calling-module-browse', 'lead-assign-browse'],
        'admin.calling.lead-flags' => ['calling-module-browse', 'calling-dashboard-browse', 'customer-browse', 'lead-hub-browse'],
        'admin.calling.report.' => ['calling-module-browse', 'calling-dashboard-browse', 'lead-hub-browse'], // 2 Dec 2026: calls report (role checked in the controller)
        'admin.calling.escalations.' => ['calling-module-browse', 'calling-dashboard-browse', 'customer-browse', 'lead-hub-browse'], // 2 Dec 2026: escalation threads
        'admin.calling-app.' => ['calling-module-browse', 'calling-dashboard-browse', 'lead-hub-browse'],
        'admin.mobile.' => ['calling-module-browse', 'calling-dashboard-browse', 'lead-hub-browse'], // 29 Nov 2026: Calling App phone screens // 29 Nov 2026: Calling App (settings / others' phones: admins, checked in the controller)
        'admin.consultants.' => ['consultant-browse'],
        'admin.consultant-categories.' => ['consultant-category-browse'],
        'admin.consultant-settings.' => ['consultant-setting-browse'],

        // HR
        'admin.hr.attendance.' => ['attandance-browse'],
        'admin.hr.advance.' => ['advancepay-browse'],
        'admin.hr.banks.' => ['staff-browse'],
        'admin.hr.staff-types.' => ['staff-browse'],
        'admin.hr.change-staff-role' => ['staff-edit', 'roles-browse'],
        'admin.hr.leave-policies.' => ['leaves-setting-browse'],
        'admin.hr.leave-settings.' => ['leaves-setting-browse'],
        'admin.hr.payroll.' => ['payroll-browse'],
        'admin.hr.whatsapp_template.' => ['whatsapp-browse'],
        'admin.hr.projects.index.' => ['project-browse'],
        'admin.hr.projects.clients.' => ['project-browse'],
        'admin.hr.projects.comments.' => ['task-browse', 'project-browse'],
        'admin.hr.projects.get-data' => ['task-browse', 'project-browse'],
    ];

    public function handle(Request $request, Closure $next): Response
    {
        $name = (string) optional($request->route())->getName();
        $needed = $name !== '' ? self::needed($name) : null;
        if ($needed !== null) {
            $user = $request->user('admin') ?? $request->user();
            if (!$user || !Gate::forUser($user)->any($needed)) {
                $msg = 'You do not have permission for this page. Please ask an admin to add it to your role.';
                if ($request->expectsJson() || $request->ajax()) {
                    return response()->json(['status' => 0, 'message' => $msg], 403);
                }
                abort(403, $msg);
            }
        }
        return $next($request);
    }

    /** The longest matching entry (exact name first, then the longest prefix). */
    public static function needed(string $name): ?array
    {
        if (isset(self::MAP[$name])) return self::MAP[$name];
        $best = null; $len = 0;
        foreach (self::MAP as $key => $perms) {
            if (str_ends_with($key, '.') && str_starts_with($name, $key) && strlen($key) > $len) {
                $best = $perms; $len = strlen($key);
            }
        }
        return $best;
    }
}
