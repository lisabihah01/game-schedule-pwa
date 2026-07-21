<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class ActivityLog extends Model
{
    protected $fillable = [
        'username',
        'action',
        'description',
        'schedule_id',
        'game_name',
        'datetime',
    ];

    protected $casts = [
        'datetime' => 'datetime',
    ];

    /**
     * Action icons for display.
     */
    public function getActionIconAttribute(): string
    {
        switch ($this->action) {
            case 'created':
                return '➕';
            case 'updated':
                return '✏️';
            case 'deleted':
                return '🗑️';
            case 'accepted':
                return '✅';
            case 'rejected':
                return '❌';
            case 'requested':
                return '📝';
            default:
                return '📋';
        }
    }
}
