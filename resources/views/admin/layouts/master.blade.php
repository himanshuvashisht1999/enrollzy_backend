<!DOCTYPE html>
<html lang="{{ str_replace('_', '-', app()->getLocale()) }}">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>@yield('title', 'Admin Panel') | {{ config('app.name') }}</title>

    <link rel="stylesheet" href="{{ asset('css/bootstrap.min.css') }}">
    <link rel="stylesheet" href="{{ asset('css/all.min.css') }}">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/toastr.js/latest/toastr.min.css">
    @if(isset($site_settings) && !empty($site_settings->favicon))
        <link rel="icon" href="{{ asset($site_settings->favicon) }}">
        <link rel="shortcut icon" href="{{ asset($site_settings->favicon) }}">
    @endif
    <style>
        :root {
            --sidebar-width: 270px;
            --admin-theme: #1a222b;
            --admin-dark: #12181f;
            --admin-hover: #252f3a;
            --admin-accent: #f39c12;
            /* Neutral Gold Accent */
            --sidebar-text: rgba(255, 255, 255, 0.7);
        }

        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background-color: #f8f9fa;
            overflow-x: hidden;
        }

        #sidebar {
            width: var(--sidebar-width);
            height: 100vh;
            position: fixed;
            left: 0;
            top: 0;
            background-color: var(--admin-theme);
            color: #fff;
            transition: margin-left 0.3s cubic-bezier(0.4, 0, 0.2, 1), transform 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            z-index: 1040;
            overflow-y: auto;
            border-right: 1px solid rgba(255, 255, 255, 0.05);
        }

        /* Sidebar collapsed state (Desktop) */
        html.sidebar-collapsed #sidebar,
        body.sidebar-collapsed #sidebar {
            margin-left: calc(-1 * var(--sidebar-width));
        }

        /* Sidebar Scrollbar */
        #sidebar::-webkit-scrollbar {
            width: 4px;
        }

        #sidebar::-webkit-scrollbar-track {
            background: var(--admin-dark);
        }

        #sidebar::-webkit-scrollbar-thumb {
            background: #3e4b5b;
            border-radius: 10px;
        }

        #sidebar .sidebar-header {
            padding: 20px;
            text-align: center;
            background-color: var(--admin-dark);
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
        }

        .sidebar-heading {
            padding: 12px 20px 4px !important;
            margin-top: 2px !important;
            opacity: 0.4;
            font-size: 9px !important;
            letter-spacing: 1.2px;
            text-transform: uppercase;
            color: #fff;
        }

        #sidebar .nav-link {
            color: var(--sidebar-text);
            padding: 10px 20px;
            border-radius: 0;
            margin-bottom: 0;
            font-weight: 500;
            transition: all 0.2s ease;
            font-size: 0.92rem;
            display: flex;
            align-items: center;
            border-left: 3px solid transparent;
        }

        #sidebar .nav-link:hover {
            color: #fff;
            background-color: var(--admin-hover);
            text-decoration: none;
        }

        #sidebar .nav-link.active {
            color: #fff;
            background-color: var(--admin-dark);
            border-left: 3px solid var(--admin-accent);
        }

        #sidebar .nav-link i:first-child {
            margin-right: 12px;
            width: 20px;
            text-align: center;
            opacity: 0.8;
        }

        #sidebar .menu-arrow {
            margin-left: auto;
            transition: transform 0.3s;
            font-size: 0.75rem;
        }

        #sidebar .nav-link:not(.collapsed) .menu-arrow {
            transform: rotate(180deg);
        }

        #sidebar .sub-link {
            padding: 7px 20px 7px 52px;
            font-size: 0.85rem;
            color: var(--sidebar-text);
            background-color: rgba(0, 0, 0, 0.1);
        }

        #sidebar .sub-link:hover {
            color: #fff;
            background-color: rgba(255, 255, 255, 0.05);
        }

        #sidebar .sub-link.active {
            color: var(--admin-accent);
            font-weight: 600;
            background-color: rgba(0, 0, 0, 0.2);
        }

        #content {
            margin-left: var(--sidebar-width);
            padding: 20px;
            transition: margin-left 0.3s cubic-bezier(0.4, 0, 0.2, 1);
            min-height: 100vh;
        }

        html.sidebar-collapsed #content,
        body.sidebar-collapsed #content {
            margin-left: 0 !important;
        }

        .admin-navbar {
            background-color: #fff;
            box-shadow: 0 2px 4px rgba(0, 0, 0, 0.05);
            padding: 10px 20px;
            margin-bottom: 20px;
            border-radius: 8px;
        }

        .sidebar-toggle-btn {
            background-color: #f8f9fa;
            color: #334155;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            width: 38px;
            height: 38px;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            cursor: pointer;
            transition: all 0.2s ease;
            box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
            outline: none !important;
        }

        .sidebar-toggle-btn:hover {
            background-color: #e2e8f0;
            color: #0f172a;
            border-color: #cbd5e1;
            transform: scale(1.03);
        }

        .sidebar-toggle-btn:active {
            transform: scale(0.97);
        }

        .sidebar-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.5);
            z-index: 1030;
            opacity: 0;
            transition: opacity 0.3s ease;
        }

        @media (max-width: 991.98px) {
            #sidebar {
                margin-left: calc(-1 * var(--sidebar-width));
            }
            #content {
                margin-left: 0 !important;
            }
            body.sidebar-mobile-open #sidebar {
                margin-left: 0 !important;
            }
            body.sidebar-mobile-open .sidebar-overlay {
                display: block;
                opacity: 1;
            }
        }

        .card {
            border: none;
            box-shadow: 0 4px 6px rgba(0, 0, 0, 0.04);
            border-radius: 10px;
        }

        /* Fix Select2 dropdown z-index behind Bootstrap modals */
        .select2-container--open {
            z-index: 9999999 !important;
        }
    </style>
    <script>
        (function() {
            try {
                if (window.innerWidth >= 992 && localStorage.getItem('sidebar_collapsed') === 'true') {
                    document.documentElement.classList.add('sidebar-collapsed');
                }
            } catch(e) {}
        })();
    </script>
    <link href="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/css/select2.min.css" rel="stylesheet" />
    @stack('css')
</head>

<body>
    @php
        $user = Auth::guard('admin')->user() ?? Auth::guard('web')->user() ?? Auth::guard('expert')->user() ?? Auth::guard('alumni')->user();
        $isExpert = Auth::guard('expert')->check();
        $isAlumni = Auth::guard('alumni')->check();
        $isAdmin = Auth::guard('admin')->check() || (Auth::guard('web')->check() && $user && ($user->is_admin ?? false));
    @endphp

    <!-- Sidebar -->
    <nav id="sidebar">
        <div class="sidebar-header py-3 text-center">
            @if($site_settings->logo ?? false)
                <img src="{{ asset($site_settings->logo) }}" alt="Logo" style="max-height: 40px; max-width: 80%;">
            @else
                <h4 class="mb-0 text-white">
                    <span>{{ explode(' ', $site_settings->site_name ?? 'Admin Panel')[0] }}</span>
                    {{ implode(' ', array_slice(explode(' ', $site_settings->site_name ?? 'Admin Panel'), 1)) }}
                </h4>
            @endif
        </div>
        <ul class="nav flex-column mt-2 px-2">
            {{-- Dashboard --}}
            <li class="nav-item">
                @php
                    $dashRoute = 'admin.dashboard';
                    if ($isExpert && \Illuminate\Support\Facades\Route::has('expert.dashboard')) {
                        $dashRoute = 'expert.dashboard';
                    } elseif ($isAlumni && \Illuminate\Support\Facades\Route::has('alumni.dashboard')) {
                        $dashRoute = 'alumni.dashboard';
                    }
                @endphp
                <a class="nav-link {{ request()->routeIs($dashRoute) ? 'active' : '' }}"
                    href="{{ \Illuminate\Support\Facades\Route::has($dashRoute) ? route($dashRoute) : url('/admin/dashboard') }}">
                    <i class="fas fa-tachometer-alt"></i> Dashboard
                </a>
            </li>

            {{-- 6 Dec 2026: Company Documents (official use only) --}}
            @if(\Illuminate\Support\Facades\Route::has('admin.company-documents.index') && $user && $user->can('company-documents-browse'))
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.company-documents.*') ? 'active' : '' }}" href="{{ route('admin.company-documents.index') }}">
                    <i class="fas fa-folder-open text-primary"></i> Company Documents
                </a>
            </li>
            @endif
            {{-- 5 Dec 2026: each employee's own Gmail inside the CRM --}}
            @if(\Illuminate\Support\Facades\Route::has('admin.mail.index') && $user && !$isExpert && !$isAlumni)
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.mail.*') ? 'active' : '' }}" href="{{ route('admin.mail.index') }}">
                    <i class="fas fa-envelope text-danger"></i> Mail
                </a>
            </li>
            @if($user->can('mailboxes-admin'))
            <li class="nav-item">
                <a class="nav-link {{ request()->routeIs('admin.mailboxes.*') ? 'active' : '' }}" href="{{ route('admin.mailboxes.index') }}">
                    <i class="fas fa-inbox text-warning"></i> Staff Mailboxes
                </a>
            </li>
            @endif
            @endif

            @if($isAdmin)
                <div class="sidebar-heading px-3 text-uppercase fw-bold">Core Management</div>

                {{-- Digital Cards: admins only (29 Nov 2026) --}}
                @if($user && $user->can('digital-cards-manage'))
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.digital-cards.*') ? 'active' : '' }}"
                        href="{{ route('admin.digital-cards.index') }}">
                        <i class="fas fa-id-card text-warning"></i> Digital Cards
                    </a>
                </li>
                @endif

                {{-- Academics Group --}}
                
<!-- wrapped parent #academicsMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['faculties-browse', 'faculty-designations-browse', 'faculty-types-browse', 'organisations-browse', 'organisation-courses-browse', 'exams-browse', 'dynamic-exams-browse', 'exm-exams-browse', 'cns-counsellings-browse', 'quality-browse', 'courses-browse', 'scholarships-browse', 'noteworthy-categories-browse', 'noteworthy-mentions-browse', 'trending-skills-browse', 'program-levels-browse', 'program-types-browse', 'stream-offereds-browse', 'disciplines-browse', 'specializations-browse', 'organisation-types-browse', 'accreditation-approvals-browse', 'campus-types-browse', 'facilities-browse', 'sports-browse', 'exam-stages-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/faculties*', 'admin/faculty-designations*', 'admin/faculty-types*', 'admin/academic-directory*', 'admin/organisation-fields*', 'admin/organisations*', 'admin/online-delivery-partners*', 'admin/agreements*', 'admin/listing-claims*', 'admin/listing-changes*', 'admin/listing-replies*', 'admin/exams*', 'admin/dynamic-exams*', 'admin/exam-module*', 'admin/counselling*', 'admin/quality*', 'admin/organisation-courses*', 'admin/courses*', 'admin/scholarships*', 'admin/experts*', 'admin/alumni*', 'admin/noteworthy*', 'admin/program-levels*', 'admin/program-types*', 'admin/stream-offereds*', 'admin/disciplines*', 'admin/specializations*', 'admin/organisation-types*', 'admin/accreditation-approvals*', 'admin/campus-types*', 'admin/campus_type_new*', 'admin/academic-classes*', 'admin/sports*', 'admin/facilities*', 'admin/exam-stages*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#academicsMenu" role="button"
                        aria-expanded="{{ request()->is('admin/faculties*', 'admin/faculty-designations*', 'admin/faculty-types*', 'admin/academic-directory*', 'admin/organisation-fields*', 'admin/organisations*', 'admin/online-delivery-partners*', 'admin/agreements*', 'admin/listing-claims*', 'admin/listing-changes*', 'admin/listing-replies*', 'admin/exams*', 'admin/dynamic-exams*', 'admin/exam-module*', 'admin/counselling*', 'admin/quality*', 'admin/organisation-courses*', 'admin/courses*', 'admin/scholarships*', 'admin/experts*', 'admin/alumni*', 'admin/noteworthy*', 'admin/program-levels*', 'admin/program-types*', 'admin/stream-offereds*', 'admin/disciplines*', 'admin/specializations*', 'admin/organisation-types*', 'admin/accreditation-approvals*', 'admin/campus-types*', 'admin/campus_type_new*', 'admin/academic-classes*', 'admin/sports*', 'admin/facilities*', 'admin/exam-stages*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-graduation-cap"></i> Academics</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/faculties*', 'admin/faculty-designations*', 'admin/faculty-types*', 'admin/academic-directory*', 'admin/organisation-fields*', 'admin/organisations*', 'admin/online-delivery-partners*', 'admin/agreements*', 'admin/listing-claims*', 'admin/listing-changes*', 'admin/listing-replies*', 'admin/exams*', 'admin/dynamic-exams*', 'admin/exam-module*', 'admin/counselling*', 'admin/quality*', 'admin/organisation-courses*', 'admin/courses*', 'admin/scholarships*', 'admin/noteworthy*', 'admin/program-levels*', 'admin/program-types*', 'admin/stream-offereds*', 'admin/disciplines*', 'admin/specializations*', 'admin/organisation-types*', 'admin/accreditation-approvals*', 'admin/campus-types*', 'admin/campus_type_new*', 'admin/academic-classes*', 'admin/sports*', 'admin/facilities*', 'admin/exam-stages*') ? 'show' : '' }}"
                        id="academicsMenu">
                        <ul class="nav flex-column ps-3">
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.academic-directory.*') ? 'active' : '' }}"
                                    href="{{ route('admin.academic-directory.index') }}">Directory & Reports</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.organisations.*') || request()->routeIs('admin.organisation-courses.*') ? 'active' : '' }}"
                                    href="{{ route('admin.organisations.index') }}">Organisations</a></li>
                            @if($user->can('organisations-edit'))<li><a class="nav-link sub-link {{ request()->routeIs('admin.online-delivery-partners.*') ? 'active' : '' }}"
                                    href="{{ route('admin.online-delivery-partners.index') }}">Online Delivery Partners</a></li>@endif {{-- 3 Dec 2026 --}}
                            @if(\Illuminate\Support\Facades\Route::has('admin.agreements.index') && $user->can('organisation-agreements-browse'))<li><a class="nav-link sub-link {{ request()->routeIs('admin.agreements.*') ? 'active' : '' }}"
                                    href="{{ route('admin.agreements.index') }}"><i class="fas fa-file-signature me-1"></i> Agreements &amp; MOUs</a></li>@endif {{-- 4 Dec 2026: official use only --}}
@php $claimsOpen = rescue(fn () => \Illuminate\Support\Facades\DB::table('listing_claims')->where('status', 'pending')->count(), 0, false); $ownerChangesOpen = rescue(fn () => \Illuminate\Support\Facades\DB::table('listing_change_requests')->where('status', 'pending')->count(), 0, false); @endphp
                            <li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('listing-claims.*') ? 'active' : '' }}"
                                    href="{{ route('listing-claims.index') }}">Listing Claims @if($claimsOpen)<span class="badge rounded-pill bg-warning text-dark">{{ $claimsOpen }}</span>@endif</a></li>
                            <li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('listing-changes.*') ? 'active' : '' }}"
                                    href="{{ route('listing-changes.index') }}">Owner Change Requests @if($ownerChangesOpen)<span class="badge rounded-pill bg-warning text-dark">{{ $ownerChangesOpen }}</span>@endif</a></li>
@php $ownerRepliesOpen = rescue(fn () => \Illuminate\Support\Facades\DB::table('listing_review_replies')->where('status', 'pending')->count(), 0, false); @endphp
                            <li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('listing-replies.*') ? 'active' : '' }}"
                                    href="{{ route('listing-replies.index') }}">Owner Review Replies @if($ownerRepliesOpen)<span class="badge rounded-pill bg-warning text-dark">{{ $ownerRepliesOpen }}</span>@endif</a></li>
                            @if(\Illuminate\Support\Facades\Route::has('listing-invites.index'))@can('organisations-edit')
                            <li><a class="nav-link sub-link {{ request()->routeIs('listing-invites.*') ? 'active' : '' }}"
                                    href="{{ route('listing-invites.index') }}">Listing Emails</a></li>
                            @endcan @endif
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.faculties.*') ? 'active' : '' }}"
                                    href="{{ route('admin.faculties.index') }}">Faculty Master</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.organisation-fields.*') ? 'active' : '' }}"
                                    href="{{ route('admin.organisation-fields.index') }}">Organisation Fields</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.ai-organisations.update') ? 'active' : '' }}"
                                    href="{{ route('admin.ai-organisations.update') }}">Update by Gemini / Claude</a></li>
                            {{-- old "Exams List" and "Dynamic Exams" retired 10 Nov 2026: exams live in the Exam Module --}}

@if($user && method_exists($user, 'can') && $user->can('exm-exams-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.exam-module.*') ? 'active' : '' }}"
                                    href="{{ route('admin.exam-module.exams.index') }}">Exam Module</a></li>
@endif

@if($user && method_exists($user, 'can') && $user->can('cns-counsellings-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.counselling.*') ? 'active' : '' }}"
                                    href="{{ route('admin.counselling.counsellings.index') }}">Counselling</a></li>
@endif
@if($user && method_exists($user, 'can') && $user->can('quality-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.quality.*') ? 'active' : '' }}"
                                    href="{{ route('admin.quality.dashboard') }}">Rankings & Accreditation</a></li>
@endif

                            <!-- wrapped courses -->
@if($user && method_exists($user, 'can') && $user->can('courses-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.courses.*') ? 'active' : '' }}"
                                    href="{{ route('admin.courses.index') }}">Course Master</a></li>
@endif

                            <!-- wrapped scholarships -->
@if($user && method_exists($user, 'can') && $user->can('scholarships-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.scholarships.*') ? 'active' : '' }}"
                                    href="{{ route('admin.scholarships.index') }}">Scholarships</a></li>
@endif



                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Masters</div>

@if(!$user || !method_exists($user, 'can') || $user->can('faculty-designations-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.faculty-designations.*') ? 'active' : '' }}"
                                    href="{{ route('admin.faculty-designations.index') }}">Faculty Designation</a></li>
@endif

@if(!$user || !method_exists($user, 'can') || $user->can('faculty-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.faculty-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.faculty-types.index') }}">Faculty Type</a></li>
@endif

@if($user && method_exists($user, 'can') && $user->can('course-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.course-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.course-types.index') }}">Course Type</a></li>
@endif


@if($user && method_exists($user, 'can') && $user->can('exam-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.exam-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.exam-categories.index') }}">Exam Category</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('noteworthy-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.noteworthy-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.noteworthy-categories.index') }}">Noteworthy Categories</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('noteworthy-mentions-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.noteworthy-mentions.*') ? 'active' : '' }}"
                                    href="{{ route('admin.noteworthy-mentions.index') }}">Noteworthy Mentions</a></li>
@endif

                            <!-- wrapped trending-skills -->
@if($user && method_exists($user, 'can') && $user->can('trending-skills-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.trending-skills.*') ? 'active' : '' }}"
                                    href="{{ route('admin.trending-skills.index') }}">Trending Skills</a></li>
@endif

                            <!-- wrapped program-levels -->
@if($user && method_exists($user, 'can') && $user->can('program-levels-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.program-levels.*') ? 'active' : '' }}"
                                    href="{{ route('admin.program-levels.index') }}">Program Level</a></li>
@endif

                            <!-- wrapped program-types -->
@if($user && method_exists($user, 'can') && $user->can('program-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.program-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.program-types.index') }}">Program Mode</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('stream-offereds-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.stream-offereds.*') ? 'active' : '' }}"
                                    href="{{ route('admin.stream-offereds.index') }}">Stream Offered</a></li>
@endif

                            <!-- wrapped disciplines -->
@if($user && method_exists($user, 'can') && $user->can('disciplines-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.disciplines.*') ? 'active' : '' }}"
                                    href="{{ route('admin.disciplines.index') }}">Discipline</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('specializations-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.specializations.*') ? 'active' : '' }}"
                                    href="{{ route('admin.specializations.index') }}">Specialization</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('organisation-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.organisation-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.organisation-types.index') }}">Organisation Type</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('quality-masters-manage'))
<li><a class="nav-link sub-link {{ request()->is('admin/quality/masters/accreditation-bodies*') ? 'active' : '' }}"
                                    href="{{ route('admin.quality.masters.index', 'accreditation-bodies') }}">Accreditation</a></li>
@endif

                            <!-- wrapped campus-types -->
@if($user && method_exists($user, 'can') && $user->can('campus-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.campus-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.campus-types.index') }}">Location Type</a></li>
@endif

                            <!-- wrapped campus-types -->
@if($user && method_exists($user, 'can') && $user->can('campus-types-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.campus_type_new.*') ? 'active' : '' }}"
                                    href="{{ route('admin.campus_type_new.index') }}">School Type</a></li>
@endif

<li><a class="nav-link sub-link {{ request()->routeIs('admin.academic-classes.*') ? 'active' : '' }}"
                                    href="{{ route('admin.academic-classes.index') }}">Classes Master</a></li>

@if($user && method_exists($user, 'can') && $user->can('coaching-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.coaching-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.coaching-categories.index') }}">Coaching Category</a></li>
@endif
@if($user && method_exists($user, 'can') && $user->can('organisations-edit'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.ownership-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.ownership-types.index') }}">Ownership Types</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('facilities-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.facilities.*') ? 'active' : '' }}"
                                    href="{{ route('admin.facilities.index') }}">Facilities</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('sports-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.sports.*') ? 'active' : '' }}"
                                    href="{{ route('admin.sports.index') }}">Sports</a></li>
@endif

                            <!-- wrapped languages -->
@if($user && method_exists($user, 'can') && $user->can('languages-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.languages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.languages.index') }}">Languages</a></li>
@endif

                            {{-- old "Exam Stages" retired 10 Nov 2026 (Exam Module stages are set per exam) --}}

                            <!-- wrapped caste-categories -->
@if($user && method_exists($user, 'can') && $user->can('caste-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.caste-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.caste-categories.index') }}">Caste Categories</a></li>
@endif

                        </ul>
                    </div>
                </li>
@endif


                {{-- Career Roadmap Management --}}
                
<!-- wrapped parent #careerRoadmapMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['career-roadmap-categories-browse', 'career-roadmap-stages-browse', 'career-roadmap-sub-modules-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/career-roadmap*', 'admin/careers*', 'admin/career-categories*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#careerRoadmapMenu" role="button"
                        aria-expanded="{{ request()->is('admin/career-roadmap*', 'admin/careers*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-map-signs me-2"></i>Career Roadmap</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/career-roadmap*', 'admin/careers*') ? 'show' : '' }}" id="careerRoadmapMenu">
                        <ul class="nav flex-column ps-3">
                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('career-roadmap-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.career-roadmap-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.career-roadmap-categories.index') }}">Stages</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('career-roadmap-stages-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.career-roadmap-stages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.career-roadmap-stages.index') }}">Classes</a></li>
@endif

                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('career-roadmap-sub-modules-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.career-roadmap-sub-modules.*') ? 'active' : '' }}"
                                    href="{{ route('admin.career-roadmap-sub-modules.index') }}">Roadmaps &amp; items</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('admin.careers.*') ? 'active' : '' }}"
                                    href="{{ route('admin.careers.index') }}">Careers</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('admin.career-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.career-categories.index') }}">Career categories</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('admin.career-roadmap-page.*') ? 'active' : '' }}"
                                    href="{{ route('admin.career-roadmap-page.edit') }}">Page texts &amp; FAQs</a></li>
@endif

                        </ul>
                    </div>
                </li>
@endif


                {{-- FAQ Management --}}
                
<!-- wrapped parent #faqMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['faqs-browse', 'categories-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/faq-*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#faqMenu" role="button"
                        aria-expanded="{{ request()->is('admin/faq-*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-question-circle me-2"></i>FAQ Management</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/faq-*') ? 'show' : '' }}" id="faqMenu">
                        <ul class="nav flex-column ps-3">
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.faq-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.faq-categories.index') }}">Categories</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.faq-items.*') ? 'active' : '' }}"
                                    href="{{ route('admin.faq-items.index') }}">FAQs</a></li>
                        </ul>
                    </div>
                </li>
@endif


                {{-- Expert Management --}}
                
<!-- wrapped parent #expertMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['experts-browse', 'expert-categories-browse', 'commission-browse']))
<li class="nav-item">
                        <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/experts*', 'admin/expert-applications*', 'admin/expertise-areas*', 'admin/expert-profile-changes*', 'admin/commission*') || (request()->routeIs('leads.index') && request()->type == 'Expert') ? 'active' : 'collapsed' }}"
                            data-bs-toggle="collapse" href="#expertMenu" role="button"
                            aria-expanded="{{ request()->is('admin/experts*', 'admin/expert-applications*', 'admin/expertise-areas*', 'admin/expert-profile-changes*', 'admin/commission*') || request()->is('admin/slots*') || (request()->routeIs('leads.index') && request()->type == 'Expert') ? 'true' : 'false' }}">
                            <span><i class="fas fa-user-tie me-2"></i>Expert Management</span>
                            <i class="fas fa-chevron-down small menu-arrow"></i>
                        </a>
                        <div class="collapse {{ request()->is('admin/experts*', 'admin/expert-applications*', 'admin/expertise-areas*', 'admin/expert-profile-changes*', 'admin/commission*') || request()->is('admin/slots*') || (request()->routeIs('leads.index') && request()->type == 'Expert') ? 'show' : '' }}"
                            id="expertMenu">
                            <ul class="nav flex-column ps-3">
                                <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('experts-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('experts.*') ? 'active' : '' }}"
                                        href="{{ route('experts.index') }}">Experts List</a></li>
@php $expertAppsOpen = rescue(fn () => \App\Models\ExpertApplication::whereIn('status', ['pending', 'under_review'])->count(), 0, false); @endphp
<li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('expert-applications.*') ? 'active' : '' }}"
                                        href="{{ route('expert-applications.index') }}">Applications @if($expertAppsOpen)<span class="badge rounded-pill bg-warning text-dark">{{ $expertAppsOpen }}</span>@endif</a></li>
@php $expertChangesOpen = rescue(fn () => \App\Models\ExpertProfileChange::where('status', 'pending')->count()
    + \App\Models\ExpertDocument::whereNotNull('expert_id')->where('status', 'pending')->count(), 0, false); /* profile edits + new documents to check */ @endphp
<li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('expert-profile-changes.*') ? 'active' : '' }}"
                                        href="{{ route('expert-profile-changes.index') }}">Profile Changes @if($expertChangesOpen)<span class="badge rounded-pill bg-warning text-dark">{{ $expertChangesOpen }}</span>@endif</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('expertise-areas.*') ? 'active' : '' }}"
                                        href="{{ route('expertise-areas.index') }}">Expertise Areas</a></li>
@endif

                                <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('expert-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('expert-categories.*') ? 'active' : '' }}"
                                        href="{{ route('expert-categories.index') }}">Categories</a></li>
@endif

                                <!-- wrapped experts -->
@if($user && method_exists($user, 'can') && $user->can('experts-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.slots.*') ? 'active' : '' }}"
                                        href="{{ route('admin.slots.index') }}">Manage Slots</a></li>
@endif

                                <!-- wrapped experts -->
@if($user && method_exists($user, 'can') && $user->can('experts-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.bookings.index') ? 'active' : '' }}"
                                        href="{{ route('admin.bookings.index') }}">Bookings</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('admin.expert-payouts.*') ? 'active' : '' }}"
                                        href="{{ route('admin.expert-payouts.index') }}">Payouts</a></li>
@endif

                                <!-- commission on expert bookings (was a separate item under System) -->
@if($user && method_exists($user, 'can') && $user->can('commission-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.commission.*') ? 'active' : '' }}"
                                        href="{{ route('admin.commission.index') }}">Commission Rules</a></li>
@endif


                            </ul>
                        </div>
                    </li>
@endif


                {{-- Alumni Management --}}
                
<!-- wrapped parent #alumniMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['alumni-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/alumni*') || (request()->routeIs('leads.index') && request()->type == 'Alumni') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#alumniMenu" role="button"
                        aria-expanded="{{ request()->is('admin/alumni*') || (request()->routeIs('leads.index') && request()->type == 'Alumni') ? 'true' : 'false' }}">
                        <span><i class="fas fa-user-friends me-2"></i>Alumni Management</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/alumni*') || (request()->routeIs('leads.index') && request()->type == 'Alumni') ? 'show' : '' }}"
                        id="alumniMenu">
                        <ul class="nav flex-column ps-3">
                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('alumni-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.alumni.*') ? 'active' : '' }}"
                                    href="{{ route('admin.alumni.index') }}">Alumni List</a></li>
@endif

                            <li><a class="nav-link sub-link {{ request()->routeIs('leads.index') && request()->type == 'Alumni' ? 'active' : '' }}"
                                    href="{{ route('leads.index', ['type' => 'Alumni']) }}">Alumni Leads</a></li>
                        </ul>
                    </div>
                </li>
@endif


                {{-- Mentor Management --}}
                
<!-- wrapped parent #mentorMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['mentor-profiles-browse', 'mentor-verifications-browse', 'mentor-languages-browse', 'mentor-degrees-browse', 'mentor-industries-browse', 'mentor-commissions-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/mentor*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#mentorMenu" role="button"
                        aria-expanded="{{ request()->is('admin/mentor*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-chalkboard-teacher me-2"></i>Mentor Management</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/mentor*') ? 'show' : '' }}" id="mentorMenu">
                        <ul class="nav flex-column ps-3">
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Mentors</div>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.profiles.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.profiles.index') }}">All Mentors</a></li>
                            <li><a class="nav-link sub-link d-flex justify-content-between align-items-center {{ request()->routeIs('admin.mentor.verifications.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.verifications.index') }}">
                                    Pending Verifications
                                    @php
                                        $pendingCount = \App\Models\MentorVerification::where('gov_id_status', 'pending')
                                            ->orWhere('linkedin_status', 'pending')
                                            ->orWhere('background_check_status', 'pending')
                                            ->orWhere('degree_status', 'pending')->count();
                                    @endphp
                                    @if($pendingCount > 0)
                                        <span class="badge bg-danger rounded-pill">{{ $pendingCount }}</span>
                                    @endif
                                </a></li>

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Masters</div>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.languages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.languages.index') }}">Mentor Languages</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.degrees.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.degrees.index') }}">Mentor Degrees</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.industries.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.industries.index') }}">Mentor Industries</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.mentee_levels.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.mentee_levels.index') }}">Mentor Mentee Levels</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mentor.commissions.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mentor.commissions.index') }}">General Commission</a></li>
                        </ul>
                    </div>
                </li>
@endif


                {{-- Student Management --}}
                <!-- <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/students*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#studentMenu" role="button"
                        aria-expanded="{{ request()->is('admin/students*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-user-graduate me-2"></i>Student Management</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/students*') ? 'show' : '' }}" id="studentMenu">
                        <ul class="nav flex-column ps-3">
                            <li><a class="nav-link sub-link {{ request()->routeIs('students.index') ? 'active' : '' }}"
                                    href="{{ route('students.index') }}">Students List</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('students.create') ? 'active' : '' }}"
                                    href="{{ route('students.create') }}">Add Student</a></li>
                        </ul>
                    </div>
                </li>  -->

                {{-- Community Group --}}
                
<!-- wrapped parent #communityMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['community-categories-browse', 'community-questions-browse', 'community-replies-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/community*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#communityMenu" role="button"
                        aria-expanded="{{ request()->is('admin/community*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-users me-2"></i> Community</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/community*') ? 'show' : '' }}" id="communityMenu">
                        <ul class="nav flex-column ps-3">
                            <!-- wrapped sublink missing -->
@if($user && method_exists($user, 'can') && $user->can('community-categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.community-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.community-categories.index') }}">Categories</a></li>
@endif

                            <!-- wrapped sublink missing -->
@php $kzWaiting = \App\Support\Community\CommunityNotify::waiting(); @endphp {{-- Ask Enrollzy posts waiting for the team --}}
@if($user && method_exists($user, 'can') && $user->can('community-questions-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.community-questions.*') ? 'active' : '' }}"
                                    href="{{ route('admin.community-questions.index', $kzWaiting['questions'] ? ['status' => 'pending'] : []) }}">Questions @if($kzWaiting['questions'])<span class="badge bg-warning text-dark ms-1" title="Waiting for review">{{ $kzWaiting['questions'] }}</span>@endif</a></li>
@endif

                            <!-- wrapped community-replies -->
@if($user && method_exists($user, 'can') && $user->can('community-replies-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.community-replies.*') ? 'active' : '' }}"
                                    href="{{ route('admin.community-replies.index', $kzWaiting['replies'] ? ['status' => 'pending'] : []) }}">Answers @if($kzWaiting['replies'])<span class="badge bg-warning text-dark ms-1" title="Waiting for review">{{ $kzWaiting['replies'] }}</span>@endif</a></li>
@endif
@if($user && method_exists($user, 'can') && $user->can('community-questions-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.community-reports.*') ? 'active' : '' }}"
                                    href="{{ route('admin.community-reports.index') }}">Reports @if($kzWaiting['reports'])<span class="badge bg-danger ms-1" title="Reported posts to review">{{ $kzWaiting['reports'] }}</span>@endif</a></li>
<li><a class="nav-link sub-link {{ request()->routeIs('admin.community-rules.*') ? 'active' : '' }}"
                                    href="{{ route('admin.community-rules.edit') }}">Rules</a></li>
@endif

                        </ul>
                    </div>
                </li>
@endif


                {{-- Human Resource Group --}}
                
<!-- wrapped parent #hrMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['leaves-browse', 'leaves-setting-browse', 'holiday-browse', 'department-browse', 'designation-browse', 'staff-browse', 'roles-browse', 'attandance-browse', 'advancepay-browse', 'payroll-browse', 'payout-browse', 'project-browse', 'milestone-browse', 'task-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/hr*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#hrMenu" role="button"
                        aria-expanded="{{ request()->is('admin/hr*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-users-cog me-2"></i>Human Resource</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/hr*') ? 'show' : '' }}" id="hrMenu">
                        <ul class="nav flex-column ps-3">
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Leaves Module
                            </div>
                            <!-- wrapped leaves -->
@if($user && method_exists($user, 'can') && $user->can('leaves-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.leaves.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.leaves.index') }}">Applied Leaves</a></li>
@endif

                            <!-- wrapped leaves-setting -->
@if($user && method_exists($user, 'can') && $user->can('leaves-setting-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.leave-settings.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.leave-settings.index') }}">Leave Settings</a></li>
@endif

                            <!-- wrapped leaves-setting -->
@if($user && method_exists($user, 'can') && $user->can('leaves-setting-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.leave-policies.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.leave-policies.index') }}">Leave Policies</a></li>
@endif

                            <!-- wrapped holiday -->
@if($user && method_exists($user, 'can') && $user->can('holiday-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.holidays.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.holidays.index') }}">Holidays</a></li>
@endif


                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Staff Module
                            </div>
                            <!-- wrapped department -->
@if($user && method_exists($user, 'can') && $user->can('department-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.departments.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.departments.index') }}">Departments</a></li>
@endif

                            <!-- wrapped designation -->
@if($user && method_exists($user, 'can') && $user->can('designation-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.designations.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.designations.index') }}">Designations</a></li>
@endif

                            <!-- wrapped staff -->
@if($user && method_exists($user, 'can') && $user->can('staff-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.staff-types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.staff-types.index') }}">Staff Types</a></li>
@endif

                            <!-- wrapped staff -->
@if($user && method_exists($user, 'can') && $user->can('staff-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.staff.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.staff.index') }}">Staff Members</a></li>
@endif

                            <!-- wrapped roles -->
@if($user && method_exists($user, 'can') && $user->can('roles-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.roles.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.roles.index') }}">Roles & Permissions</a></li>
@endif
@if($user && method_exists($user, 'can') && $user->can('role-assign-rules-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.role-assign-rules.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.role-assign-rules.index') }}">Role Assign Rules</a></li>
@endif

                            <!-- wrapped staff -->
@if($user && method_exists($user, 'can') && $user->can('staff-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.banks.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.banks.index') }}">Bank Accounts</a></li>
@endif


                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Salary Module
                            </div>
                            <!-- wrapped attandance -->
@if($user && method_exists($user, 'can') && $user->can('attandance-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.attendance.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.attendance.index') }}">Attendance</a></li>
@endif

                            <!-- wrapped advancepay -->
@if($user && method_exists($user, 'can') && $user->can('advancepay-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.advance.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.advance.index') }}">Advance Pay</a></li>
@endif

                            <!-- wrapped payroll -->
@if($user && method_exists($user, 'can') && $user->can('payroll-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.payroll.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.payroll.index') }}">Generate PayRoll</a></li>
@endif

                            <!-- wrapped payout -->
@if($user && method_exists($user, 'can') && $user->can('payout-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.payout.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.payout.index') }}">View Payout</a></li>
@endif


                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Communication
                            </div>
                            <!-- wrapped whatsapp -->
@if($user && method_exists($user, 'can') && $user->can('whatsapp-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.whatsapp_template.index') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.whatsapp_template.index') }}">Whatsapp Templates</a></li>
@endif

                            <!-- wrapped whatsapp -->
@if($user && method_exists($user, 'can') && $user->can('whatsapp-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.whatsapp_template.report') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.whatsapp_template.report') }}">Whatsapp Report</a></li>
@endif


                            {{--
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Project & Tasks
                            </div>
                            <!-- wrapped project -->
@if($user && method_exists($user, 'can') && $user->can('project-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.lead-sources.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.lead-sources.index') }}">Lead Source</a></li>
@endif

                            <!-- wrapped project -->
@if($user && method_exists($user, 'can') && $user->can('project-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.clients.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.clients.index') }}">Project Users</a></li>
@endif

                            <!-- wrapped project -->
@if($user && method_exists($user, 'can') && $user->can('project-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.project-categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.project-categories.index') }}">Project Category</a>
                            </li>
@endif

                            <!-- wrapped project -->
@if($user && method_exists($user, 'can') && $user->can('project-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.index.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.index.index') }}">Project List</a></li>
@endif

                            <!-- wrapped milestone -->
@if($user && method_exists($user, 'can') && $user->can('milestone-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.milestones.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.milestones.index') }}">All Milestones</a></li>
@endif

                            <!-- wrapped task -->
@if($user && method_exists($user, 'can') && $user->can('task-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.hr.projects.tasks.*') ? 'active' : '' }}"
                                    href="{{ route('admin.hr.projects.tasks.index') }}">Tasks Board</a></li>
@endif
                            --}}


                        </ul>
                    </div>
                </li>
@endif

                {{-- Work Management Group (Decoupled Enterprise System) --}}
                @if(($user && method_exists($user, 'canAny') && $user->canAny(['work-management-browse', 'work-management-dashboard-browse', 'work-management-my-work-browse', 'work-management-team-work-browse', 'work-management-calendar-browse', 'work-management-projects-browse', 'work-management-milestones-browse', 'work-management-tasks-browse', 'work-management-teams-browse', 'work-management-partners-browse', 'work-management-meetings-browse', 'work-management-reports-browse', 'work-management-categories-browse', 'work-management-types-browse'])) || $isAdmin)
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/work-management*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#workManagementMenu" role="button"
                        aria-expanded="{{ request()->is('admin/work-management*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-briefcase me-2 text-warning"></i>Work Management</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/work-management*') ? 'show' : '' }}" id="workManagementMenu">
                        <ul class="nav flex-column ps-3">
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Dashboards</div>
                            @if(($user && $user->canAny(['work-management-dashboard-browse', 'work-management-browse'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.dashboard.overview') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.dashboard.overview') }}"><i class="fas fa-tachometer-alt me-1 text-primary"></i> Work Overview</a></li>
                            @endif
                            @if($user) {{-- own work: every staff login --}}
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.dashboard.my_work') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.dashboard.my_work') }}"><i class="fas fa-user-check me-1 text-info"></i> My Work Hub</a></li>
                            @endif
                            @if(($user && $user->canAny(['work-management-team-work-browse', 'work-management-browse'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.dashboard.team_work') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.dashboard.team_work') }}"><i class="fas fa-users-cog me-1 text-success"></i> Team Workloads</a></li>
                            @endif
                            @if($user) {{-- own work: every staff login --}}
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.dashboard.calendar') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.dashboard.calendar') }}"><i class="fas fa-calendar-alt me-1 text-warning"></i> Work Calendar</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Work Execution</div>
                            @if(($user && $user->can('work-management-projects-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.projects.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.projects.index') }}"><i class="fas fa-folder-open me-1 text-primary"></i> Projects</a></li>
                            @endif
                            @if(($user && $user->can('work-management-milestones-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.milestones.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.milestones.index') }}"><i class="fas fa-flag-checkered me-1 text-info"></i> Milestones</a></li>
                            @endif
                            @if($user) {{-- own tasks: every staff login, filtered per person --}}
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.tasks.index') || request()->routeIs('admin.work_management.tasks.show') || request()->routeIs('admin.work_management.tasks.create') || request()->routeIs('admin.work_management.tasks.edit') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.tasks.index') }}"><i class="fas fa-tasks me-1 text-warning"></i> Tasks & Subtasks</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.tasks.kanban') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.tasks.kanban') }}"><i class="fas fa-columns me-1 text-success"></i> Task Board</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Organization & Collaboration</div>
                            @if(($user && $user->can('work-management-teams-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.teams.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.teams.index') }}"><i class="fas fa-sitemap me-1 text-primary"></i> Internal Teams</a></li>
                            @endif
                            @if(($user && $user->can('work-management-partners-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.partners.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.partners.index') }}"><i class="fas fa-handshake me-1 text-info"></i> External Partners</a></li>
                            @endif
                            @if(($user && $user->can('work-management-meetings-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.meetings.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.meetings.index') }}"><i class="fas fa-video me-1 text-danger"></i> Meetings & Syncs</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Analytics</div>
                            @if(($user && $user->can('work-management-reports-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.reports.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.reports.index') }}"><i class="fas fa-chart-line me-1 text-primary"></i> Work Reports</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Master Configurations</div>
                            @if(($user && $user->can('work-management-categories-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.categories.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.categories.index') }}"><i class="fas fa-tags me-1 text-primary"></i> Project Categories</a></li>
                            @endif
                            @if(($user && $user->can('work-management-types-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.work_management.types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.work_management.types.index') }}"><i class="fas fa-layer-group me-1 text-info"></i> Project Types</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
                @endif

                {{-- Accounting & Finance Group (Double-Entry General Ledger System) --}}
                @if(($user && method_exists($user, 'canAny') && $user->canAny(['accounting-dashboard-browse', 'accounting-dashboard-view', 'accounting-coa-browse', 'accounting-chart-of-accounts-browse', 'accounting-parties-browse', 'accounting-invoices-browse', 'accounting-bills-browse', 'accounting-expenses-browse', 'accounting-funding-browse', 'accounting-banking-browse', 'accounting-journals-browse', 'accounting-reports-browse', 'accounting-reports-trial-balance', 'accounting-trial-balance-browse', 'accounting-profit-loss-browse', 'accounting-balance-sheet-browse', 'accounting-general-ledger-browse', 'accounting-customer-ageing-browse', 'accounting-vendor-ageing-browse', 'accounting-gst-report-browse', 'accounting-tds-report-browse', 'billing-invoices-browse', 'billing-payments-browse', 'billing-clients-browse', 'billing-services-browse'])))
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/accounting*', 'admin/billing*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#accountingFinanceMenu" role="button"
                        aria-expanded="{{ request()->is('admin/accounting*', 'admin/billing*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-coins me-2 text-warning"></i>Accounting & Finance</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/accounting*', 'admin/billing*') ? 'show' : '' }}" id="accountingFinanceMenu">
                        <ul class="nav flex-column ps-3">
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Overview</div>
                            @if(($user && $user->canAny(['accounting-dashboard-browse', 'accounting-dashboard-view'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.dashboard') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.dashboard') }}"><i class="fas fa-chart-pie me-1 text-primary"></i> Accounting Dashboard</a></li>
                            @endif
                            {{-- 28 Nov 2026 (Phase 4): admins only (Gate::before) --}}
                            @if($user && $user->can('accounting-settings-manage'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.opening_balances.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.opening_balances.index') }}"><i class="fas fa-flag-checkered text-success me-1"></i> Opening Balances</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.settings.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.settings.edit') }}"><i class="fas fa-cog text-secondary me-1"></i> Accounting Settings</a></li>
                            @endif

                            {{-- 29 Nov 2026: the Billing module lives here (it was also a separate "Billing Module" menu); customer invoices are made in Billing --}}
                            @if($user && $user->canAny(['billing-invoices-browse', 'billing-payments-browse', 'billing-clients-browse', 'billing-services-browse', 'home-services-browse']))
                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Billing (Customer Invoices)</div>
                            @endif
                            @if($user && $user->can('billing-invoices-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.billing.invoices.*') ? 'active' : '' }}"
                                    href="{{ route('admin.billing.invoices.index') }}"><i class="fas fa-file-invoice text-primary me-1"></i> Invoices</a></li>
                            @endif
                            @if($user && $user->can('billing-payments-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.billing.payments.*') ? 'active' : '' }}"
                                    href="{{ route('admin.billing.payments.index') }}"><i class="fas fa-money-bill-wave text-success me-1"></i> Payments Received</a></li>
                            @endif
                            @if($user && $user->canAny(['billing-clients-browse', 'billing-invoices-browse']))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.billing.clients.*') ? 'active' : '' }}"
                                    href="{{ route('admin.billing.clients.index') }}"><i class="fas fa-user-friends text-info me-1"></i> Clients</a></li>
                            @endif
                            @if($user && $user->can('billing-invoices-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.billing.organisations.*') ? 'active' : '' }}"
                                    href="{{ route('admin.billing.organisations.index') }}"><i class="fas fa-university text-warning me-1"></i> Organisation Billing</a></li>
                            @endif
                            @if($user && $user->canAny(['billing-services-browse', 'home-services-browse']))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.billing.services.*') ? 'active' : '' }}"
                                    href="{{ route('admin.billing.services.index') }}"><i class="fas fa-concierge-bell text-secondary me-1"></i> Services</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Ledger & Master</div>
                            @if(($user && $user->canAny(['accounting-chart-of-accounts-browse', 'accounting-coa-browse'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.chart_of_accounts.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.chart_of_accounts.index') }}"><i class="fas fa-sitemap me-1 text-info"></i> Chart of Accounts</a></li>
                            @endif
                            @if(($user && $user->can('accounting-parties-browse')))
                            @php $onVendors = request()->routeIs('admin.accounting.parties.*') && (request('type') === 'vendor' || request('return') === 'vendors'); @endphp
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.parties.*') && !$onVendors ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.parties.index') }}"><i class="fas fa-address-book me-1 text-success"></i> Parties Directory</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Receivables & Payables</div>
                            {{-- 29 Nov 2026: vendors = parties ticked as vendor; view / edit / add from one list --}}
                            @if(($user && $user->can('accounting-parties-browse')))
                            <li><a class="nav-link sub-link {{ ($onVendors ?? false) ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.parties.index', ['type' => 'vendor']) }}"><i class="fas fa-truck me-1 text-danger"></i> Vendors</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.vendor_types.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.vendor_types.index') }}"><i class="fas fa-tags me-1 text-danger"></i> Vendor Types</a></li>
                            @endif
                            @if(($user && $user->can('accounting-bills-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.bills.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.bills.index') }}"><i class="fas fa-file-invoice-dollar me-1 text-danger"></i> Vendor Bills (AP)</a></li>
                            @endif
                            @if(($user && $user->can('accounting-expenses-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.expenses.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.expenses.index') }}"><i class="fas fa-receipt me-1 text-warning"></i> Expenses & Claims</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Treasury & Journal</div>
                            @if(($user && $user->can('accounting-funding-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.funding.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.funding.index') }}"><i class="fas fa-hand-holding-usd me-1 text-warning"></i> Funding & Capital</a></li>
                            @endif
                            @if(($user && $user->can('accounting-funding-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.founder_payouts.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.founder_payouts.index') }}"><i class="fas fa-user-tie text-warning me-1"></i> Shareholders &amp; Directors</a></li>
                            @endif
                            @if(($user && $user->can('accounting-banking-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.banking.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.banking.index') }}"><i class="fas fa-university me-1 text-primary"></i> Banking & Cash</a></li>
                            @endif
                            @if(($user && $user->can('accounting-journals-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.journals.*') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.journals.index') }}"><i class="fas fa-book me-1 text-dark"></i> Journal Vouchers (JV)</a></li>
                            @endif

                            <div class="sidebar-heading px-3 pt-3 pb-2 text-uppercase fw-bold text-white-50">Financial Statements</div>
                            @if(($user && $user->can('accounting-reports-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.index') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.index') }}"><i class="fas fa-folder-open me-1 text-primary"></i> Reports Launchpad</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-trial-balance-browse', 'accounting-reports-trial-balance'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.trial_balance') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.trial_balance') }}"><i class="fas fa-balance-scale me-1 text-info"></i> Trial Balance</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-profit-loss-browse', 'accounting-reports-profit-loss'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.profit_loss') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.profit_loss') }}"><i class="fas fa-chart-line me-1 text-success"></i> Profit & Loss (P&L)</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-balance-sheet-browse', 'accounting-reports-balance-sheet'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.balance_sheet') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.balance_sheet') }}"><i class="fas fa-university me-1 text-warning"></i> Balance Sheet</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-general-ledger-browse', 'accounting-reports-general-ledger'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.general_ledger') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.general_ledger') }}"><i class="fas fa-book-open me-1 text-info"></i> General Ledger</a></li>
                            @endif
                            @if(($user && $user->can('accounting-general-ledger-browse')))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.day_book') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.day_book') }}"><i class="fas fa-calendar-alt text-primary me-1"></i> Day Book</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-general-ledger-browse', 'accounting-parties-read'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.party_statement') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.party_statement') }}"><i class="fas fa-file-alt text-success me-1"></i> Party Statement</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-profit-loss-browse', 'accounting-balance-sheet-browse'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.cash_flow') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.cash_flow') }}"><i class="fas fa-water text-info me-1"></i> Cash Flow</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-customer-ageing-browse', 'accounting-reports-customer-ageing'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.customer_ageing') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.customer_ageing') }}"><i class="fas fa-user-clock me-1 text-danger"></i> Customer Ageing</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-vendor-ageing-browse', 'accounting-reports-vendor-ageing'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.vendor_ageing') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.vendor_ageing') }}"><i class="fas fa-truck-loading me-1 text-secondary"></i> Vendor Ageing</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-gst-report-browse', 'accounting-reports-gst-report'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.gst_report') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.gst_report') }}"><i class="fas fa-receipt me-1 text-dark"></i> GST Tax Register</a></li>
                            @endif
                            @if(($user && $user->canAny(['accounting-tds-report-browse', 'accounting-reports-tds-report'])))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.accounting.reports.tds_report') ? 'active' : '' }}"
                                    href="{{ route('admin.accounting.reports.tds_report') }}"><i class="fas fa-percentage me-1 text-info"></i> TDS Tax Register</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
                @endif


                <!-- wrapped heading -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['customer-browse', 'customer-category-browse', 'customer-fields-browse', 'institutes-browse', 'interested-ins-browse', 'customer-sessions-browse']))
<div class="sidebar-heading px-3 pt-4 pb-2 text-uppercase fw-bold text-white-50">Customers</div>
@endif
                <!-- wrapped standalone customer -->
@if($user && method_exists($user, 'can') && $user->can('customer-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->is('admin/customers*') && !request()->get('type') ? 'active' : '' }}"
                        href="{{ route('admin.customers.main.index.index') }}">
                        <i class="fas fa-users me-2"></i> Students list
                    </a>
                </li>
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.graduate-surveys.*') ? 'active' : '' }}"
                        href="{{ route('admin.graduate-surveys.index') }}">
                        <i class="fas fa-poll me-2"></i> Graduate Survey
                    </a>
                </li>
@endif
                <!-- wrapped standalone customer-category -->
@if($user && method_exists($user, 'can') && $user->can('customer-category-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.customer-categories.*') ? 'active' : '' }}"
                        href="{{ route('admin.customer-categories.index') }}">
                        <i class="fas fa-tags me-2"></i> Students Category
                    </a>
                </li>
@endif
                <!-- wrapped standalone customer-fields -->
@if($user && method_exists($user, 'can') && $user->can('customer-fields-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.customer-fields.*') ? 'active' : '' }}"
                        href="{{ route('admin.customer-fields.index') }}">
                        <i class="fas fa-list-alt me-2"></i> Students Fields
                    </a>
                </li>
@endif


                <!-- wrapped standalone institutes -->
@if($user && method_exists($user, 'can') && $user->can('institutes-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.institutes.*') ? 'active' : '' }}"
                        href="{{ route('admin.institutes.index') }}">
                        <i class="fas fa-university me-2"></i> Institutes
                    </a>
                </li>
@endif
                <!-- wrapped standalone interested-ins -->
@if($user && method_exists($user, 'can') && $user->can('interested-ins-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.interested-ins.*') ? 'active' : '' }}"
                        href="{{ route('admin.interested-ins.index') }}">
                        <i class="fas fa-thumbs-up me-2"></i> Interested In
                    </a>
                </li>
@endif
                <!-- wrapped standalone customer-sessions -->
@if($user && method_exists($user, 'can') && $user->can('customer-sessions-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.customer-sessions.*') ? 'active' : '' }}"
                        href="{{ route('admin.customer-sessions.index') }}">
                        <i class="fas fa-calendar-alt me-2"></i> Sessions
                    </a>
                </li>
@endif

                <!-- wrapped heading -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['consultant-browse', 'consultant-category-browse', 'consultant-setting-browse']))
<div class="sidebar-heading px-3 pt-4 pb-2 text-uppercase fw-bold text-white-50">Consultants</div>
@endif
                <!-- wrapped standalone consultant -->
@if($user && method_exists($user, 'can') && $user->can('consultant-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.consultants.*') ? 'active' : '' }}"
                        href="{{ route('admin.consultants.index') }}">
                        <i class="fas fa-user-tie me-2"></i> Consultants list
                    </a>
                </li>
@endif
                <!-- wrapped standalone consultant-category -->
@if($user && method_exists($user, 'can') && $user->can('consultant-category-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.consultant-categories.*') ? 'active' : '' }}"
                        href="{{ route('admin.consultant-categories.index') }}">
                        <i class="fas fa-folder me-2"></i> Consultant Categories
                    </a>
                </li>
@endif
                <!-- wrapped standalone consultant-setting -->
@if($user && method_exists($user, 'can') && $user->can('consultant-setting-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.consultant-settings.*') ? 'active' : '' }}"
                        href="{{ route('admin.consultant-settings.index') }}">
                        <i class="fas fa-cog me-2"></i> Consultant Settings
                    </a>
                </li>
@endif

                <!-- wrapped heading -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['customer-browse', 'calling-status-browse', 'calling-action-browse', 'calling-module-browse', 'calling-history-browse', 'calling-dashboard-browse', 'lead-hub-browse', 'lead-assign-browse', 'lead-activity-logs-browse', 'target-leads-browse', 'lead-quality-browse']))
<div class="sidebar-heading px-3 pt-4 pb-2 text-uppercase fw-bold text-white-50">Students</div>
@endif
                <!-- wrapped standalone customer -->
{{--
@if($user && method_exists($user, 'can') && $user->can('customer-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->is('admin/customers*') && request()->get('type') == 'class' ? 'active' : '' }}"
                        href="{{ route('admin.customers.main.index.index', ['type' => 'class']) }}">
                        <i class="fas fa-school me-2"></i> Classes
                    </a>
                </li>
@endif
--}}
                {{-- 29 Nov 2026 (owner): the 15 calling / lead items are grouped into 4 menus with sub-options. Same pages,
                     same permission checks as before; a group shows when the person may open at least one of its pages. --}}
@php
    $ccRole = $user instanceof \App\Models\Admin ? app(\App\Support\Calling\CommandCenter::class)->role($user) : null;
    $can = fn ($p) => $user && method_exists($user, 'can') && $user->can($p);
    $mCalling = [
        'dashboard' => $can('calling-dashboard-browse'),
        'module' => $can('calling-module-browse'),
        'history' => $can('calling-history-browse') || ($user && in_array($user->role, ['staff', 'Telle Caller'])),
        'app' => $user && method_exists($user, 'canAny') && $user->canAny(['calling-module-browse', 'calling-dashboard-browse', 'lead-hub-browse']),
        'notices' => (bool) $ccRole,
    ];
    $mLeads = [
        'hub' => Route::has('admin.lead-hub.index') && $can('lead-hub-browse'),
        'assign' => $can('lead-assign-browse'),
        'logs' => $can('lead-activity-logs-browse'),
        'access' => $user && Route::has('admin.lead-hub.access') && \App\Support\Leads\LeadAccess::isTop($user), // admin / super admin only (owner, 28 Nov 2026)
    ];
    $mTeam = [
        'monitor' => in_array($ccRole, ['admin', 'teamlead'], true),
        'targets' => $can('target-leads-browse'),
    ];
    $mSetup = [
        'status' => $can('calling-status-browse'),
        'action' => $can('calling-action-browse'),
        'quality' => $can('lead-quality-browse'),
    ];
    $onCalling = request()->routeIs('admin.students-crm.calling-dashboard.*', 'admin.students-crm.calling-module.*', 'admin.students-crm.calling-history.*', 'admin.calling-app.*', 'admin.calling.notices.*', 'admin.calling.escalations.*', 'admin.calling.report.*');
    $onLeads = request()->routeIs('admin.lead-hub.*', 'admin.students-crm.lead-assign.*', 'admin.students-crm.lead-activity-logs.*');
    $onTeam = request()->routeIs('admin.calling.monitor', 'admin.calling.performance', 'admin.target-leads.*');
    $onSetup = request()->routeIs('admin.students-crm.calling-statuses.*', 'admin.students-crm.calling-actions.*', 'admin.students-crm.lead-qualities.*');
    $openCalling = $onCalling || $ccRole === 'telecaller'; // callers: their daily screens stay one click away
@endphp

@if(in_array(true, $mCalling, true))
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ $onCalling ? 'active' : ($openCalling ? '' : 'collapsed') }}"
                        data-bs-toggle="collapse" href="#callingMenu" role="button" aria-expanded="{{ $openCalling ? 'true' : 'false' }}">
                        <span><i class="fas fa-headset me-2"></i>Calling</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ $openCalling ? 'show' : '' }}" id="callingMenu">
                        <ul class="nav flex-column ps-3">
                            @if($mCalling['dashboard'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.calling-dashboard.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.calling-dashboard.index') }}"><i class="fas fa-chart-pie me-1 text-primary"></i> Calling Dashboard</a></li>
                            @endif
                            @if($mCalling['module'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.calling-module.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.calling-module.index') }}"><i class="fas fa-search me-1 text-info"></i> Calling Module (search)</a></li>
                            @endif
                            @if($mCalling['history'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.calling-history.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.calling-history.index') }}"><i class="fas fa-history me-1 text-secondary"></i> Calling History</a></li>
                            @endif
                            {{-- 2 Dec 2026: escalations (threads) and the daily calls reports --}}
                            @if(\App\Support\Calling\Escalations::ready() && $user && method_exists($user, 'canAny') && $user->canAny(['calling-module-browse', 'calling-dashboard-browse', 'customer-browse', 'lead-hub-browse']))
                            @php $ezEscOpen = rescue(fn () => app(\App\Support\Calling\Escalations::class)->open($user)->count(), 0, false); @endphp
                            <li><a class="nav-link sub-link d-flex align-items-center {{ request()->routeIs('admin.calling.escalations.*') ? 'active' : '' }}"
                                    href="{{ route('admin.calling.escalations.index') }}"><i class="fas fa-fire me-1 text-danger"></i> Escalations @if($ezEscOpen)<span class="badge rounded-pill bg-danger ms-auto">{{ $ezEscOpen }}</span>@endif</a></li>
                            @endif
                            @if(\App\Support\Calling\DailyCallReport::submitReady() && $user && (\App\Support\Calling\DailyCallReport::isRecipient($user) || \App\Support\Leads\LeadAccess::isTop($user)))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.calling.report.*') ? 'active' : '' }}"
                                    href="{{ route('admin.calling.report.show') }}"><i class="fas fa-clipboard-list me-1 text-primary"></i> Daily Calls Reports</a></li>
                            @endif
                            @if($mCalling['app'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.calling-app.*') ? 'active' : '' }}"
                                    href="{{ route('admin.calling-app.index') }}"><i class="fas fa-mobile-alt me-1 text-success"></i> Calling App</a></li>
                            @endif
                            @if($mCalling['notices'])
                            @php $ccUnacked = rescue(fn () => app(\App\Support\Calling\Notices::class)->unacked($user)->count(), 0, false); @endphp
                            <li><a class="nav-link sub-link d-flex align-items-center {{ request()->routeIs('admin.calling.notices.*') ? 'active' : '' }}"
                                    href="{{ route('admin.calling.notices.index') }}"><i class="fas fa-thumbtack me-1 text-warning"></i> Notice Board @if($ccUnacked)<span class="badge rounded-pill bg-danger ms-auto">{{ $ccUnacked }}</span>@endif</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
@endif

@if(in_array(true, $mLeads, true))
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ $onLeads ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#leadsMenu" role="button" aria-expanded="{{ $onLeads ? 'true' : 'false' }}">
                        <span><i class="fas fa-inbox me-2"></i>Leads</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ $onLeads ? 'show' : '' }}" id="leadsMenu">
                        <ul class="nav flex-column ps-3">
                            @if($mLeads['hub'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.lead-hub.index', 'admin.lead-hub.student') ? 'active' : '' }}"
                                    href="{{ route('admin.lead-hub.index') }}"><i class="fas fa-inbox me-1 text-primary"></i> Lead Hub</a></li>
                            @endif
                            @if($mLeads['assign'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.lead-assign.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.lead-assign.index') }}"><i class="fas fa-tasks me-1 text-info"></i> Lead Assign</a></li>
                            @endif
                            @if($mLeads['logs'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.lead-activity-logs.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.lead-activity-logs.index') }}"><i class="fas fa-list-alt me-1 text-secondary"></i> Lead Activity Logs</a></li>
                            @endif
                            @if($mLeads['access'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.lead-hub.access') ? 'active' : '' }}"
                                    href="{{ route('admin.lead-hub.access') }}"><i class="fas fa-user-lock me-1 text-danger"></i> Lead Access &amp; Settings</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
@endif

@if(in_array(true, $mTeam, true))
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ $onTeam ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#teamTargetsMenu" role="button" aria-expanded="{{ $onTeam ? 'true' : 'false' }}">
                        <span><i class="fas fa-users me-2"></i>Team &amp; Targets</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ $onTeam ? 'show' : '' }}" id="teamTargetsMenu">
                        <ul class="nav flex-column ps-3">
                            @if($mTeam['monitor'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.calling.monitor') ? 'active' : '' }}"
                                    href="{{ route('admin.calling.monitor') }}"><i class="fas fa-satellite-dish me-1 text-success"></i> Live Monitor</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.calling.performance') ? 'active' : '' }}"
                                    href="{{ route('admin.calling.performance') }}"><i class="fas fa-chart-bar me-1 text-primary"></i> Team Performance</a></li>
                            @endif
                            @if($mTeam['targets'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.target-leads.*') ? 'active' : '' }}"
                                    href="{{ route('admin.target-leads.index') }}"><i class="fas fa-bullseye me-1 text-danger"></i> Assign Admission Target</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
@endif

@if(in_array(true, $mSetup, true))
                <li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ $onSetup ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#callingSetupMenu" role="button" aria-expanded="{{ $onSetup ? 'true' : 'false' }}">
                        <span><i class="fas fa-sliders-h me-2"></i>Calling Setup</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ $onSetup ? 'show' : '' }}" id="callingSetupMenu">
                        <ul class="nav flex-column ps-3">
                            @if($mSetup['status'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.calling-statuses.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.calling-statuses.index') }}"><i class="fas fa-check-circle me-1 text-success"></i> Calling Status</a></li>
                            @endif
                            @if($mSetup['action'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.calling-actions.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.calling-actions.index') }}"><i class="fas fa-phone-square me-1 text-info"></i> Calling Action</a></li>
                            @endif
                            @if($mSetup['quality'])
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.students-crm.lead-qualities.*') ? 'active' : '' }}"
                                    href="{{ route('admin.students-crm.lead-qualities.index') }}"><i class="fas fa-star me-1 text-warning"></i> Lead Quality</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
@endif

                <!-- wrapped heading -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['blogs-browse', 'categories-browse', 'faqs-browse', 'testimonials-browse', 'video-testimonials-browse', 'contact-us-browse', 'about-us-browse']))
<div class="sidebar-heading px-3 text-uppercase fw-bold">Marketing & Content</div>
@endif

                {{-- Content Group --}}
                
<!-- wrapped parent #contentMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['blogs-browse', 'categories-browse', 'faqs-browse', 'testimonials-browse', 'video-testimonials-browse', 'contact-us-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/blogs*', 'admin/categories*', 'admin/faqs*', 'admin/testimonials*', 'admin/video-testimonials*', 'admin/contact-us*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#contentMenu" role="button"
                        aria-expanded="{{ request()->is('admin/blogs*', 'admin/categories*', 'admin/faqs*', 'admin/testimonials*', 'admin/video-testimonials*', 'admin/contact-us*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-copy"></i> Content</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/blogs*', 'admin/categories*', 'admin/faqs*', 'admin/testimonials*', 'admin/video-testimonials*', 'admin/contact-us*') ? 'show' : '' }}"
                        id="contentMenu">
                        <ul class="nav flex-column ps-3">
                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('blogs-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('blogs.index') ? 'active' : '' }}"
                                    href="{{ route('blogs.index') }}">Blogs</a></li>
@endif

                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('categories-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('categories.index') ? 'active' : '' }}"
                                    href="{{ route('categories.index') }}">Blog Categories</a></li>
@endif

                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('faqs-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('faqs.index') ? 'active' : '' }}"
                                    href="{{ route('faqs.index') }}">FAQs</a></li>
@endif

                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('testimonials-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('testimonials.index') ? 'active' : '' }}"
                                    href="{{ route('testimonials.index') }}">Testimonials</a></li>
@endif

                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('video-testimonials-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.video-testimonials.*') ? 'active' : '' }}"
                                    href="{{ route('admin.video-testimonials.index') }}">Video Stories</a></li>
@endif

                            <!-- wrapped cms missing -->
@if($user && method_exists($user, 'can') && $user->can('contact-us-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.contact-us.edit') ? 'active' : '' }}"
                                    href="{{ route('admin.contact-us.edit') }}">Contact Us</a></li>
@endif

                        </ul>
                    </div>
                </li>
@endif

                <!-- wrapped standalone about-us -->
@if($user && method_exists($user, 'can') && $user->can('about-us-browse'))
<li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.about_us.*') ? 'active' : '' }}"
                        href="{{ route('admin.about_us.edit') }}">
                        <i class="fas fa-info-circle"></i> About Us Page
                    </a>
                </li>
@endif

                {{-- Frontend Setup Group --}}
                
<!-- wrapped parent #homepageMenu -->
@if($user && method_exists($user, 'canAny') && $user->canAny(['homepage-sections-browse', 'homepage-stream-tabs-browse', 'header-links-browse', 'mega-menu-browse', 'header-menus-browse', 'footer-setup-browse', 'hero-sliders-browse', 'trending-skills-browse', 'school-marquees-browse', 'institute-marquees-browse', 'home-services-browse', 'pages-browse']))
<li class="nav-item">
                    <a class="nav-link d-flex justify-content-between align-items-center {{ request()->is('admin/homepage-sections*', 'admin/hero-sliders*', 'admin/home-services*', 'admin/home-benefits*', 'admin/trending-skills*', 'admin/school-marquees*', 'admin/institute-marquees*', 'admin/header-links*', 'admin/pages*') ? 'active' : 'collapsed' }}"
                        data-bs-toggle="collapse" href="#homepageMenu" role="button"
                        aria-expanded="{{ request()->is('admin/homepage-sections*', 'admin/hero-sliders*', 'admin/home-services*', 'admin/home-benefits*', 'admin/trending-skills*', 'admin/school-marquees*', 'admin/institute-marquees*', 'admin/header-links*', 'admin/pages*') ? 'true' : 'false' }}">
                        <span><i class="fas fa-home"></i> Frontend Setup</span>
                        <i class="fas fa-chevron-down small menu-arrow"></i>
                    </a>
                    <div class="collapse {{ request()->is('admin/homepage-sections*', 'admin/hero-sliders*', 'admin/home-services*', 'admin/home-benefits*', 'admin/trending-skills*', 'admin/school-marquees*', 'admin/institute-marquees*', 'admin/header-links*', 'admin/pages*') ? 'show' : '' }}"
                        id="homepageMenu">
                        <ul class="nav flex-column ps-3">
                            <li><a class="nav-link sub-link {{ request()->routeIs('homepage-sections.index') ? 'active' : '' }}"
                                    href="{{ route('homepage-sections.index') }}">Manage Sections</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.homepage-stream-tabs.*') ? 'active' : '' }}"
                                    href="{{ route('admin.homepage-stream-tabs.index') }}">Stream Tabs</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.header-links.index') ? 'active' : '' }}"
                                    href="{{ route('admin.header-links.index') }}">Header Links</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.mega-menu.*') ? 'active' : '' }}"
                                    href="{{ route('admin.mega-menu.index') }}">Mega Dropdown Menu</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.header-menus.*') ? 'active' : '' }}"
                                    href="{{ route('admin.header-menus.index') }}">Main Header Menus</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.footer-setup.*') ? 'active' : '' }}"
                                    href="{{ route('admin.footer-setup.index') }}">Footer Setup</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.hero-sliders.index') ? 'active' : '' }}"
                                    href="{{ route('admin.hero-sliders.index') }}">Hero Sliders</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.filtered-pages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.filtered-pages.index') }}">Filtered Pages</a></li>
                            <!-- wrapped trending-skills -->
@if($user && method_exists($user, 'can') && $user->can('trending-skills-browse'))
<li><a class="nav-link sub-link {{ request()->routeIs('admin.trending-skills.index') ? 'active' : '' }}"
                                    href="{{ route('admin.trending-skills.index') }}">Trending Skills</a></li>
@endif

                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.trending-courses.*') ? 'active' : '' }}"
                                    href="{{ route('admin.trending-courses.index') }}">Trending Courses</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.school-marquees.index') ? 'active' : '' }}"
                                    href="{{ route('admin.school-marquees.index') }}">School Marquee</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.institute-marquees.index') ? 'active' : '' }}"
                                    href="{{ route('admin.institute-marquees.index') }}">Institute Marquee</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.home-services.*') ? 'active' : '' }}"
                                    href="{{ route('admin.home-services.index') }}">Why Choose Us</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.scholarships.*') ? 'active' : '' }}"
                                    href="{{ route('admin.scholarships.index') }}">Scholarships</a></li>
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.pages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.pages.index') }}">Dynamic Pages</a></li>
                        </ul>
                    </div>
                </li>
@endif


                {{-- 29 Nov 2026: the separate Billing heading + "Billing Module" menu moved into Accounting & Finance --}}

                <!-- wrapped heading -->
                @if($user && method_exists($user, 'canAny') && $user->canAny(['lead-browse', 'settings-browse', 'seo-organization-browse', 'seo-homepage-browse', 'seo-defaults-browse', 'otp-security-browse']))
                <div class="sidebar-heading px-3 text-uppercase fw-bold">System</div>
                @endif

                {{-- Student Leads --}}
                @if($user && method_exists($user, 'can') && $user->can('lead-browse'))
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('leads.index') ? 'active' : '' }}"
                        href="{{ route('leads.index') }}">
                        <i class="fas fa-envelope-open-text"></i> Student Leads
                    </a>
                </li>
                @endif

                {{-- OTP Security: website sign-in OTP log, suspicious IPs, permanent IP blocks (admins only) --}}
                @if($user && method_exists($user, 'can') && $user->can('otp-security-browse'))
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.otp-security.*') ? 'active' : '' }}"
                        href="{{ route('admin.otp-security.index') }}">
                        <i class="fas fa-shield-alt"></i> OTP Security
                    </a>
                </li>
                @endif

                <!-- wrapped standalone settings -->
                @if($user && method_exists($user, 'can') && $user->can('settings-browse'))
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.settings.index') ? 'active' : '' }}"
                        href="{{ route('admin.settings.index') }}">
                        <i class="fas fa-tools"></i> General Settings
                    </a>
                </li>
                @endif

                @if($user && method_exists($user, 'canAny') && $user->canAny(['seo-organization-browse', 'seo-homepage-browse', 'seo-defaults-browse', 'seo-pages-browse', 'seo-redirects-browse', 'seo-robots-browse']))
                <!-- SEO Settings Dropdown -->
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('admin.seo_organization.*') || request()->routeIs('admin.seo_homepage.*') || request()->routeIs('admin.seo_defaults.*') || request()->routeIs('admin.seo_pages.*') || request()->routeIs('admin.seo_redirects.*') || request()->routeIs('admin.seo_robots.*') ? 'active' : '' }}"
                        data-bs-toggle="collapse" href="#seoSettingsMenu" role="button"
                        aria-expanded="{{ request()->routeIs('admin.seo_organization.*') || request()->routeIs('admin.seo_homepage.*') || request()->routeIs('admin.seo_defaults.*') || request()->routeIs('admin.seo_pages.*') || request()->routeIs('admin.seo_redirects.*') || request()->routeIs('admin.seo_robots.*') ? 'true' : 'false' }}"
                        aria-controls="seoSettingsMenu">
                        <i class="fas fa-search"></i> SEO
                        <i
                            class="fas fa-chevron-down ms-auto menu-arrow {{ request()->routeIs('admin.seo_organization.*') || request()->routeIs('admin.seo_homepage.*') || request()->routeIs('admin.seo_defaults.*') || request()->routeIs('admin.seo_pages.*') || request()->routeIs('admin.seo_redirects.*') || request()->routeIs('admin.seo_robots.*') ? 'rotate-180' : '' }}"></i>
                    </a>
                    <div class="collapse {{ request()->routeIs('admin.seo_organization.*') || request()->routeIs('admin.seo_homepage.*') || request()->routeIs('admin.seo_defaults.*') || request()->routeIs('admin.seo_pages.*') || request()->routeIs('admin.seo_redirects.*') || request()->routeIs('admin.seo_robots.*') ? 'show' : '' }}"
                        id="seoSettingsMenu">
                        <ul class="nav flex-column sub-menu">
                            @if($user && method_exists($user, 'can') && $user->can('seo-organization-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_organization.edit') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_organization.edit') }}">Global Organization</a></li>
                            @endif
                            @if($user && method_exists($user, 'can') && $user->can('seo-homepage-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_homepage.edit') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_homepage.edit') }}">Homepage SEO</a></li>
                            @endif
                            @if($user && method_exists($user, 'can') && $user->can('seo-defaults-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_defaults.edit') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_defaults.edit') }}">Global Defaults</a></li>
                            @endif
                            @if($user && method_exists($user, 'can') && $user->can('seo-pages-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_pages.*') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_pages.index') }}">Page SEO</a></li>
                            @endif
                            @if($user && method_exists($user, 'can') && $user->can('seo-redirects-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_redirects.*') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_redirects.index') }}">Redirects</a></li>
                            @endif
                            @if($user && method_exists($user, 'can') && $user->can('seo-robots-browse'))
                            <li><a class="nav-link sub-link {{ request()->routeIs('admin.seo_robots.*') ? 'active' : '' }}"
                                    href="{{ route('admin.seo_robots.edit') }}">Robots &amp; Sitemap</a></li>
                            @endif
                        </ul>
                    </div>
                </li>
                @endif
            @endif

            @if($isExpert || $isAlumni)
                <div class="sidebar-heading px-3 text-uppercase fw-bold">My Guidance Panel</div>
                <li class="nav-item">
                    <a class="nav-link {{ request()->routeIs('expert.slots.*') ? 'active' : '' }}"
                        href="{{ route('expert.slots.index') }}">
                        <i class="fas fa-clock"></i> My Slots
                    </a>
                </li>
                @if($isExpert)
                    <li class="nav-item">
                        <a class="nav-link {{ request()->routeIs('expert.leads.*') || request()->routeIs('leads.*') ? 'active' : '' }}"
                            href="{{ \Illuminate\Support\Facades\Route::has('expert.leads.index') ? route('expert.leads.index') : (\Illuminate\Support\Facades\Route::has('leads.index') ? route('leads.index', ['type' => 'Expert']) : '#') }}">
                            <i class="fas fa-envelope-open-text"></i> My Leads
                        </a>
                    </li>
                @endif


                @if($isExpert)
                    <li class="nav-item">
                        <a class="nav-link {{ request()->routeIs('expert.bookings.*') ? 'active' : '' }}"
                            href="{{ route('expert.bookings.index') }}">
                            <i class="fas fa-calendar-check"></i> Bookings
                        </a>
                    </li>
                    <li class="nav-item">
                        <a class="nav-link {{ request()->routeIs('expert.payouts.*') ? 'active' : '' }}"
                            href="{{ \Illuminate\Support\Facades\Route::has('expert.payouts.index') ? route('expert.payouts.index') : '#' }}">
                            <i class="fas fa-wallet"></i> Payouts
                        </a>
                    </li>
                @else
                    {{-- Fallback for Alumni if needed, or hide until Alumni module is updated --}}
                    {{--
                    <li class="nav-item">
                        <a class="nav-link" href="#">
                            <i class="fas fa-calendar-check"></i> Appointments
                        </a>
                    </li>
                    --}}
                @endif
            @endif

            <li class="nav-item mt-3 mb-4">
                @php
                    $logoutRoute = \Illuminate\Support\Facades\Route::has('logout') ? route('logout') : url('/logout');
                    if ($isExpert && \Illuminate\Support\Facades\Route::has('expert.logout')) {
                        $logoutRoute = route('expert.logout');
                    } elseif ($isAlumni && \Illuminate\Support\Facades\Route::has('alumni.logout')) {
                        $logoutRoute = route('alumni.logout');
                    }
                @endphp
                <form action="{{ $logoutRoute }}" method="POST" id="logout-form">
                    @csrf
                    <a class="nav-link text-danger" href="javascript:void(0)"
                        onclick="document.getElementById('logout-form').submit();">
                        <i class="fas fa-power-off"></i> Logout
                    </a>
                </form>
            </li>
        </ul>
    </nav>

    <!-- Sidebar Overlay for Mobile -->
    <div class="sidebar-overlay" id="sidebarOverlay"></div>

    <!-- Main Content -->
    <div id="content">
        <div class="admin-navbar d-flex justify-content-between align-items-center">
            <div class="d-flex align-items-center gap-3">
                <button type="button" id="sidebarToggle" class="sidebar-toggle-btn" title="Toggle Sidebar" aria-label="Toggle Sidebar">
                    <i class="fas fa-bars fs-5"></i>
                </button>
                <h5 class="mb-0 fw-semibold">@yield('title')</h5>
            </div>
            <div class="user-info d-flex align-items-center">
                @includeWhen(Route::has('admin.lead-hub.pulse'), 'admin.lead_hub._bell')
                <span>Welcome, {{ $user->name ?? 'User' }}</span>
                @if($isAdmin) <span class="badge bg-danger ms-2">Admin</span> @endif
                @if($isExpert) <span class="badge bg-primary ms-2">Expert</span> @endif
                @if($isAlumni) <span class="badge bg-success ms-2">Alumni</span> @endif
            </div>
        </div>



        @yield('content')
    </div>

    <script src="{{ asset('js/jquery-3.7.1.min.js') }}"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/toastr.js/latest/toastr.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
    <script>
        // Global SweetAlert2 Configuration: Auto-close message alerts in 2 seconds
        (function() {
            function patchSwal(swalInstance) {
                if (!swalInstance || swalInstance._autoClosePatched) return swalInstance;
                const originalFire = swalInstance.fire.bind(swalInstance);

                swalInstance.fire = function(...args) {
                    let opts = {};
                    if (args.length === 0) {
                        opts = {};
                    } else if (typeof args[0] === 'object' && args[0] !== null) {
                        opts = { ...args[0] };
                    } else {
                        opts = {
                            title: args[0] !== undefined ? args[0] : '',
                            html: args[1] !== undefined ? args[1] : '',
                            icon: args[2] !== undefined ? args[2] : undefined
                        };
                    }

                    // Auto-close in 2 seconds unless it's an interactive confirmation (e.g. showCancelButton is true)
                    const isConfirmation = opts.showCancelButton === true;

                    if (!isConfirmation) {
                        opts.timer = 2000;
                        opts.timerProgressBar = true;
                        if (opts.showConfirmButton === undefined) {
                            opts.showConfirmButton = false;
                        }
                    }

                    return originalFire(opts).then(result => {
                        // If auto-closed by timer, treat as confirmed so chained .then() callbacks execute cleanly
                        if (result && result.dismiss === swalInstance.DismissReason.timer) {
                            result.isConfirmed = true;
                        }
                        return result;
                    });
                };

                swalInstance._autoClosePatched = true;
                return swalInstance;
            }

            let _swal = window.Swal;
            if (_swal) {
                patchSwal(_swal);
            }

            try {
                Object.defineProperty(window, 'Swal', {
                    configurable: true,
                    enumerable: true,
                    get: function() {
                        return _swal;
                    },
                    set: function(val) {
                        _swal = patchSwal(val);
                    }
                });
            } catch(e) {
                if (window.Swal) patchSwal(window.Swal);
            }
        })();
    </script>
    <script src="{{ asset('js/bootstrap.bundle.min.js') }}"></script>
    <script src="https://cdnjs.cloudflare.com/ajax/libs/tinymce/7.0.0/tinymce.min.js"></script>
    <script src="https://cdn.jsdelivr.net/npm/select2@4.1.0-rc.0/dist/js/select2.min.js"></script>
    <script>
        function initializeTinyMCE(selector = '.editor', height = 300) {
            tinymce.init({
                selector: selector,
                height: height,
                menubar: 'file edit view insert format tools table help',
                plugins: [
                    'advlist', 'autolink', 'lists', 'link', 'image', 'charmap', 'preview',
                    'anchor', 'searchreplace', 'visualblocks', 'code', 'fullscreen',
                    'insertdatetime', 'media', 'table', 'help', 'wordcount', 'emoticons',
                    'codesample', 'accordion', 'quickbars'
                ],
                toolbar: 'undo redo | accordion | blocks | ' +
                    'bold italic backcolor | alignleft aligncenter ' +
                    'alignright alignjustify | bullist numlist outdent indent | ' +
                    'emoticons codesample | removeformat | help',
                content_style: 'body { font-family:Helvetica,Arial,sans-serif; font-size:16px }',
                setup: function (editor) {
                    editor.on('change', function () {
                        editor.save();
                        $(editor.getElement()).trigger('change');
                    });
                }
            });
        }
    </script>
    @stack('js')
    <script>

        // Smoothly handle collapse arrows, active states, and sidebar toggle
        $(document).ready(function () {
            // Restore body class on ready
            if (window.innerWidth >= 992 && localStorage.getItem('sidebar_collapsed') === 'true') {
                $('body').addClass('sidebar-collapsed');
            }

            // Sidebar toggle open / close
            $('#sidebarToggle').on('click', function (e) {
                e.preventDefault();
                if (window.innerWidth < 992) {
                    $('body').toggleClass('sidebar-mobile-open');
                } else {
                    $('body').toggleClass('sidebar-collapsed');
                    $('html').toggleClass('sidebar-collapsed', $('body').hasClass('sidebar-collapsed'));
                    localStorage.setItem('sidebar_collapsed', $('body').hasClass('sidebar-collapsed'));
                }
                setTimeout(function() {
                    window.dispatchEvent(new Event('resize'));
                }, 300);
            });

            // Close sidebar when clicking outside overlay on mobile
            $('#sidebarOverlay').on('click', function () {
                $('body').removeClass('sidebar-mobile-open');
            });

            // Fix Bootstrap 5 Modal Select2 focus issue
            if ($.fn.modal && $.fn.modal.Constructor) {
                $.fn.modal.Constructor.prototype.enforceFocus = function() {};
                $.fn.modal.Constructor.prototype._enforceFocus = function() {};
            }
            
            // Initialize Select2 globally for all select dropdowns
            $('select.form-select:not(.custom-select2)').each(function() {
                let $this = $(this);
                let modal = $this.closest('.modal');
                if (modal.length) {
                    $this.select2({
                        width: '100%',
                        dropdownParent: modal
                    });
                } else {
                    $this.select2({
                        width: '100%'
                    });
                }
            });

            $('.nav-link[data-bs-toggle="collapse"]').on('click', function () {
                $(this).find('.menu-arrow').toggleClass('rotate-180');
            });

            // Configure Toastr Notifications: Auto-close in 2 seconds
            if (typeof toastr !== 'undefined') {
                toastr.options = {
                    "closeButton": true,
                    "progressBar": true,
                    "positionClass": "toast-top-right",
                    "timeOut": 2000,
                    "extendedTimeOut": 1000
                };
            }

            // Toastr Notifications
            @if(session('success'))
                toastr.success("{{ session('success') }}");
            @endif

            @if(session('error'))
                toastr.error("{{ session('error') }}");
            @endif

            @if(isset($errors) && is_object($errors) && method_exists($errors, 'any') && $errors->any())
                @foreach($errors->all() as $error)
                    toastr.warning("{{ $error }}");
                @endforeach
            @endif

            // Auto-dismiss standard Bootstrap alerts in 2 seconds
            setTimeout(function() {
                $('.alert.alert-dismissible').fadeOut(400, function() {
                    $(this).remove();
                });
            }, 2000);
        });
    </script>

    @include('admin.partials.confirm-dialog')
    @yield('scripts')
    @stack('scripts')
</body>

</html>