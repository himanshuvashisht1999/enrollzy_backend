{{-- 3 Dec 2026 (owner): the online programme page's own content (syllabus by term, specialisations, skills, careers, faculty...)
     and its delivery partner (e.g. upGrad). Stored in organisation_courses.online_details (JSON) / delivery_partner_id.
     Shown only once the database has the columns (db_changes_2026_12_03_online_programme_pages.sql). --}}
@php
    $odReady = \Illuminate\Support\Facades\Schema::hasColumn('organisation_courses', 'online_details');
    $OD = \App\Support\Online\OnlineDetails::class;
    $od = $odReady ? $OD::decode($organisationCourse->online_details ?? null) : [];
    $odPartners = $odReady && \Illuminate\Support\Facades\Schema::hasTable('online_delivery_partners')
        ? \Illuminate\Support\Facades\DB::table('online_delivery_partners')->where('status', 1)->orderBy('name')->get(['id', 'name']) : collect();
    $odVal = fn ($k) => old('online_details.' . $k, $OD::toText($od, $k));
@endphp
@if($odReady)
<div class="card border-0 shadow-sm rounded-4 mt-4">
    <div class="card-header bg-white border-bottom-0 py-3">
        <h5 class="fw-bold mb-0 text-primary"><i class="fas fa-laptop me-2"></i>Online programme page</h5>
        <div class="small text-muted mt-1">For online programmes: shown on the programme page of the website. Official facts only, in our own words. One item per line; parts separated by " | ".</div>
    </div>
    <div class="card-body p-4">
        <input type="hidden" name="online_details_form" value="1">
        <div class="row g-3">
            <div class="col-md-4">
                <label class="form-label fw-bold">Delivered with (partner)</label>
                <select name="delivery_partner_id" class="form-select">
                    <option value="">The university itself</option>
                    @foreach($odPartners as $p)<option value="{{ $p->id }}" @selected((string) old('delivery_partner_id', $organisationCourse->delivery_partner_id) === (string) $p->id)>{{ $p->name }}</option>@endforeach
                </select>
                <div class="form-text"><a href="{{ route('admin.online-delivery-partners.index') }}" target="_blank" rel="noopener">Manage delivery partners</a></div>
            </div>
            <div class="col-md-8">
                <label class="form-label fw-bold">{{ $OD::TEXTS['delivery_note'] }}</label>
                <input name="online_details[delivery_note]" class="form-control" value="{{ $odVal('delivery_note') }}" maxlength="500">
            </div>
            @foreach(['credits', 'live_hours', 'learning_mode', 'exam_mode', 'next_batch', 'checked'] as $k)
                <div class="col-md-4">
                    <label class="form-label fw-bold">{{ $OD::TEXTS[$k] }}</label>
                    <input name="online_details[{{ $k }}]" class="form-control" value="{{ $odVal($k) }}" maxlength="300">
                </div>
            @endforeach
            @foreach(['highlights', 'approvals'] as $k)
                <div class="col-md-6"><label class="form-label fw-bold">{{ $OD::LISTS[$k] }}</label><textarea name="online_details[{{ $k }}]" class="form-control" rows="4">{{ $odVal($k) }}</textarea></div>
            @endforeach
            <div class="col-12"><label class="form-label fw-bold">{{ $OD::ROWS['terms'][0] }}</label><textarea name="online_details[terms]" class="form-control font-monospace small" rows="6">{{ $odVal('terms') }}</textarea></div>
            <div class="col-12"><label class="form-label fw-bold">{{ $OD::ROWS['specialisations'][0] }}</label><textarea name="online_details[specialisations]" class="form-control font-monospace small" rows="5">{{ $odVal('specialisations') }}</textarea></div>
            @foreach(['skills', 'tools', 'career_roles', 'recruiters', 'services', 'admission_steps'] as $k)
                <div class="col-md-6"><label class="form-label fw-bold">{{ $OD::LISTS[$k] }}</label><textarea name="online_details[{{ $k }}]" class="form-control" rows="4">{{ $odVal($k) }}</textarea></div>
            @endforeach
            @foreach(['certificate', 'refund_policy'] as $k)
                <div class="col-md-6"><label class="form-label fw-bold">{{ $OD::TEXTS[$k] }}</label><textarea name="online_details[{{ $k }}]" class="form-control" rows="3">{{ $odVal($k) }}</textarea></div>
            @endforeach
            <div class="col-md-6"><label class="form-label fw-bold">{{ $OD::ROWS['faculty'][0] }}</label><textarea name="online_details[faculty]" class="form-control" rows="5">{{ $odVal('faculty') }}</textarea></div>
            <div class="col-md-6"><label class="form-label fw-bold">{{ $OD::ROWS['related'][0] }}</label><textarea name="online_details[related]" class="form-control" rows="5">{{ $odVal('related') }}</textarea></div>
            <div class="col-12"><label class="form-label fw-bold">{{ $OD::ROWS['faqs'][0] }}</label><textarea name="online_details[faqs]" class="form-control" rows="5">{{ $odVal('faqs') }}</textarea></div>
            <div class="col-12"><label class="form-label fw-bold">{{ $OD::LISTS['sources'] }}</label><textarea name="online_details[sources]" class="form-control" rows="3">{{ $odVal('sources') }}</textarea></div>
        </div>
    </div>
</div>
@endif
