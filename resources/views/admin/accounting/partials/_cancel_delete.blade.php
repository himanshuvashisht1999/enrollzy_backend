{{-- 24 Nov 2026 (Phase 3): Delete (never-posted records) and Cancel (posted records: the entry is reversed).
     Params: $deleteUrl (or null), $cancelUrl (or null), $cancelLabel (optional) --}}
@if(!empty($deleteUrl))
    <form action="{{ $deleteUrl }}" method="POST" class="d-inline" onsubmit="return confirm('Delete this record? It was never posted, so the books do not change.');">
        @csrf @method('DELETE')
        <button type="submit" class="btn btn-outline-danger btn-sm"><i class="fas fa-trash me-1"></i> Delete</button>
    </form>
@endif
@if(!empty($cancelUrl))
    <form action="{{ $cancelUrl }}" method="POST" class="d-inline"
          onsubmit="var r = prompt('Why is this being cancelled? (its entry will be reversed)'); if (!r) return false; this.querySelector('[name=reason]').value = r; return true;">
        @csrf
        <input type="hidden" name="reason" value="">
        <button type="submit" class="btn btn-outline-danger btn-sm"><i class="fas fa-ban me-1"></i> {{ $cancelLabel ?? 'Cancel' }}</button>
    </form>
@endif
