<?php

namespace App\Repositories;

use App\DTOs\BookingLogFilterDTO;
use App\Models\BookingLog;

class BookingLogRepository
{
    public function create(array $data): BookingLog
    {
        return BookingLog::create($data);
    }

    public function listLogsForAdmin(BookingLogFilterDTO $dto)
    {
        $query = BookingLog::query()
            ->with([
                'event:id,title',
                'user:id,full_name,email',
                'booking:id,status',
            ])
            ->orderByDesc('id');

        if ($dto->bookingId) {
            $query->where('booking_id', $dto->bookingId);
        }

        if ($dto->eventId) {
            $query->where('event_id', $dto->eventId);
        }

        if ($dto->userId) {
            $query->where('user_id', $dto->userId);
        }

        if ($dto->action) {
            $query->where('action', $dto->action);
        }

        return $query->get();
    }
}