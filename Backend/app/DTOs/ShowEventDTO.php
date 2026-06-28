<?php

namespace App\DTOs;

class ShowEventDTO
{
    public function __construct(
        public int $eventId,
    ) {}

    public static function fromValue(int $eventId): self
    {
        return new self(
            eventId: $eventId,
        );
    }
}