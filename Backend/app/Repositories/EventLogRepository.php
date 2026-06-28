<?php

namespace App\Repositories;

use App\DTOs\EventLogFilterDTO;
use App\Models\EventLog;

class EventLogRepository
{
    public function create(array $data): EventLog
    {
        return EventLog::create($data);
    }

    public function listForAdmin(EventLogFilterDTO $dto)
    {
        $query = EventLog::query()
            ->with([
                'event:id,title',
                'performer:id,full_name,email',
            ])
            ->orderByDesc('id');

        if ($dto->eventId) {
            $query->where('event_id', $dto->eventId);
        }

        if ($dto->performedBy) {
            $query->where('performed_by', $dto->performedBy);
        }

        if ($dto->action) {
            $query->where('action', $dto->action);
        }

        return $query->get();
    }
}