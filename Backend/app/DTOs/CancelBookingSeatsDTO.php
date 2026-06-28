<?php

namespace App\DTOs;

class CancelBookingSeatsDTO
{
    public function __construct(
        public int $bookingId,
        public int $userId,
        public array $seatIds,
    ) {}

    public static function fromValues(int $bookingId, int $userId, array $seatIds): self
    {
        return new self(
            bookingId: $bookingId,
            userId: $userId,
            seatIds: array_map('intval', $seatIds),
        );
    }
}