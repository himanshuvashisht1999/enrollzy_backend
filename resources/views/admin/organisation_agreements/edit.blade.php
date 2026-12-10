@extends('admin.layouts.master')

@section('title', 'Edit agreement: ' . $agreement->title)

@section('content')
<div class="container-fluid">
    @include('admin.partials.org_breadcrumb', ['bcOrg' => $organisation, 'bcHere' => 'agreements'])
    <div class="d-flex flex-wrap justify-content-between align-items-center gap-2 mb-3">
        <div>
            <h4 class="mb-0 fw-bold">Edit {{ $agreement->typeLabel() }}</h4>
            <div class="text-muted small">{{ $organisation->name }} · official use only</div>
        </div>
        <a href="{{ route('admin.agreements.organisation', $organisation->id) }}" class="btn btn-secondary btn-sm">Back to agreements</a>
    </div>
    @if ($errors->any())
        <div class="alert alert-danger"><ul class="mb-0">@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>
    @endif
    <div class="card border-0 shadow-sm rounded-4">
        <div class="card-body">
            <form method="POST" action="{{ route('admin.agreements.update', $agreement->id) }}" enctype="multipart/form-data">
                @csrf @method('PUT')
                @include('admin.organisation_agreements._form', ['agreement' => $agreement])
                <div class="mt-3"><button class="btn btn-primary"><i class="fas fa-save me-1"></i> Save changes</button></div>
            </form>
        </div>
    </div>
</div>
@endsection
