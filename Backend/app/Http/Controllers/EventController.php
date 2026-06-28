<?php

namespace App\Http\Controllers;

use App\DTOs\ShowEventDTO;
use App\DTOs\UserEventHistoryDTO;
use App\Models\Event;
use App\Services\EventService;
use Illuminate\Http\Request;

class EventController extends Controller
{
    public function __construct(
        private EventService $eventService
    ) {}

    // عرض الأحداث المتاحة للحجز
    public function available()
    {
        $events = $this->eventService->available();

        return response()->json([
            'message' => 'Available events fetched successfully',
            'events' => $events,
        ], 200);
    }

    // عرض الأحداث التي ألغتها الإدارة
    public function cancelledEvents()
    {
        $events = $this->eventService->cancelledEvents();

        return response()->json([
            'message' => 'Cancelled events fetched successfully',
            'events' => $events,
        ], 200);
    }

    // عرض الأحداث التي حجزها المستخدم الحالي
    public function myBookedEvents(Request $request)
    {
        $dto = UserEventHistoryDTO::fromValues(
            userId: $request->user()->id,
            bookingStatus: 'booked',
        );

        $events = $this->eventService->myEventsByBookingStatus($dto);

        return response()->json([
            'message' => 'Booked events fetched successfully',
            'events' => $events,
        ], 200);
    }

    // عرض الأحداث التي ألغى المستخدم الحالي حجزه فيها
    public function myCancelledEvents(Request $request)
    {
        $dto = UserEventHistoryDTO::fromValues(
            userId: $request->user()->id,
            bookingStatus: 'cancelled',
        );

        $events = $this->eventService->myEventsByBookingStatus($dto);

        return response()->json([
            'message' => 'Cancelled booked events fetched successfully',
            'events' => $events,
        ], 200);
    }

    // عرض حدث واحد بالتفصيل
    public function show(Event $event)
    {
        $dto = ShowEventDTO::fromValue($event->id);

        $eventDetails = $this->eventService->show($dto);

        return response()->json([
            'message' => 'Event fetched successfully',
            'event' => $eventDetails,
        ], 200);
    }
}