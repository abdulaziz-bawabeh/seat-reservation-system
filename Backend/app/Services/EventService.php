<?php

namespace App\Services;

use App\DTOs\ShowEventDTO;
use App\DTOs\UserEventHistoryDTO;
use App\Repositories\EventRepository;
use Illuminate\Support\Facades\Log;

class EventService
{
    public function __construct(
        private EventRepository $eventRepository,
    ) {}

    public function available()
    {
        $events = $this->eventRepository->getAvailableForUsers();

        Log::channel('event_logs_file')->info('available_events_read', [
            'events' => $events->toArray(),
        ]);

        return $events;
    }

    public function cancelledEvents()
    {
        $events = $this->eventRepository->getCancelledForUsers();

        Log::channel('event_logs_file')->info('cancelled_events_read', [
            'events' => $events->toArray(),
        ]);

        return $events;
    }

    public function myEventsByBookingStatus(UserEventHistoryDTO $dto)
    {
        $events = $this->eventRepository->getUserEventsByBookingStatus(
            $dto->userId,
            $dto->bookingStatus
        );

        Log::channel('event_logs_file')->info('user_events_by_booking_status_read', [
            'filters' => [
                'user_id' => $dto->userId,
                'booking_status' => $dto->bookingStatus,
            ],
            'events' => $events->toArray(),
        ]);

        return $events;
    }

    public function show(ShowEventDTO $dto)
    {
        $event = $this->eventRepository->findPublicDetailedById($dto->eventId);

        Log::channel('event_logs_file')->info('event_details_read', [
            'event_id' => $dto->eventId,
            'event' => $event?->toArray(),
        ]);

        return $event;
    }
}