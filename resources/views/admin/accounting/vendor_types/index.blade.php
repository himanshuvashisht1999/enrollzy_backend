@extends('admin.layouts.master')

@section('title', 'Vendor Types')

{{-- 29 Nov 2026: Vendor Types master (VendorTypeController). A vendor's type is picked from this list on the vendor form. --}}
@section('content')
<div class="container-fluid px-4 py-3">
    <div class="d-flex justify-content-between align-items-center flex-wrap gap-2 mb-4">
        <div>
            <h3 class="fw-bold mb-1"><i class="fas fa-tags text-danger me-2"></i>Vendor Types</h3>
            <p class="text-muted small mb-0">The kinds of suppliers we pay (for example software, printing, marketing agency). Pick one on each vendor to group and filter them.</p>
        </div>
        <a href="{{ route('admin.accounting.parties.index', ['type' => 'vendor']) }}" class="btn btn-outline-secondary btn-sm">
            <i class="fas fa-truck me-1"></i> Vendors
        </a>
    </div>

    @if(session('success'))
        <div class="alert alert-success alert-dismissible fade show" role="alert">
            <i class="fas fa-check-circle me-1"></i> {{ session('success') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    @endif
    @if(session('error'))
        <div class="alert alert-danger alert-dismissible fade show" role="alert">
            <i class="fas fa-exclamation-triangle me-1"></i> {{ session('error') }}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    @endif
    @if($errors->any())
        <div class="alert alert-danger">
            <ul class="mb-0 ps-3">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul>
        </div>
    @endif

    <div class="row g-4">
        {{-- add / edit --}}
        <div class="col-lg-4">
            <div class="card border-0 shadow-sm rounded-3">
                <div class="card-header bg-white py-3">
                    <h6 class="fw-bold mb-0">{{ $editing ? 'Edit vendor type' : 'Add vendor type' }}</h6>
                </div>
                <div class="card-body">
                    <form method="POST" action="{{ $editing ? route('admin.accounting.vendor_types.update', $editing->id) : route('admin.accounting.vendor_types.store') }}">
                        @csrf
                        @if($editing) @method('PUT') @endif
                        <div class="mb-3">
                            <label class="form-label fw-bold">Name <span class="text-danger">*</span></label>
                            <input type="text" name="name" class="form-control" maxlength="100" required
                                   placeholder="e.g. Software & SaaS" value="{{ old('name', $editing->name ?? '') }}">
                        </div>
                        <div class="mb-3">
                            <label class="form-label fw-bold">Description</label>
                            <input type="text" name="description" class="form-control" maxlength="255"
                                   placeholder="Optional note" value="{{ old('description', $editing->description ?? '') }}">
                        </div>
                        <div class="row g-3 mb-3">
                            <div class="col-6">
                                <label class="form-label fw-bold">Order</label>
                                <input type="number" name="sort_order" class="form-control" min="0" max="9999"
                                       value="{{ old('sort_order', $editing->sort_order ?? 0) }}">
                            </div>
                            <div class="col-6 d-flex align-items-end">
                                <div class="form-check form-switch mb-2">
                                    <input type="hidden" name="status" value="0">
                                    <input class="form-check-input" type="checkbox" name="status" value="1" id="vt_status"
                                           {{ old('status', $editing ? (int) $editing->status : 1) ? 'checked' : '' }}>
                                    <label class="form-check-label" for="vt_status">Active</label>
                                </div>
                            </div>
                        </div>
                        <div class="d-flex gap-2">
                            <button type="submit" class="btn btn-primary flex-grow-1">
                                <i class="fas fa-save me-1"></i> {{ $editing ? 'Save changes' : 'Add type' }}
                            </button>
                            @if($editing)
                                <a href="{{ route('admin.accounting.vendor_types.index') }}" class="btn btn-outline-secondary">Cancel</a>
                            @endif
                        </div>
                    </form>
                </div>
            </div>
        </div>

        {{-- list --}}
        <div class="col-lg-8">
            <div class="card border-0 shadow-sm rounded-3">
                <div class="card-body p-0">
                    <div class="table-responsive">
                        <table class="table table-hover align-middle mb-0">
                            <thead class="table-light small text-uppercase">
                                <tr>
                                    <th class="ps-3">Vendor type</th>
                                    <th class="text-center">Vendors</th>
                                    <th class="text-center">Order</th>
                                    <th class="text-center">Status</th>
                                    <th class="text-center">Actions</th>
                                </tr>
                            </thead>
                            <tbody>
                                @forelse($types as $t)
                                    <tr class="{{ $editing && $editing->id === $t->id ? 'table-warning' : '' }}">
                                        <td class="ps-3">
                                            <div class="fw-bold">{{ $t->name }}</div>
                                            @if($t->description)<div class="small text-muted">{{ $t->description }}</div>@endif
                                        </td>
                                        <td class="text-center">
                                            @if($t->vendors_count)
                                                <a href="{{ route('admin.accounting.parties.index', ['type' => 'vendor', 'vendor_type' => $t->id]) }}" class="text-decoration-none">{{ $t->vendors_count }}</a>
                                            @else
                                                <span class="text-muted">0</span>
                                            @endif
                                        </td>
                                        <td class="text-center">{{ $t->sort_order }}</td>
                                        <td class="text-center">
                                            <span class="badge {{ $t->status ? 'bg-success-subtle text-success' : 'bg-secondary-subtle text-secondary' }}">{{ $t->status ? 'Active' : 'Off' }}</span>
                                        </td>
                                        <td class="text-center">
                                            <div class="btn-group btn-group-sm">
                                                <a href="{{ route('admin.accounting.vendor_types.index', ['edit' => $t->id]) }}" class="btn btn-outline-primary" title="Edit"><i class="fas fa-edit"></i></a>
                                                <form action="{{ route('admin.accounting.vendor_types.destroy', $t->id) }}" method="POST" class="d-inline"
                                                      onsubmit="return confirm('Delete the vendor type {{ addslashes($t->name) }}?');">
                                                    @csrf
                                                    @method('DELETE')
                                                    <button type="submit" class="btn btn-outline-danger" title="{{ $t->vendors_count ? 'Used by vendors: switch it off instead' : 'Delete' }}" {{ $t->vendors_count ? 'disabled' : '' }}><i class="fas fa-trash"></i></button>
                                                </form>
                                            </div>
                                        </td>
                                    </tr>
                                @empty
                                    <tr>
                                        <td colspan="5" class="text-center py-5 text-muted">
                                            <i class="fas fa-tags fa-2x mb-2 d-block opacity-50"></i>
                                            No vendor types yet. Add the first one on the left.
                                        </td>
                                    </tr>
                                @endforelse
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection
