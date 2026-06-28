<?php

namespace Database\Seeders;

use App\Models\Booking;
use App\Models\Event;
use App\Models\Payment;
use App\Models\Seat;
use App\Models\User;
use Illuminate\Database\Seeder;

class BookingSeeder extends Seeder
{
    public function run(): void
    {
        $user1 = User::where('email', 'user1@example.com')->first();
        $user2 = User::where('email', 'user2@example.com')->first();

        $event1 = Event::where('title', 'Laravel Workshop')->first();
        $event2 = Event::where('title', 'Vue Frontend Session')->first();

        if ($user1 && $event1) {
            Booking::updateOrCreate(
                [
                    'event_id' => $event1->id,
                    'user_id' => $user1->id,
                ],
                [
                    'status' => 'booked',
                    'booked_seats_count' => 2,
                    'booking_date' => now(),
                    'payment_date' => now(),
                    'paid_amount' => $event1->price * 2,
                ]
            );

            $booking = Booking::where('event_id', $event1->id)
                ->where('user_id', $user1->id)
                ->first();

            if ($booking) {
                Payment::updateOrCreate(
                    [
                        'booking_id' => $booking->id,
                    ],
                    [
                        'user_id' => $user1->id,
                        'event_id' => $event1->id,
                        'amount' => $event1->price * 2,
                        'payment_method' => 'mock_card',
                        'paid_at' => now(),
                    ]
                );
            }

            Seat::where('event_id', $event1->id)
                ->whereIn('seat_number', ['S1', 'S2'])
                ->update(['status' => 'booked']);

            $event1->update(['available_seats' => 8]);
        }

        if ($user2 && $event2) {
            Booking::updateOrCreate(
                [
                    'event_id' => $event2->id,
                    'user_id' => $user2->id,
                ],
                [
                    'status' => 'cancelled',
                    'booked_seats_count' => 0,
                    'booking_date' => now()->subDay(),
                    'payment_date' => null,
                    'paid_amount' => 0,
                ]
            );

            $seat3 = Seat::where('event_id', $event2->id)
                ->where('seat_number', 'S3')
                ->first();

            if ($seat3) {
                $seat3->update(['status' => 'available']);
            }
        }
    }
}