<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

/** 6 Dec 2026: one file of a company document, on the private disk ('local' = storage/app/.private/company-docs/{document}/...). */
class CompanyDocumentFile extends Model
{
    use SoftDeletes;

    public const KINDS = [
        'document' => 'Document', 'notice' => 'Notice', 'agenda' => 'Agenda', 'minutes' => 'Minutes (signed)',
        'attendance' => 'Attendance sheet', 'resolution' => 'Resolution', 'certificate' => 'Certificate', 'challan' => 'Challan / receipt',
        'draft' => 'Draft', 'other' => 'Other',
    ];

    protected $fillable = ['document_id', 'kind', 'path', 'original_name', 'mime', 'size', 'uploaded_by'];

    public function document()
    {
        return $this->belongsTo(CompanyDocument::class, 'document_id');
    }

    public function uploader()
    {
        return $this->belongsTo(Admin::class, 'uploaded_by');
    }

    public function kindLabel(): string
    {
        return self::KINDS[$this->kind] ?? ucfirst((string) $this->kind);
    }

    public function sizeLabel(): string
    {
        $b = (int) $this->size;
        return $b >= 1048576 ? number_format($b / 1048576, 1) . ' MB' : max(1, (int) round($b / 1024)) . ' KB';
    }

    public function viewable(): bool
    {
        return in_array($this->mime, ['application/pdf', 'image/jpeg', 'image/png'], true);
    }
}
