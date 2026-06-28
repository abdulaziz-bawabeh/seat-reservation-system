<?php

namespace App\Services;

use App\DTOs\CancelEventDTO;
use App\DTOs\CreateEventDTO;
use App\DTOs\ListEventsDTO;
use App\Models\Event;
use App\Models\User;
use App\Repositories\EventLogRepository;
use App\Repositories\EventRepository;
use App\Repositories\SeatRepository;
use Illuminate\Support\Carbon;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class EventAdminService
{
    public function __construct(
        private EventRepository $eventRepository,
        private SeatRepository $seatRepository,
        private EventLogRepository $eventLogRepository,
    ) {}

    public function index(ListEventsDTO $dto): array
    {
        $events = $this->eventRepository
            ->queryForAdmin($dto->status)
            ->get();

        $summary = $this->eventRepository->getStatusSummary();

        Log::channel('event_logs_file')->info('admin_events_index_read', [
            'filter_status' => $dto->status,
            'summary' => $summary,
           'events' => $events
    ->map(fn ($event) => $this->formatLogValues($event->getAttributes()))
    ->toArray(),
        ]);

        return [
            'filter_status' => $dto->status,
            'summary' => $summary,
            'events' => $events,
        ];
    }

    public function store(User $admin, CreateEventDTO $dto): Event
    {
        $this->ensureDatesAreValid($dto);

        return DB::transaction(function () use ($admin, $dto) {
            $event = $this->eventRepository->create([
                'title' => $dto->title,
                'description' => $dto->description,
                'location' => $dto->location,
                'event_start_at' => $dto->eventStartAt,
                'event_end_at' => $dto->eventEndAt,
                'registration_deadline' => $dto->registrationDeadline,
                'total_seats' => $dto->totalSeats,
                'available_seats' => $dto->totalSeats,
                'price' => $dto->price,
                'status' => 'active',
                'created_by' => $admin->id,
            ]);

            $this->seatRepository->bulkCreateForEvent($event->id, $dto->totalSeats);

            $logData = [
                'event_id' => $event->id,
                'performed_by' => $admin->id,
                'action' => 'created',
                'description' => 'Event created with seats.',
                'new_values' => $this->formatLogValues($event->getAttributes()),
                'edited_columns' => [
                    'title',
                    'description',
                    'location',
                    'event_start_at',
                    'event_end_at',
                    'registration_deadline',
                    'total_seats',
                    'available_seats',
                    'price',
                    'status',
                    'created_by',
                ],
            ];

            $this->eventLogRepository->create($logData);
            Log::channel('event_logs_file')->info('event_log_created', $logData);

            return $this->eventRepository->findDetailedById($event->id);
        });
    }

    public function cancel(CancelEventDTO $dto): Event
    {
        return DB::transaction(function () use ($dto) {
            $event = $this->eventRepository->lockById($dto->eventId);

            if ($event->status === 'cancelled') {
                throw ValidationException::withMessages([
                    'event' => ['Event is already cancelled.'],
                ]);
            }

            if ($event->status === 'ended') {
                throw ValidationException::withMessages([
                    'event' => ['Ended event cannot be cancelled.'],
                ]);
            }

            if ($this->eventRepository->hasActiveBookings($dto->eventId)) {
                throw ValidationException::withMessages([
                    'event' => ['You cannot cancel this event while users still have booked seats.'],
                ]);
            }

            $oldValues = [
                'status' => $event->status,
            ];

            $this->eventRepository->updateStatus($event, 'cancelled');

            $logData = [
                'event_id' => $event->id,
                'performed_by' => $dto->performedBy,
                'action' => 'cancelled',
                'description' => 'Event status changed to cancelled by admin.',
                'old_values' => $oldValues,
                'new_values' => [
                    'status' => 'cancelled',
                ],
                'edited_columns' => ['status'],
            ];

            $this->eventLogRepository->create($logData);
            Log::channel('event_logs_file')->info('event_log_created', $logData);

            return $this->eventRepository->findDetailedById($event->id);
        });
    }

    private function ensureDatesAreValid(CreateEventDTO $dto): void
    {
        $now = now();

        $startAt = Carbon::parse($dto->eventStartAt);
        $endAt = Carbon::parse($dto->eventEndAt);
        $registrationDeadline = Carbon::parse($dto->registrationDeadline);

        if ($startAt->lte($now)) {
            throw ValidationException::withMessages([
                'event_start_at' => ['The event start date must be in the future.'],
            ]);
        }

        if ($endAt->lte($now)) {
            throw ValidationException::withMessages([
                'event_end_at' => ['You cannot create an event that has already ended.'],
            ]);
        }

        if ($registrationDeadline->lt($now)) {
            throw ValidationException::withMessages([
                'registration_deadline' => ['The registration deadline cannot be in the past because registration would already be closed.'],
            ]);
        }
    }
    private function formatLogValues(array $values): array
{
    $dateFields = [
        'created_at',
        'updated_at',
        'deleted_at',
        'event_start_at',
        'event_end_at',
        'registration_deadline',
    ];

    foreach ($dateFields as $field) {
        if (!empty($values[$field])) {
            $values[$field] = Carbon::parse($values[$field])
                ->timezone(config('app.timezone'))
                ->format('Y-m-d H:i:s');
        }
    }

    return $values;
}
}