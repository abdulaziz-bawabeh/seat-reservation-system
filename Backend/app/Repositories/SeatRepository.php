<?php

namespace App\Repositories;

use App\Models\Seat;

class SeatRepository
{
    public function bulkCreateForEvent(int $eventId, int $totalSeats): void
    {
        $rows = [];

        for ($i = 1; $i <= $totalSeats; $i++) {
            $rows[] = [
                'event_id' => $eventId,
                'seat_number' => (string) $i,
                'status' => 'available',
                'created_at' => now(),
                'updated_at' => now(),
            ];
        }

        Seat::insert($rows);
    }

    public function lockManyByIdsAndEvent(array $seatIds, int $eventId)
    {
        return Seat::query()
            ->where('event_id', $eventId)
            ->whereIn('id', $seatIds)
            ->lockForUpdate()
            ->get();
    }

    public function markManyBooked(array $seatIds): void
    {
        Seat::query()
            ->whereIn('id', $seatIds)
            ->update([
                'status' => 'booked',
                'updated_at' => now(),
            ]);
    }

    public function markManyAvailable(array $seatIds): void
    {
        Seat::query()
            ->whereIn('id', $seatIds)
            ->update([
                'status' => 'available',
                'updated_at' => now(),
            ]);
    }
}