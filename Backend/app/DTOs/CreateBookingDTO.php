<?php

namespace App\DTOs;

class CreateBookingDTO
{
    public function __construct(
        public int $eventId,
        public array $seatIds,
        public string $pin,
        public ?string $cardHolderName = null,
        public ?string $cardNumber = null,
        public ?string $brand = null,
        public ?int $expMonth = null,
        public ?int $expYear = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            eventId: (int) $data['event_id'],
            seatIds: array_map('intval', $data['seat_ids'] ?? []),
            pin: (string) $data['pin'],
            cardHolderName: $data['card_holder_name'] ?? null,
            cardNumber: $data['card_number'] ?? null,
            brand: $data['brand'] ?? null,
            expMonth: isset($data['exp_month']) ? (int) $data['exp_month'] : null,
            expYear: isset($data['exp_year']) ? (int) $data['exp_year'] : null,
        );
    }
}