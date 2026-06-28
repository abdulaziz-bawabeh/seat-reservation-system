<?php

namespace App\DTOs;

class BookingLogFilterDTO
{
    public function __construct(
        public ?int $bookingId = null,
        public ?int $eventId = null,
        public ?int $userId = null,
        public ?string $action = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            bookingId: isset($data['booking_id']) ? (int) $data['booking_id'] : null,
            eventId: isset($data['event_id']) ? (int) $data['event_id'] : null,
            userId: isset($data['user_id']) ? (int) $data['user_id'] : null,
            action: $data['action'] ?? null,
        );
    }
}