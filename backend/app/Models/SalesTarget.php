<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Database\Eloquent\Relations\BelongsTo;

class SalesTarget extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'period',
        'period_start',
        'period_end',
        'target_amount',
        'achieved_amount',
    ];

    protected $casts = [
        'period_start' => 'date',
        'period_end' => 'date',
        'target_amount' => 'decimal:2',
        'achieved_amount' => 'decimal:2',
    ];

    /**
     * Get the user that owns the target
     */
    public function user(): BelongsTo
    {
        return $this->belongsTo(User::class);
    }

    /**
     * Get the pending amount
     */
    public function getPendingAmountAttribute(): float
    {
        return $this->target_amount - $this->achieved_amount;
    }

    /**
     * Get the achievement percentage
     */
    public function getAchievementPercentageAttribute(): float
    {
        if ($this->target_amount == 0) {
            return 0;
        }
        return ($this->achieved_amount / $this->target_amount) * 100;
    }
}
