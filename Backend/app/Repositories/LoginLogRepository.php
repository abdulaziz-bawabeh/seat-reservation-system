<?php

namespace App\Repositories;

use App\DTOs\LoginLogFilterDTO;
use App\Models\LoginLog;

class LoginLogRepository
{
    public function create(array $data): LoginLog
    {
        return LoginLog::create($data);
    }

    public function listForAdmin(LoginLogFilterDTO $dto)
    {
        $query = LoginLog::with([
            'user:id,full_name,email',
        ])->orderByDesc('id');

        if ($dto->userId) {
            $query->where('user_id', $dto->userId);
        }

        if ($dto->action) {
            $query->where('action', $dto->action);
        }

        if ($dto->emailAttempted) {
            $query->where('email_attempted', 'like', '%' . $dto->emailAttempted . '%');
        }

        return $query->get();
    }
}