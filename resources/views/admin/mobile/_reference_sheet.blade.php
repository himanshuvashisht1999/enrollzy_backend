{{-- 30 Nov 2026 (owner): "Add reference" on the phone - a sheet over the page (the status form underneath stays as typed).
     Name + number required, the rest optional. Saves to LeadReferenceController::store (JSON). Needs $refFor = student id. --}}
@if(\App\Support\Calling\LeadReferences::ready())
<button type="button" class="btn btn-ghost" style="width:100%;background:#ecfdf5;color:#047857{{ $refBtnStyle ?? '' }}" onclick="ezRefOpen()">@include('admin.mobile._icon', ['i' => 'team', 's' => 18]) Add reference from this student</button>

<div id="ezRef" style="display:none;position:fixed;inset:0;z-index:200;background:rgba(15,23,42,.45)" onclick="if (event.target === this) ezRefClose()">
    <div style="position:absolute;left:0;right:0;bottom:0;max-height:92vh;overflow:auto;background:#fff;border-radius:22px 22px 0 0;padding:18px 16px 22px;box-shadow:0 -10px 30px rgba(0,0,0,.15)">
        <div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:12px">
            <b style="font-size:17px">Add reference</b>
            <button type="button" onclick="ezRefClose()" style="border:0;background:#f1f5f9;border-radius:12px;width:36px;height:36px;font-size:20px;line-height:1">×</button>
        </div>
        <p class="small muted" style="margin:-4px 0 12px">Someone this student knows. They become a new lead in your list; the student gets a commission if they take admission.</p>
        @php
            $refFields = [
                ['name', 'Name', 'text', true, ''], ['phone', 'Number', 'tel', true, '10-digit mobile'], ['dob', 'D.o.b', 'date', false, ''],
                ['email', 'Email', 'email', false, ''], ['place', 'Place', 'text', false, 'City / town'],
                ['grad_course', 'Graduation course', 'text', false, 'e.g. B.Com'], ['grad_college', 'Graduation college', 'text', false, ''],
                ['course_interest', 'Course interested in', 'text', false, 'e.g. Online MBA'],
            ];
        @endphp
        @foreach($refFields as [$k, $l, $type, $req, $ph])
            <div style="margin-bottom:11px">
                <label style="display:block;font-size:13px;font-weight:800;margin-bottom:5px">{{ $l }} @if($req)<em style="color:var(--bad);font-style:normal">*</em>@else<small class="muted" style="font-weight:600">(optional)</small>@endif</label>
                <input data-ezref="{{ $k }}" type="{{ $type }}" placeholder="{{ $ph }}" maxlength="255" @if($type === 'date') max="{{ now()->format('Y-m-d') }}" @endif @if($type === 'tel') inputmode="numeric" @endif
                    style="width:100%;border:1.5px solid var(--line);border-radius:14px;padding:12px 13px;font:inherit;font-size:15px;background:#fff;color:var(--ink)">
            </div>
        @endforeach
        <button type="button" id="ezRefSave" class="btn" style="width:100%;background:#059669;color:#fff;margin-top:4px" onclick="ezRefSave()">Save reference</button>
    </div>
</div>

@push('js')
<script>
(function () {
    var url = @json(route('admin.calling-app.references.store', $refFor));
    function box() { return document.getElementById('ezRef'); }
    window.ezRefOpen = function () { box().style.display = 'block'; setTimeout(function () { var i = box().querySelector('[data-ezref=name]'); if (i) i.focus(); }, 60); };
    window.ezRefClose = function () { box().style.display = 'none'; };
    window.ezRefSave = function () {
        var data = {};
        box().querySelectorAll('[data-ezref]').forEach(function (i) { data[i.getAttribute('data-ezref')] = i.value.trim(); });
        if (!data.name) { toast('Enter the name.', 'bad'); return; }
        if (data.phone.replace(/\D/g, '').length < 10) { toast('Enter the 10-digit number.', 'bad'); return; }
        var b = document.getElementById('ezRefSave'); b.disabled = true;
        fetch(url, {method: 'POST', headers: {'X-CSRF-TOKEN': EZ.csrf, 'Accept': 'application/json', 'Content-Type': 'application/json'}, body: JSON.stringify(data)})
            .then(function (r) { return r.json(); })
            .then(function (d) {
                b.disabled = false;
                if (!d.ok) { toast(d.message || 'Not saved.', 'bad'); return; }
                box().querySelectorAll('[data-ezref]').forEach(function (i) { i.value = ''; });
                ezRefClose(); toast(d.message, 'ok');
            })
            .catch(function () { b.disabled = false; toast('No internet. Try again.', 'bad'); });
    };
})();
</script>
@endpush
@endif
