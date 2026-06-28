<?php

namespace App\Repositories;

use App\Models\Booking;
use App\Models\BookingSeat;

class BookingRepository
{
    public function create(array $data): Booking
    {
        return Booking::create($data);
    }

    public function lockByUserAndEvent(int $userId, int $eventId): ?Booking
    {
        return Booking::query()
            ->where('user_id', $userId)
            ->where('event_id', $eventId)
            ->lockForUpdate()
            ->first();
    }

    public function lockByIdAndUser(int $bookingId, int $userId): ?Booking
    {
        return Booking::query()
            ->with('event:id,status,event_start_at,event_end_at')
            ->whereKey($bookingId)
            ->where('user_id', $userId)
            ->lockForUpdate()
            ->first();
    }

    public function listForUser(int $userId, ?string $status = null)
    {
        $query = Booking::query()
            ->with([
                'event:id,title,description,location,event_start_at,event_end_at,registration_deadline,total_seats,available_seats,price,status,created_by',
                'payment',
                'activeBookingSeats:id,booking_id,seat_id,status,cancelled_at',
                'activeBookingSeats.seat:id,event_id,seat_number,status',
            ])
            ->where('user_id', $userId)
            ->orderByDesc('booking_date');

        if ($status) {
            $query->where('status', $status);
        }

        return $query->get();
    }

    public function findDetailedById(int $bookingId): Booking
    {
        return Booking::query()
            ->with([
                'user:id,full_name,email,phone_number',
                'event:id,title,description,location,event_start_at,event_end_at,registration_deadline,total_seats,available_seats,price,status,created_by',
                'payment',
                'payments:id,booking_id,amount,payment_method,paid_at',
                'activeBookingSeats:id,booking_id,seat_id,status,cancelled_at',
                'activeBookingSeats.seat:id,event_id,seat_number,status',
                'bookingSeats:id,booking_id,seat_id,status,cancelled_at',
                'bookingSeats.seat:id,event_id,seat_number,status',
            ])
            ->findOrFail($bookingId);
    }

    public function getEventParticipants(int $eventId)
    {
        return Booking::query()
            ->with([
                'user:id,full_name,email,phone_number',
                'payment',
            ])
            ->where('event_id', $eventId)
            ->where('status', 'booked')
            ->where('booked_seats_count', '>', 0)
            ->orderBy('booking_date')
            ->get([
                'id',
                'event_id',
                'user_id',
                'status',
                'booked_seats_count',
                'booking_date',
                'payment_date',
                'paid_amount',
            ]);
    }

    public function getActiveSeatsForBooking(int $bookingId)
    {
        return BookingSeat::query()
            ->with('seat:id,event_id,seat_number,status')
            ->where('booking_id', $bookingId)
            ->where('status', 'booked')
            ->orderBy('seat_id')
            ->get();
    }

//     public function getActiveSeatsForBooking(int $bookingId)
// {
//     return \App\Models\BookingSeat::query()
//         ->with('seat:id,event_id,seat_number,status')
//         ->where('booking_id', $bookingId)
//         ->where('status', 'booked')
//         ->get()
//         ->map(fn ($bookingSeat) => $bookingSeat->seat)
//         ->filter()
//         ->values();
// }
    public function findByIdForAdmin(int $bookingId): Booking
    {
        return Booking::query()
            ->with([
                'user:id,full_name,email,phone_number',
                'event:id,title,location,event_start_at,event_end_at,status',
                'payment',
                'activeBookingSeats:id,booking_id,seat_id,status,cancelled_at',
                'activeBookingSeats.seat:id,event_id,seat_number,status',
            ])
            ->findOrFail($bookingId);
    }
}