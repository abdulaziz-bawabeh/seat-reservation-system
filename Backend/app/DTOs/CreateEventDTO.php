<?php

namespace App\DTOs;

class CreateEventDTO
{
    public function __construct(
        public string $title,
        public ?string $description,
        public string $location,
        public string $eventStartAt,
        public string $eventEndAt,
        public string $registrationDeadline,
        public int $totalSeats,
        public int $price,
        public string $status = 'active',
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            title: (string) $data['title'],
            description: $data['description'] ?? null,
            location: (string) $data['location'],
            eventStartAt: (string) $data['event_start_at'],
            eventEndAt: (string) $data['event_end_at'],
            registrationDeadline: (string) $data['registration_deadline'],
            totalSeats: (int) $data['total_seats'],
            price: (int) $data['price'],
            status: 'active',
        );
    }
}