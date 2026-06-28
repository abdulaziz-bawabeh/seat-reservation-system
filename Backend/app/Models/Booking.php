<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Booking extends Model
{
    use HasFactory;

    protected $fillable = [
        'event_id',
        'user_id',
        'status',
        'booked_seats_count',
        'booking_date',
        'payment_date',
        'paid_amount',
    ];

    protected $casts = [
        'booking_date' => 'datetime',
        'payment_date' => 'datetime',
    ];

    public function event()
    {
        return $this->belongsTo(Event::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // أحدث دفعة فقط - للحفاظ على توافق الفرونت الحالي
    public function payment()
    {
        return $this->hasOne(Payment::class)->latestOfMany();
    }

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function bookingLogs()
    {
        return $this->hasMany(BookingLog::class);
    }

    public function bookingSeats()
    {
        return $this->hasMany(BookingSeat::class);
    }

    public function activeBookingSeats()
    {
        return $this->hasMany(BookingSeat::class)->where('status', 'booked');
    }

    public function seats()
    {
        return $this->belongsToMany(Seat::class, 'booking_seats')
            ->withPivot(['status', 'cancelled_at'])
            ->withTimestamps();
    }
}