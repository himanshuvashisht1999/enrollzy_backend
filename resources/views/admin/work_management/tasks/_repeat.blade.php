{{-- Repeat this task (RecurringTaskService). Shown on create / edit for main tasks; subtasks and copies never repeat.
     $rule: the task's TaskRecurrence or null. --}}
@php
    $rule = $rule ?? null;
    $active = $rule && $rule->status === 'active';
    $freq = old('repeat_frequency', $active ? $rule->frequency : '');
    $every = old('repeat_interval', $active ? $rule->interval : 1);
    $days = array_map('intval', (array) old('repeat_days', $active ? (array) $rule->days_of_week : []));
    $until = old('repeat_until', ($active && $rule->end_date) ? \Carbon\Carbon::parse($rule->end_date)->format('Y-m-d') : '');
@endphp
<div class="col-12 mt-3">
    <div class="border rounded-3 p-3 bg-light">
        <label class="form-label fw-semibold mb-2"><i class="fas fa-redo text-primary me-1"></i> Repeat this task</label>
        <div class="row g-2 align-items-end">
            <div class="col-md-4">
                <select name="repeat_frequency" id="wmRepeatFreq" class="form-select rounded-3">
                    <option value="" @selected($freq === '')>Does not repeat</option>
                    @foreach(\App\Services\WorkManagement\RecurringTaskService::FREQUENCIES as $k => $v)
                        <option value="{{ $k }}" @selected($freq === $k)>{{ $v }}</option>
                    @endforeach
                </select>
            </div>
            <div class="col-md-2 wm-repeat-on">
                <label class="form-label small text-muted mb-1">Every</label>
                <input type="number" name="repeat_interval" min="1" max="30" class="form-control rounded-3" value="{{ $every }}">
            </div>
            <div class="col-md-3 wm-repeat-on">
                <label class="form-label small text-muted mb-1">Until (optional)</label>
                <input type="date" name="repeat_until" class="form-control rounded-3" value="{{ $until }}">
            </div>
            <div class="col-12 wm-repeat-on wm-repeat-weekly">
                <label class="form-label small text-muted mb-1">On these days</label>
                <div class="d-flex flex-wrap gap-3">
                    @foreach([1 => 'Mon', 2 => 'Tue', 3 => 'Wed', 4 => 'Thu', 5 => 'Fri', 6 => 'Sat', 7 => 'Sun'] as $d => $n)
                        <label class="form-check-label"><input type="checkbox" class="form-check-input me-1" name="repeat_days[]" value="{{ $d }}" @checked(in_array($d, $days, true))>{{ $n }}</label>
                    @endforeach
                </div>
            </div>
        </div>
        <small class="text-muted d-block mt-2">A fresh copy of this task (same project, people, priority and checklist) appears at 6 am on each repeat date, starting then and due after the same number of days as this one.@if($active) Now: <b>{{ \App\Services\WorkManagement\RecurringTaskService::describe($rule) }}</b>@if($rule->next_run_at), next copy {{ \Carbon\Carbon::parse($rule->next_run_at)->format('d M Y') }}@endif.@endif</small>
    </div>
</div>
<script>
    (function () {
        var sel = document.getElementById('wmRepeatFreq');
        if (!sel) return;
        var sync = function () {
            document.querySelectorAll('.wm-repeat-on').forEach(function (el) { el.style.display = sel.value ? '' : 'none'; });
            document.querySelectorAll('.wm-repeat-weekly').forEach(function (el) { el.style.display = sel.value === 'weekly' ? '' : 'none'; });
        };
        sel.addEventListener('change', sync); sync();
    })();
</script>
