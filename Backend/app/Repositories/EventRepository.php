<?php

namespace App\Repositories;

use App\Models\Booking;
use App\Models\Event;
use Illuminate\Database\Eloquent\Builder;

class EventRepository
{
    public function getAvailableForUsers()
    {
        return Event::query()
            ->where('status', 'active')
            ->where('registration_deadline', '>=', now())
            ->where('available_seats', '>', 0)
            ->orderBy('event_start_at')
            ->get();
    }

    public function getCancelledForUsers()
    {
        return Event::query()
            ->where('status', 'cancelled')
            ->orderByDesc('event_start_at')
            ->get();
    }

    public function getUserEventsByBookingStatus(int $userId, string $bookingStatus)
    {
        return Event::query()
            ->whereHas('bookings', function ($query) use ($userId, $bookingStatus) {
                $query->where('user_id', $userId)
                    ->where('status', $bookingStatus);
            })
            ->orderByDesc('event_start_at')
            ->get();
    }

    public function findPublicDetailedById(int $eventId): Event
    {
        return Event::query()
            ->with([
                'seats' => fn ($q) => $q->orderByRaw('CAST(seat_number AS UNSIGNED) ASC')->orderBy('seat_number'),
            ])
            ->findOrFail($eventId);
    }

    public function queryForAdmin(?string $status = null): Builder
    {
        $query = Event::query()
            ->with('creator:id,full_name,email')
            ->orderByDesc('id');

        if ($status) {
            $query->where('status', $status);
        }

        return $query;
    }

    public function getStatusSummary(): array
    {
        $base = Event::query();

        return [
            'active' => (clone $base)->where('status', 'active')->count(),
            'registration_closed' => (clone $base)->where('status', 'registration_closed')->count(),
            'ended' => (clone $base)->where('status', 'ended')->count(),
            'cancelled' => (clone $base)->where('status', 'cancelled')->count(),
        ];
    }

    public function create(array $data): Event
    {
        return Event::create($data);
    }

    public function findDetailedById(int $eventId): Event
    {
        return Event::query()
            ->with([
                'creator:id,full_name,email',
                'seats' => fn ($q) => $q->orderByRaw('CAST(seat_number AS UNSIGNED) ASC')->orderBy('seat_number'),
            ])
            ->findOrFail($eventId);
    }

    public function lockById(int $eventId): Event
    {
        return Event::query()
            ->whereKey($eventId)
            ->lockForUpdate()
            ->firstOrFail();
    }

    public function updateStatus(Event $event, string $status): Event
    {
        $event->update(['status' => $status]);

        return $event->refresh();
    }

    public function decrementAvailableSeatsBy(Event $event, int $count): void
    {
        $event->decrement('available_seats', $count);
        $event->refresh();
    }

    public function incrementAvailableSeatsBy(Event $event, int $count): void
    {
        $event->increment('available_seats', $count);
        $event->refresh();
    }

    public function hasActiveBookings(int $eventId): bool
    {
        return Booking::query()
            ->where('event_id', $eventId)
            ->where('status', 'booked')
            ->where('booked_seats_count', '>', 0)
            ->exists();
    }

    public function getParticipantEventsForAdmin()
    {
        return Event::query()
            ->whereIn('status', ['active', 'registration_closed'])
            ->withCount([
                'bookings as participants_count' => function ($q) {
                    $q->where('status', 'booked')
                        ->where('booked_seats_count', '>', 0);
                }
            ])
            ->withSum([
                'bookings as reserved_seats_count' => function ($q) {
                    $q->where('status', 'booked')
                        ->where('booked_seats_count', '>', 0);
                }
            ], 'booked_seats_count')
            ->orderBy('event_start_at')
            ->get();
    }
}