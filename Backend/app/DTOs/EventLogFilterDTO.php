<?php

namespace App\DTOs;

class EventLogFilterDTO
{
    public function __construct(
        public ?int $eventId = null,
        public ?int $performedBy = null,
        public ?string $action = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            eventId: isset($data['event_id']) ? (int) $data['event_id'] : null,
            performedBy: isset($data['performed_by']) ? (int) $data['performed_by'] : null,
            action: $data['action'] ?? null,
        );
    }
}