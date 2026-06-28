<?php

namespace App\Http\Controllers;

use App\Models\Booking;
use App\Models\Event;
use App\Repositories\BookingRepository;
use App\Repositories\EventRepository;

class AdminEventParticipantController extends Controller
{
    public function __construct(
        private EventRepository $eventRepository,
        private BookingRepository $bookingRepository,
    ) {}

    public function eventsIndex()
    {
        $events = $this->eventRepository->getParticipantEventsForAdmin();

        return response()->json([
            'message' => 'Participant events fetched successfully',
            'events' => $events,
        ], 200);
    }

    public function participants(Event $event)
    {
        $participants = $this->bookingRepository->getEventParticipants($event->id);

        return response()->json([
            'message' => 'Participants fetched successfully',
            'event' => $event,
            'participants' => $participants,
        ], 200);
    }

    public function bookingSeats(Booking $booking)
    {
        $bookingData = $this->bookingRepository->findByIdForAdmin($booking->id);
        $seats = $this->bookingRepository->getActiveSeatsForBooking($booking->id);

        return response()->json([
            'message' => 'Booked seats fetched successfully',
            'booking' => $bookingData,
            'seats' => $seats,
        ], 200);
    }
}