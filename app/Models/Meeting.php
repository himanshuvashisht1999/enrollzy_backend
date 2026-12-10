<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\SoftDeletes;

class Meeting extends Model
{
    use HasFactory, SoftDeletes;

    protected $table = 'meetings';
    protected $guarded = ['id'];
    protected $dates = ['deleted_at', 'meeting_date'];

    public function project()
    {
        return $this->belongsTo(Project::class, 'project_id');
    }

    public function creator()
    {
        return $this->belongsTo(Admin::class, 'created_by');
    }

    public function participants()
    {
        return $this->hasMany(MeetingParticipant::class, 'meeting_id');
    }

    // The pages say agenda / minutes / meeting_url; the table stores description / minutes_of_meeting / meeting_link.
    public function getAgendaAttribute()
    {
        return $this->attributes['description'] ?? null;
    }

    public function getMinutesAttribute()
    {
        return $this->attributes['minutes_of_meeting'] ?? null;
    }

    public function getMeetingUrlAttribute()
    {
        $url = $this->attributes['meeting_link'] ?? null;
        // only web links are shown as a button (never javascript: or other schemes)
        return ($url && preg_match('~^https?://~i', $url)) ? $url : null;
    }

    public function internalParticipants()
    {
        return $this->belongsToMany(Admin::class, 'meeting_participants', 'meeting_id', 'user_id')
            ->withPivot(['response', 'attended'])
            ->withTimestamps();
    }
}
