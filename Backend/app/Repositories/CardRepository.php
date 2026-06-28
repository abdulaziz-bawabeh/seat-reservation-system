<?php

namespace App\Repositories;

use App\Models\MockCard;

class CardRepository
{
    public function lockActiveByUserId(int $userId): ?MockCard
    {
        return MockCard::query()
            ->where('user_id', $userId)
            ->where('status', 'active')
            ->lockForUpdate()
            ->first();
    }

    public function create(array $data): MockCard
    {
        return MockCard::create($data);
    }

    public function decreaseBalance(MockCard $card, int $amount): void
    {
        $card->decrement('balance', $amount);
        $card->refresh();
    }
}