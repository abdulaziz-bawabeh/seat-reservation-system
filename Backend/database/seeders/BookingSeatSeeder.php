<?php

namespace Database\Seeders;

use App\Models\Booking;
use App\Models\BookingSeat;
use App\Models\Event;
use App\Models\Seat;
use App\Models\User;
use Illuminate\Database\Seeder;

class BookingSeatSeeder extends Seeder
{
    public function run(): void
    {
        $user1 = User::where('email', 'user1@example.com')->first();
        $user2 = User::where('email', 'user2@example.com')->first();

        $event1 = Event::where('title', 'Laravel Workshop')->first();
        $event2 = Event::where('title', 'Vue Frontend Session')->first();

        if ($user1 && $event1) {
            $booking1 = Booking::where('user_id', $user1->id)
                ->where('event_id', $event1->id)
                ->first();

            $seat1 = Seat::where('event_id', $event1->id)
                ->where('seat_number', 'S1')
                ->first();

            $seat2 = Seat::where('event_id', $event1->id)
                ->where('seat_number', 'S2')
                ->first();

            if ($booking1 && $seat1) {
                BookingSeat::updateOrCreate(
                    [
                        'booking_id' => $booking1->id,
                        'seat_id' => $seat1->id,
                    ],
                    [
                        'status' => 'booked',
                        'cancelled_at' => null,
                    ]
                );
            }

            if ($booking1 && $seat2) {
                BookingSeat::updateOrCreate(
                    [
                        'booking_id' => $booking1->id,
                        'seat_id' => $seat2->id,
                    ],
                    [
                        'status' => 'booked',
                        'cancelled_at' => null,
                    ]
                );
            }
        }

        if ($user2 && $event2) {
            $booking2 = Booking::where('user_id', $user2->id)
                ->where('event_id', $event2->id)
                ->first();

            $seat3 = Seat::where('event_id', $event2->id)
                ->where('seat_number', 'S3')
                ->first();

            if ($booking2 && $seat3) {
                BookingSeat::updateOrCreate(
                    [
                        'booking_id' => $booking2->id,
                        'seat_id' => $seat3->id,
                    ],
                    [
                        'status' => 'cancelled',
                        'cancelled_at' => now()->subHours(12),
                    ]
                );
            }
        }
    }
}