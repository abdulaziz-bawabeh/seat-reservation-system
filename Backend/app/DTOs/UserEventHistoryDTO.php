<?php

namespace App\DTOs;

class UserEventHistoryDTO
{
    public function __construct(
        public int $userId,
        public string $bookingStatus,
    ) {}

    public static function fromValues(int $userId, string $bookingStatus): self
    {
        return new self(
            userId: $userId,
            bookingStatus: $bookingStatus,
        );
    }
}