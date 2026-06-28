<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class BookingLog extends Model
{
    use HasFactory;
    protected $table = 'booking_logs';

    public $timestamps = true;
    const UPDATED_AT = null;

    protected $fillable = [
        'booking_id',
        'event_id',
        'user_id',
        'action',
        'description',
        'old_values',
        'new_values',
        'edited_columns',
    ];

    protected $casts = [
        'old_values' => 'array',
        'new_values' => 'array',
        'edited_columns' => 'array',
        'created_at' => 'datetime',
    ];

    public function booking()
    {
        return $this->belongsTo(Booking::class);
    }

    public function event()
    {
        return $this->belongsTo(Event::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}
