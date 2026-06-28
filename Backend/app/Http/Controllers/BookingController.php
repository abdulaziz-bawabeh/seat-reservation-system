<?php

namespace App\Http\Controllers;

use App\DTOs\CancelBookingSeatsDTO;
use App\DTOs\CreateBookingDTO;
use App\Models\Booking;
use App\Repositories\BookingRepository;
use App\Services\BookingService;
use Illuminate\Http\Request;


class BookingController extends Controller
{
    public function __construct(
        private BookingService $bookingService,
        private BookingRepository $bookingRepository,
    ) {}

    public function index(Request $request)
    {
        $validated = $request->validate([
            'status' => 'nullable|in:pending,booked,cancelled',
        ]);

        $bookings = $this->bookingService->myBookings(
            $request->user(),
            $validated['status'] ?? null
        );

        return response()->json([
            'message' => 'Bookings fetched successfully',
            'bookings' => $bookings,
        ], 200);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'event_id' => 'required|exists:events,id',
            'seat_ids' => 'required|array|min:1',
            'seat_ids.*' => 'required|integer|distinct|exists:seats,id',
            'pin' => 'required|string|min:4|max:10',

            'card_holder_name' => 'nullable|string|max:255',
            'card_number' => 'nullable|string|min:12|max:19',
            'brand' => 'nullable|string|max:50',
            'exp_month' => 'nullable|integer|min:1|max:12',
            'exp_year' => 'nullable|integer|min:' . now()->year . '|max:2100',
        ]);

        $dto = CreateBookingDTO::fromArray($validated);

        $booking = $this->bookingService->book($request->user(), $dto);

        return response()->json([
            'message' => 'Booking created successfully',
            'booking' => $booking,
        ], 201);
    }

    public function cancelSeats(Request $request, Booking $booking)
    {
        if ($booking->user_id !== $request->user()->id) {
            abort(403, 'Unauthorized.');
        }

        $validated = $request->validate([
            'seat_ids' => 'required|array|min:1',
            'seat_ids.*' => 'required|integer|distinct|exists:seats,id',
        ]);

        $dto = CancelBookingSeatsDTO::fromValues(
            bookingId: $booking->id,
            userId: $request->user()->id,
            seatIds: $validated['seat_ids'],
        );

        $updatedBooking = $this->bookingService->cancelSeats($request->user(), $dto);

        return response()->json([
            'message' => 'Selected seats cancelled successfully. No refund applied.',
            'booking' => $updatedBooking,
        ], 200);
    }

    public function seats(Request $request, Booking $booking)
    {
        if ($booking->user_id !== $request->user()->id) {
            abort(403, 'Unauthorized.');
        }

        $seats = $this->bookingRepository->getActiveSeatsForBooking($booking->id);

        return response()->json([
            'message' => 'Booked seats fetched successfully',
            'booking_id' => $booking->id,
            'seats' => $seats,
        ], 200);
    }
}