<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\HasMany;

class Schedule extends Model
{
    protected $fillable = [
        'game_name',
        'day',
        'date',
        'start_time',
        'end_time',
        'notes',
        'reminders',
        'owner_id',
    ];

    protected $casts = [
        'reminders' => 'array',
        'date' => 'date:Y-m-d',
    ];

    /**
     * Get the change requests associated with this schedule.
     */
    public function changeRequests(): HasMany
    {
        return $this->hasMany(ChangeRequest::class);
    }
}
