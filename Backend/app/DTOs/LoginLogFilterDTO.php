<?php

namespace App\DTOs;

class LoginLogFilterDTO
{
    public function __construct(
        public ?int $userId = null,
        public ?string $action = null,
        public ?string $emailAttempted = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(
            userId: isset($data['user_id']) ? (int) $data['user_id'] : null,
            action: $data['action'] ?? null,
            emailAttempted: $data['email_attempted'] ?? null,
        );
    }
}