<?php

namespace App\Services;

use App\DTOs\BookingLogFilterDTO;
use App\DTOs\EventLogFilterDTO;
use App\DTOs\LoginLogFilterDTO;
use App\Repositories\BookingLogRepository;
use App\Repositories\EventLogRepository;
use App\Repositories\LoginLogRepository;
use Illuminate\Support\Facades\Log;

class AdminLogService
{
    public function __construct(
        private EventLogRepository $eventLogRepository,
        private BookingLogRepository $bookingLogRepository,
        private LoginLogRepository $loginLogRepository,
    ) {}

    public function eventLogs(EventLogFilterDTO $dto)
    {
        $logs = $this->eventLogRepository->listForAdmin($dto);

        Log::channel('event_logs_file')->info('event_logs_read', [
            'filters' => [
                'event_id' => $dto->eventId,
                'performed_by' => $dto->performedBy,
                'action' => $dto->action,
            ],
            'logs' => $logs->toArray(),
        ]);

        return $logs;
    }

    public function bookingLogs(BookingLogFilterDTO $dto)
    {
        $logs = $this->bookingLogRepository->listLogsForAdmin($dto);

        Log::channel('booking_logs_file')->info('booking_logs_read', [
            'filters' => [
                'booking_id' => $dto->bookingId,
                'event_id' => $dto->eventId,
                'user_id' => $dto->userId,
                'action' => $dto->action,
            ],
            'logs' => $logs->toArray(),
        ]);

        return $logs;
    }

    public function loginLogs(LoginLogFilterDTO $dto)
    {
        $logs = $this->loginLogRepository->listForAdmin($dto);

        Log::channel('login_logs_file')->info('login_logs_read', [
            'filters' => [
                'user_id' => $dto->userId,
                'action' => $dto->action,
                'email_attempted' => $dto->emailAttempted,
            ],
            'logs' => $logs->toArray(),
        ]);

        return $logs;
    }
}