<?php

namespace App\DTOs;

class CancelEventDTO
{
    public function __construct(
        public int $eventId,
        public int $performedBy,
    ) {}

    public static function fromValues(int $eventId, int $performedBy): self
    {
        return new self(
            eventId: $eventId,
            performedBy: $performedBy,
        );
    }
}