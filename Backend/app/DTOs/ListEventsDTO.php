<?php

namespace App\DTOs;

class ListEventsDTO
{
    public function __construct(
        public ?string $status = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            status: $data['status'] ?? null,
        );
    }
}