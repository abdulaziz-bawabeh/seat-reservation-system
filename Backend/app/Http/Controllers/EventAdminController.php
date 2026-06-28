<?php

namespace App\Http\Controllers;

use App\DTOs\CancelEventDTO;
use App\DTOs\CreateEventDTO;
use App\DTOs\ListEventsDTO;
use App\Models\Event;
use App\Services\EventAdminService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Log;

class EventAdminController extends Controller
{
    public function __construct(
        private EventAdminService $eventAdminService
    ) {}

    public function index(Request $request)
    {
        $validated = $request->validate([
            'status' => 'nullable|in:active,registration_closed,ended,cancelled',
        ]);

        $dto = ListEventsDTO::fromArray($validated);

        $result = $this->eventAdminService->index($dto);
        Log::info("mohammad aliali");
        return response()->json([
            'message' => 'Events fetched successfully',
            'filter_status' => $result['filter_status'],
            'summary' => $result['summary'],
            'events' => $result['events'],
        ], 200);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string|max:255',
            'description' => 'nullable|string',
            'location' => 'required|string|max:255',

            'event_start_at' => 'required|date|after:now',
            'event_end_at' => 'required|date|after:event_start_at',
            'registration_deadline' => 'required|date|after_or_equal:now|before_or_equal:event_start_at',

            'total_seats' => 'required|integer|min:1',
            'price' => 'required|integer|min:0',
        ], [
            'event_start_at.after' => 'The event start date must be in the future.',
            'registration_deadline.after_or_equal' => 'The registration deadline cannot be in the past.',
            'event_end_at.after' => 'The event end date must be after the event start date.',
            'registration_deadline.before_or_equal' => 'The registration deadline must be before or equal to the event start date.',
        ]);

        $dto = CreateEventDTO::fromArray($validated);

        $event = $this->eventAdminService->store($request->user(), $dto);

        return response()->json([
            'message' => 'Event created successfully',
            'event' => $event,
        ], 201);
    }


    public function cancel(Request $request, Event $event)
    {
        $dto = CancelEventDTO::fromValues(
            eventId: $event->id,
            performedBy: $request->user()->id,
        );

        $updatedEvent = $this->eventAdminService->cancel($dto);

        return response()->json([
            'message' => 'Event cancelled successfully.',
            'event' => $updatedEvent,
        ], 200);
    }
}
