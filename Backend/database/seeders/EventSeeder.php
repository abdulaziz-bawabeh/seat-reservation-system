<?php

namespace Database\Seeders;

use App\Models\Event;
use App\Models\Seat;
use App\Models\User;
use Illuminate\Database\Seeder;

class EventSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::where('role', 'admin')->first();

        if (! $admin) {
            return;
        }

        $event1 = Event::create([
            'title' => 'Laravel Workshop',
            'description' => 'Backend workshop for Laravel',
            'location' => 'Hall A',
            'event_start_at' => now()->addDays(5)->setTime(10, 0),
            'event_end_at' => now()->addDays(5)->setTime(13, 0),
            'registration_deadline' => now()->addDays(4)->setTime(23, 59),
            'total_seats' => 10,
            'available_seats' => 10,
            'price' => 100,
            'status' => 'active',
            'created_by' => $admin->id,
        ]);

        $event2 = Event::create([
            'title' => 'Vue Frontend Session',
            'description' => 'Frontend training event',
            'location' => 'Hall B',
            'event_start_at' => now()->addDays(7)->setTime(9, 0),
            'event_end_at' => now()->addDays(7)->setTime(12, 0),
            'registration_deadline' => now()->addDays(6)->setTime(23, 59),
            'total_seats' => 8,
            'available_seats' => 8,
            'price' => 80,
            'status' => 'active',
            'created_by' => $admin->id,
        ]);

        $event3 = Event::create([
            'title' => 'Cancelled Conference',
            'description' => 'This event was cancelled',
            'location' => 'Main Hall',
            'event_start_at' => now()->addDays(10)->setTime(11, 0),
            'event_end_at' => now()->addDays(10)->setTime(14, 0),
            'registration_deadline' => now()->addDays(9)->setTime(23, 59),
            'total_seats' => 6,
            'available_seats' => 6,
            'price' => 50,
            'status' => 'cancelled',
            'created_by' => $admin->id,
        ]);

        $this->insertSeats($event1->id, 10);
        $this->insertSeats($event2->id, 8);
        $this->insertSeats($event3->id, 6);
    }

    private function insertSeats(int $eventId, int $totalSeats): void
    {
        $seats = [];
        $now = now();

        for ($i = 1; $i <= $totalSeats; $i++) {
            $seats[] = [
                'event_id' => $eventId,
                'seat_number' => 'S' . $i,
                'status' => 'available',
                'created_at' => $now,
                'updated_at' => $now,
            ];
        }

        Seat::insert($seats);
    }
}