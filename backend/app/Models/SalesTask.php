<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SalesTask extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'kind',
        'lead_id',
        'meeting_id',
        'name',
        'email',
        'date',
        'time',
        'status',
        'notes',
        'attachments',
        'location',
        'agenda',
        'follow_up_task',
    ];

    protected $casts = [
        'date' => 'date',
        'time' => 'datetime:H:i',
        'attachments' => 'array',
    ];

    /**
     * Get the user that owns the task
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }
}
