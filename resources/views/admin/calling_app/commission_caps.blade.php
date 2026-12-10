@extends('admin.layouts.master')

@section('title', 'Referral commission caps')

{{-- 30 Nov 2026 (owner): the maximum commission for a reference who takes admission, per university and per course of
     that university. A course's own cap wins; else the university's cap ("any course"). Admins only. --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-sliders-h me-2 text-success"></i>Referral commission caps</h3>
            <p class="text-muted small mb-0">The most we pay a student for a reference who takes admission. Set one amount for the whole university, and a different one for any course that pays differently. Leave a box empty for no cap.</p>
        </div>
        <a href="{{ route('admin.calling-app.references') }}" class="btn btn-outline-secondary btn-sm"><i class="fas fa-arrow-left me-1"></i>References</a>
    </div>

    @if(session('success'))<div class="alert alert-success py-2">{{ session('success') }}</div>@endif
    @if($errors->any())<div class="alert alert-warning py-2">{{ $errors->first() }}</div>@endif

    <div class="card border-0 shadow-sm rounded-3 mb-3"><div class="card-body">
        <label class="form-label fw-semibold small mb-1">University / college</label>
        <input id="capOrgQ" class="form-control" placeholder="Type to search, e.g. Chandigarh University" autocomplete="off" value="{{ $org ? \App\Support\CallingApp\Shares::tidyName($org->name) : '' }}">
        <div id="capOrgs" class="list-group mt-1" style="max-height:220px;overflow:auto"></div>
    </div></div>

    @if($org)
        <form method="POST" action="{{ route('admin.calling-app.commission-caps.save') }}" class="card border-0 shadow-sm rounded-3 mb-3">
            @csrf
            <input type="hidden" name="org_id" value="{{ $org->id }}">
            <div class="card-body">
                <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-3">
                    <h5 class="fw-bold mb-0">{{ \App\Support\CallingApp\Shares::tidyName($org->name) }}</h5>
                    <input id="capFilter" class="form-control form-control-sm" style="max-width:260px" placeholder="Filter courses">
                </div>
                <div class="row g-2 align-items-center mb-3 p-2 rounded-3" style="background:#f0fdf4">
                    <div class="col-md-8 fw-semibold">Any course of this university <span class="text-muted fw-normal small">(used when a course has no cap of its own)</span></div>
                    <div class="col-md-4"><div class="input-group input-group-sm"><span class="input-group-text">Rs</span><input type="number" min="0" step="1" name="caps[0]" id="capOrgBox" class="form-control" placeholder="No cap"></div></div>
                </div>
                <div id="capRows"><div class="text-muted small">Loading courses…</div></div>
            </div>
            <div class="card-footer bg-white d-flex justify-content-end gap-2">
                <button class="btn btn-success px-4"><i class="fas fa-check me-1"></i>Save caps</button>
            </div>
        </form>
    @endif

    <div class="card border-0 shadow-sm rounded-3">
        <div class="card-header bg-white fw-bold">Universities with caps ({{ $list->count() }})</div>
        <div class="table-responsive"><table class="table table-hover align-middle mb-0 small">
            <thead class="table-light"><tr><th>University</th><th>Any course</th><th>Courses with their own cap</th><th>Last change</th><th></th></tr></thead>
            <tbody>
            @forelse($list as $l)
                <tr>
                    <td class="fw-semibold">{{ \App\Support\CallingApp\Shares::tidyName($l->name) }}</td>
                    <td>{{ $l->org_cap !== null ? 'Rs ' . number_format((float) $l->org_cap) : '-' }}</td>
                    <td>{{ (int) $l->course_caps }}</td>
                    <td>{{ $l->updated_at ? \Carbon\Carbon::parse($l->updated_at)->format('d M Y') : '-' }}</td>
                    <td class="text-end"><a href="{{ route('admin.calling-app.commission-caps', ['org' => $l->organisation_id]) }}" class="btn btn-sm btn-outline-success">Edit</a></td>
                </tr>
            @empty
                <tr><td colspan="5" class="text-center text-muted py-4">No caps yet. Search a university above.</td></tr>
            @endforelse
            </tbody>
        </table></div>
    </div>
</div>
@endsection

@push('js')
<script>
(function () {
    var orgsUrl = @json(route('admin.calling-app.references.orgs')), coursesUrl = @json(route('admin.calling-app.references.courses')), pageUrl = @json(route('admin.calling-app.commission-caps'));
    function esc(s) { return String(s == null ? '' : s).replace(/[&<>"']/g, function (c) { return {'&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'}[c]; }); }
    var q = document.getElementById('capOrgQ'), list = document.getElementById('capOrgs'), t;
    q.addEventListener('input', function () {
        clearTimeout(t);
        if (q.value.trim().length < 2) { list.innerHTML = ''; return; }
        t = setTimeout(function () {
            fetch(orgsUrl + '?q=' + encodeURIComponent(q.value.trim()), {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (rows) {
                list.innerHTML = rows.map(function (o) { return '<a class="list-group-item list-group-item-action py-1" href="' + pageUrl + '?org=' + o.id + '">' + esc(o.name) + '</a>'; }).join('') || '<div class="text-muted small p-1">No match</div>';
            });
        }, 250);
    });
    @if($org)
    fetch(coursesUrl + '?org={{ $org->id }}', {headers: {'Accept': 'application/json'}}).then(function (r) { return r.json(); }).then(function (d) {
        if (d.org_cap != null) document.getElementById('capOrgBox').value = Math.round(d.org_cap);
        var box = document.getElementById('capRows');
        box.innerHTML = d.courses.length ? d.courses.map(function (c) {
            return '<div class="row g-2 align-items-center py-1 border-bottom cap-row" data-t="' + esc((c.title + ' ' + (c.mode || '')).toLowerCase()) + '">' +
                '<div class="col-md-8">' + esc(c.title) + (c.mode ? ' <span class="text-muted small">(' + esc(c.mode) + ')</span>' : '') + '</div>' +
                '<div class="col-md-4"><div class="input-group input-group-sm"><span class="input-group-text">Rs</span><input type="number" min="0" step="1" name="caps[' + c.id + ']" class="form-control" placeholder="Same as university" value="' + (c.own_cap != null ? Math.round(c.own_cap) : '') + '"></div></div></div>';
        }).join('') : '<div class="text-muted small">This university has no courses listed. The "any course" cap still applies.</div>';
    });
    document.getElementById('capFilter').addEventListener('input', function () {
        var v = this.value.trim().toLowerCase();
        document.querySelectorAll('.cap-row').forEach(function (r) { r.style.display = !v || r.dataset.t.indexOf(v) > -1 ? '' : 'none'; });
    });
    @endif
})();
</script>
@endpush
