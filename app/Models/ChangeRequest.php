<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class ChangeRequest extends Model
{
    protected $fillable = [
        'schedule_id',
        'old_start_time',
        'new_start_time',
        'old_end_time',
        'new_end_time',
        'old_day',
        'new_day',
        'old_date',
        'new_date',
        'requested_by',
        'reason',
        'status',
        'reviewed_by',
        'reviewed_at',
    ];

    protected $casts = [
        'reviewed_at' => 'datetime',
        'old_date' => 'date:Y-m-d',
        'new_date' => 'date:Y-m-d',
    ];

    /**
     * Get the schedule that owns the change request.
     */
    public function schedule(): BelongsTo
    {
        return $this->belongsTo(Schedule::class);
    }

    /**
     * Helpers to check what changed.
     */
    public function hasTimeChange(): bool
    {
        return $this->old_start_time !== $this->new_start_time || $this->old_end_time !== $this->new_end_time;
    }

    public function hasDayChange(): bool
    {
        return $this->old_day !== $this->new_day;
    }

    public function hasDateChange(): bool
    {
        return $this->old_date !== $this->new_date;
    }
}
