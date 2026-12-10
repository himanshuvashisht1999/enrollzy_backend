@extends('admin.layouts.master')

@section('title', 'Student references')

{{-- 30 Nov 2026 (owner): references students give on calls, and the commission paid to them when the reference takes admission
     (App\Support\Calling\LeadReferences). Callers see their own, team leads their team, admins all + commission actions. --}}
@section('content')
@php
    $rs = fn ($v) => 'Rs ' . number_format((float) $v);
    $chip = ['ok' => 'bg-success', 'warn' => 'bg-warning text-dark', 'brand' => 'bg-primary', 'bad' => 'bg-danger', 'grey' => 'bg-light text-secondary border'];
@endphp
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-user-friends me-2 text-success"></i>Student references</h3>
            <p class="text-muted small mb-0">References students give on calls (<b>Add reference</b> on the call form or in the app). When a reference takes admission, the student who referred gets a commission{{ $canManage ? ': mark it admitted, set the amount (within the cap) and send it to Accounts' : '' }}.</p>
        </div>
        @if($canManage)
            <a href="{{ route('admin.calling-app.commission-caps') }}" class="btn btn-outline-success btn-sm"><i class="fas fa-sliders-h me-1"></i>Commission caps</a>
        @endif
    </div>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if(session('error'))<div class="alert alert-warning py-2">{{ session('error') }}</div>@endif

    <div class="row g-3 mb-3">
        @foreach(array_filter([
            ['References', (int) $totals->total, 'fa-user-friends', 'text-success'],
            ['New leads made', (int) $totals->new_leads, 'fa-user-plus', 'text-primary'],
            ['Took admission', (int) $totals->admitted, 'fa-graduation-cap', 'text-warning'],
            $canManage ? ['Commission pending', $rs($totals->pending_amount), 'fa-hourglass-half', 'text-danger'] : null,
            $canManage ? ['With Accounts (to pay)', $rs($totals->accounts_amount), 'fa-file-invoice', 'text-primary'] : null,
            $canManage ? ['Commission paid', $rs($totals->paid_amount), 'fa-check-circle', 'text-success'] : null,
        ]) as [$l, $v, $i, $c])
            <div class="col-6 col-md-4 col-xl-2">
                <div class="card border-0 shadow-sm rounded-3 h-100"><div class="card-body text-center py-3">
                    <i class="fas {{ $i }} {{ $c }} mb-1"></i><div class="fs-5 fw-bold">{{ $v }}</div><div class="small text-muted">{{ $l }}</div>
                </div></div>
            </div>
        @endforeach
    </div>

    <form class="card border-0 shadow-sm rounded-3 mb-3"><div class="card-body row g-2 align-items-end">
        <div class="col-md-3"><label class="form-label small mb-1">Search</label><input name="q" value="{{ $f['q'] ?? '' }}" class="form-control form-control-sm" placeholder="Name, number or who referred"></div>
        <div class="col-md-2"><label class="form-label small mb-1">Status</label><select name="status" class="form-select form-select-sm"><option value="">All</option>@foreach(\App\Support\Calling\LeadReferences::STATUS as $k => $l)<option value="{{ $k }}" @selected(($f['status'] ?? '') === $k)>{{ $l }}</option>@endforeach</select></div>
        <div class="col-md-2"><label class="form-label small mb-1">Commission</label><select name="commission" class="form-select form-select-sm"><option value="">All</option>@foreach(['pending' => 'Pending', 'accounts' => 'With Accounts', 'paid' => 'Paid'] as $k => $l)<option value="{{ $k }}" @selected(($f['commission'] ?? '') === $k)>{{ $l }}</option>@endforeach</select></div>
        @if($staff->count() > 1)
            <div class="col-md-2"><label class="form-label small mb-1">Added by</label><select name="staff" class="form-select form-select-sm"><option value="">Everyone</option>@foreach($staff as $s)<option value="{{ $s->id }}" @selected((string) ($f['staff'] ?? '') === (string) $s->id)>{{ $s->name }}</option>@endforeach</select></div>
        @endif
        <div class="col-md-1"><label class="form-label small mb-1">From</label><input type="date" name="from" value="{{ $f['from'] ?? '' }}" class="form-control form-control-sm"></div>
        <div class="col-md-1"><label class="form-label small mb-1">To</label><input type="date" name="to" value="{{ $f['to'] ?? '' }}" class="form-control form-control-sm"></div>
        <div class="col-md-1 d-flex gap-1"><button class="btn btn-primary btn-sm w-100">Filter</button></div>
    </div></form>

    <div class="card border-0 shadow-sm rounded-3">
        <div class="table-responsive">
            <table class="table table-hover align-middle mb-0 small">
                <thead class="table-light"><tr>
                    <th>Reference</th><th>Details</th><th>Referred by</th><th>Lead status</th><th>Admission & commission</th>@if($canManage)<th class="text-end">Actions</th>@endif
                </tr></thead>
                <tbody>
                @forelse($rows as $r)
                    @php [$cl, $ck] = \App\Support\Calling\LeadReferences::commissionLabel($r); $ct = \App\Support\Calling\LeadReferences::courseTitle($r); @endphp
                    <tr>
                        <td>
                            <div class="fw-bold">{{ $r->name }}</div>
                            <div class="text-muted">{{ \Carbon\Carbon::parse($r->created_at)->format('d M Y') }} · by {{ $r->staff_name ?: '-' }}</div>
                            @if($r->was_existing)<span class="badge bg-light text-secondary border">Already in CRM</span>@else<span class="badge bg-success-subtle text-success border border-success-subtle">New lead</span>@endif
                        </td>
                        <td class="text-muted" style="max-width:260px">
                            {{ collect([
                                $r->course_interest ? 'Wants: ' . $r->course_interest : null,
                                $r->grad_course || $r->grad_college ? 'Graduation: ' . trim($r->grad_course . ($r->grad_college ? ' - ' . $r->grad_college : '')) : null,
                                $r->place, $r->dob ? 'D.o.b ' . \Carbon\Carbon::parse($r->dob)->format('d-m-Y') : null, $r->email,
                            ])->filter()->implode(' · ') ?: '-' }}
                        </td>
                        {{-- 3 Dec 2026 (owner): the student who referred, linked to that student in the calling dashboard --}}
                        <td>@if($r->referrer_id)<a href="{{ route('admin.students-crm.calling-dashboard.index', ['filter_name' => $r->referrer_id, 'staff_id' => 'all', 'start_date' => now()->subDays(89)->toDateString(), 'end_date' => now()->toDateString()]) }}" target="_blank" rel="noopener">{{ $r->referrer_name ?: '#' . $r->referrer_id }}</a>@else{{ $r->referrer_name ?: '-' }}@endif</td>
                        <td>{{ $r->last_status ?: 'Not called yet' }}</td>
                        <td>
                            @if($r->status === 'admitted')<div class="fw-semibold">{{ $r->org_name }}</div>@if($ct)<div class="text-muted">{{ $ct }}</div>@endif @endif
                            <span class="badge {{ $chip[$ck] }}">{{ $cl }}</span>
                            @if($canManage && $r->commission_amount)<span class="fw-bold ms-1">{{ $rs($r->commission_amount) }}</span>@if($r->commission_cap !== null)<span class="text-muted"> (cap {{ $rs($r->commission_cap) }})</span>@endif @endif
                            @if($canManage && $r->bill_number && !$r->bill_deleted)<div><a href="{{ route('admin.accounting.bills.show', $r->vendor_bill_id) }}" class="small">{{ $r->bill_number }}</a></div>@endif
                        </td>
                        @if($canManage)
                            <td class="text-end text-nowrap">
                                @if($r->commission_status !== 'billed' || $cl === 'Bill cancelled in Accounts')
                                    @if($r->status !== 'not_eligible')
                                        <button class="btn btn-sm btn-outline-success ez-admit" data-id="{{ $r->id }}" data-name="{{ $r->name }}" data-org="{{ $r->admitted_org_id }}" data-org-name="{{ $r->org_name }}" data-course="{{ $r->admitted_course_id }}" data-amount="{{ $r->commission_amount }}">{{ $r->status === 'admitted' ? 'Edit' : 'Admitted…' }}</button>
                                    @endif
                                    @if($r->status === 'admitted' && $r->commission_amount > 0)
                                        <button class="btn btn-sm btn-success ez-post" data-url="{{ route('admin.calling-app.references.bill', $r->id) }}" data-ask="Send Rs {{ number_format((float) $r->commission_amount) }} to Accounts as a draft bill for {{ $r->referrer_name }}?">Send to Accounts</button>
                                    @endif
                                    @if($r->status === 'open')
                                        <button class="btn btn-sm btn-outline-secondary ez-post" data-url="{{ route('admin.calling-app.references.not-eligible', $r->id) }}" data-ask="Mark {{ $r->name }} as not eligible for commission?">Not eligible</button>
                                    @else
                                        <button class="btn btn-sm btn-link text-secondary ez-post" data-url="{{ route('admin.calling-app.references.reopen', $r->id) }}" data-ask="Open this reference again (clears the admission and commission)?">Reopen</button>
                                    @endif
                                @endif
                            </td>
                        @endif
                    </tr>
                @empty
                    <tr><td colspan="6" class="text-center text-muted py-5">No references yet. Callers add them with <b>Add reference</b> on the call form or in the app.</td></tr>
                @endforelse
                </tbody>
            </table>
        </div>
    </div>
    <div class="mt-3">{{ $rows->links() }}</div>
</div>
@endsection

@if($canManage)
@push('js')
<script>
(function () {
    var csrf = @json(csrf_token());
    var orgsUrl = @json(route('admin.calling-app.references.orgs')), coursesUrl = @json(route('admin.calling-app.references.courses'));
    function post(url, data) {
        return fetch(url, {method: 'POST', headers: {'X-CSRF-TOKEN': csrf, 'Accept': 'application/json', 'Content-Type': 'application/json'}, body: JSON.stringify(data || {})})
            .then(function (r) { return r.json(); });
    }
    function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }
    function done(d) {
        if (!d.ok) { Swal.fire('Not saved', d.message || 'Something went wrong', 'warning'); return; }
        Swal.fire({icon: 'success', title: 'Done', html: esc(d.message) + (d.bill_url ? '<br><a href="' + d.bill_url + '">Open the bill</a>' : ''), timer: d.bill_url ? undefined : 1500})
            .then(function () { location.reload(); });
    }
    document.addEventListener('click', function (e) {
        var p = e.target.closest('.ez-post');
        if (p) {
            Swal.fire({text: p.dataset.ask, icon: 'question', showCancelButton: true, confirmButtonText: 'Yes'}).then(function (x) { if (x.isConfirmed) post(p.dataset.url).then(done); });
            return;
        }
        var b = e.target.closest('.ez-admit'); if (!b) return;
        var st = {org: b.dataset.org || '', course: b.dataset.course || '', caps: {}, orgCap: null};
        Swal.fire({
            title: 'Admission: ' + b.dataset.name,
            width: 620,
            html: '<div class="text-start small">' +
                '<label class="form-label fw-semibold mb-1">University / college</label>' +
                '<input id="zOrgQ" class="form-control mb-1" placeholder="Type to search" autocomplete="off" value="' + esc(b.dataset.orgName) + '">' +
                '<div id="zOrgs" class="list-group mb-2" style="max-height:170px;overflow:auto"></div>' +
                '<label class="form-label fw-semibold mb-1">Course</label>' +
                '<select id="zCourse" class="form-select mb-2"><option value="">Pick the university first</option></select>' +
                '<label class="form-label fw-semibold mb-1">Commission (Rs)</label>' +
                '<input id="zAmt" type="number" min="0" step="1" class="form-control" value="' + esc(b.dataset.amount ? Math.round(b.dataset.amount) : '') + '">' +
                '<div id="zCap" class="form-text"></div></div>',
            showCancelButton: true, confirmButtonText: 'Save', confirmButtonColor: '#198754',
            didOpen: function () {
                var q = document.getElementById('zOrgQ'), list = document.getElementById('zOrgs'), sel = document.getElementById('zCourse'), cap = document.getElementById('zCap'), amt = document.getElementById('zAmt'), t;
                function showCap() {
                    var c = sel.value ? st.caps[sel.value] : st.orgCap;
                    cap.textContent = c != null ? 'Maximum for this ' + (sel.value ? 'course' : 'university') + ': Rs ' + Math.round(c).toLocaleString('en-IN') : 'No cap set for this university / course (Commission caps).';
                    if (c != null && !amt.value) amt.value = Math.round(c);
                    amt.max = c != null ? c : '';
                }
                function loadCourses() {
                    sel.innerHTML = '<option value="">Loading…</option>';
                    fetch(coursesUrl + '?org=' + st.org, {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (d) {
                        st.orgCap = d.org_cap; st.caps = {};
                        sel.innerHTML = '<option value="">Course not known / any course</option>' + d.courses.map(function (c) {
                            st.caps[c.id] = c.cap;
                            return '<option value="' + c.id + '"' + (String(c.id) === String(st.course) ? ' selected' : '') + '>' + esc(c.title) + (c.mode ? ' (' + esc(c.mode) + ')' : '') + (c.cap != null ? ' · cap Rs ' + Math.round(c.cap).toLocaleString('en-IN') : '') + '</option>';
                        }).join('');
                        showCap();
                    });
                }
                q.addEventListener('input', function () {
                    clearTimeout(t); st.org = ''; sel.innerHTML = '<option value="">Pick the university first</option>';
                    if (q.value.trim().length < 2) { list.innerHTML = ''; return; }
                    t = setTimeout(function () {
                        fetch(orgsUrl + '?q=' + encodeURIComponent(q.value.trim()), {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (rows) {
                            list.innerHTML = rows.map(function (o) { return '<button type="button" class="list-group-item list-group-item-action py-1" data-id="' + o.id + '">' + esc(o.name) + '</button>'; }).join('') || '<div class="text-muted p-1">No match</div>';
                        });
                    }, 250);
                });
                list.addEventListener('click', function (e) { var o = e.target.closest('[data-id]'); if (!o) return; st.org = o.dataset.id; st.course = ''; q.value = o.textContent; list.innerHTML = ''; amt.value = ''; loadCourses(); });
                sel.addEventListener('change', function () { amt.value = ''; showCap(); });
                if (st.org) loadCourses();
            },
            preConfirm: function () {
                if (!st.org) { Swal.showValidationMessage('Pick the university from the list'); return false; }
                return {org_id: st.org, course_id: document.getElementById('zCourse').value || null, amount: document.getElementById('zAmt').value};
            }
        }).then(function (x) { if (x.isConfirmed) post(@json(url('admin/calling-app/references')) + '/' + b.dataset.id + '/admit', x.value).then(done); });
    });
})();
</script>
@endpush
@endif
