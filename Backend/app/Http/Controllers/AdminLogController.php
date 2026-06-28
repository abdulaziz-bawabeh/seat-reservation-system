<?php

namespace App\Http\Controllers;

use App\DTOs\BookingLogFilterDTO;
use App\DTOs\EventLogFilterDTO;
use App\DTOs\LoginLogFilterDTO;
use App\Services\AdminLogService;
use Illuminate\Http\Request;

class AdminLogController extends Controller
{
    public function __construct(
        private AdminLogService $adminLogService
    ) {}

    public function eventLogs(Request $request)
    {
        $validated = $request->validate([
            'event_id' => 'nullable|exists:events,id',
            'performed_by' => 'nullable|exists:users,id',
            'action' => 'nullable|in:created,updated,deleted,registration_closed,ended,cancelled',
        ]);

        $dto = EventLogFilterDTO::fromArray($validated);
        $logs = $this->adminLogService->eventLogs($dto);

        return response()->json([
            'message' => 'Event logs fetched successfully',
            'logs' => $logs,
        ], 200);
    }

    public function bookingLogs(Request $request)
    {
        $validated = $request->validate([
            'booking_id' => 'nullable|exists:bookings,id',
            'event_id' => 'nullable|exists:events,id',
            'user_id' => 'nullable|exists:users,id',
            'action' => 'nullable|in:booking_created,booking_confirmed,booking_seats_cancelled,booking_cancelled,payment_success,payment_failed',
        ]);

        $dto = BookingLogFilterDTO::fromArray($validated);
        $logs = $this->adminLogService->bookingLogs($dto);

        return response()->json([
            'message' => 'Booking logs fetched successfully',
            'logs' => $logs,
        ], 200);
    }

    public function loginLogs(Request $request)
    {
        $validated = $request->validate([
            'user_id' => 'nullable|exists:users,id',
            'action' => 'nullable|in:login_success,login_failed,logout,two_factor_success,two_factor_failed',
            'email_attempted' => 'nullable|string',
        ]);

        $dto = LoginLogFilterDTO::fromArray($validated);
        $logs = $this->adminLogService->loginLogs($dto);

        return response()->json([
            'message' => 'Login logs fetched successfully',
            'logs' => $logs,
        ], 200);
    }
}