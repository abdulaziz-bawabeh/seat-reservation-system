<?php

namespace App\Services;

use App\DTOs\CancelBookingSeatsDTO;
use App\DTOs\CreateBookingDTO;
use App\Models\Booking;
use App\Models\Event;
use App\Models\MockCard;
use App\Models\Payment;
use App\Models\Seat;
use App\Models\User;
use App\Repositories\BookingLogRepository;
use App\Repositories\BookingRepository;
use App\Repositories\CardRepository;
use App\Repositories\EventRepository;
use App\Repositories\PaymentRepository;
use App\Repositories\SeatRepository;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class BookingService
{
    public function __construct(
        private EventRepository $eventRepository,
        private SeatRepository $seatRepository,
        private BookingRepository $bookingRepository,
        private CardRepository $cardRepository,
        private PaymentRepository $paymentRepository,
        private BookingLogRepository $bookingLogRepository,
    ) {}

    public function book(User $user, CreateBookingDTO $dto): Booking
    {
        return DB::transaction(function () use ($user, $dto) {
            $seatCount = count($dto->seatIds);

            if ($seatCount < 1) {
                throw ValidationException::withMessages([
                    'seat_ids' => ['At least one seat must be selected.'],
                ]);
            }

            $event = $this->eventRepository->lockById($dto->eventId);
            // التاكد بالنيبة لل event
            $this->ensureEventCanBeBooked($event);

            if ($event->available_seats < $seatCount) {
                throw ValidationException::withMessages([
                    'seat_ids' => ['Not enough available seats for this event.'],
                ]);
            }
             // تقفل اكتر من كرسي على نفس ال الفعالية
            $seats = $this->seatRepository->lockManyByIdsAndEvent($dto->seatIds, $event->id);
           

            if ($seats->count() !== $seatCount) {
                throw ValidationException::withMessages([
                    'seat_ids' => ['One or more selected seats do not belong to this event.'],
                ]);
            }
            // التاكد بالنيبة لل seat
            foreach ($seats as $seat) {
                $this->ensureSeatIsAvailable($seat);
            }

            $card = $this->getOrCreateCard($user, $dto);

            $totalAmount = $event->price * $seatCount;

            $this->ensureCardHasEnoughBalance($card, $totalAmount, $event, $user);

            $booking = $this->bookingRepository->lockByUserAndEvent($user->id, $event->id);

            $isNewBooking = false;
            $oldBookingStatus = null;
            $oldBookedSeatsCount = 0;

            if (! $booking) {
                $booking = $this->bookingRepository->create([
                    'event_id' => $event->id,
                    'user_id' => $user->id,
                    'status' => 'booked',
                    'booked_seats_count' => $seatCount,
                    'booking_date' => now(),
                    'payment_date' => now(),
                    'paid_amount' => $totalAmount,
                ]);

                $isNewBooking = true;
            } else {
                $oldBookingStatus = $booking->status;
                $oldBookedSeatsCount = $booking->booked_seats_count;

                $data = [
                    'status' => 'booked',
                    'booked_seats_count' => $booking->booked_seats_count + $seatCount,
                    'payment_date' => now(),
                    'paid_amount' => $booking->paid_amount + $totalAmount,
                ];

                if ($booking->status === 'cancelled' || $booking->booked_seats_count === 0) {
                    $data['booking_date'] = now();
                }

                $booking->update($data);
                $booking->refresh();
            }

            foreach ($seats as $seat) {
                $existingBookingSeat = $booking->bookingSeats()
                    ->where('seat_id', $seat->id)
                    ->lockForUpdate()
                    ->first();

                if ($existingBookingSeat) {
                    $existingBookingSeat->update([
                        'status' => 'booked',
                        'cancelled_at' => null,
                    ]);
                } else {
                    $booking->bookingSeats()->create([
                        'seat_id' => $seat->id,
                        'status' => 'booked',
                    ]);
                }
            }

            $payment = $this->paymentRepository->create([
                'booking_id' => $booking->id,
                'user_id' => $user->id,
                'event_id' => $event->id,
                'amount' => $totalAmount,
                'payment_method' => 'mock_card',
                'paid_at' => now(),
            ]);

            $this->seatRepository->markManyBooked($seats->pluck('id')->all());
            $this->eventRepository->decrementAvailableSeatsBy($event, $seatCount);
            $this->cardRepository->decreaseBalance($card, $totalAmount);

            if ($isNewBooking) {
                $logData = [
                    'booking_id' => $booking->id,
                    'event_id' => $event->id,
                    'user_id' => $user->id,
                    'action' => 'booking_created',
                    'description' => 'Booking record created successfully.',
                    'new_values' => [
                        'status' => 'booked',
                        'booked_seats_count' => $booking->booked_seats_count,
                    ],
                    'edited_columns' => [
                        'status',
                        'booked_seats_count',
                        'booking_date',
                    ],
                ];

                $this->bookingLogRepository->create($logData);
                Log::channel('booking_logs_file')->info('booking_log_created', $logData);
            } else {
                $logData = [
                    'booking_id' => $booking->id,
                    'event_id' => $event->id,
                    'user_id' => $user->id,
                    'action' => 'booking_confirmed',
                    'description' => 'Additional seats were added to the existing booking.',
                    'old_values' => [
                        'status' => $oldBookingStatus,
                        'booked_seats_count' => $oldBookedSeatsCount,
                    ],
                    'new_values' => [
                        'status' => $booking->status,
                        'booked_seats_count' => $booking->booked_seats_count,
                    ],
                    'edited_columns' => [
                        'status',
                        'booked_seats_count',
                        'payment_date',
                        'paid_amount',
                    ],
                ];

                $this->bookingLogRepository->create($logData);
                Log::channel('booking_logs_file')->info('booking_log_created', $logData);
            }

            $logData = [
                'booking_id' => $booking->id,
                'event_id' => $event->id,
                'user_id' => $user->id,
                'action' => 'booking_confirmed',
                'description' => 'Seats booked successfully.',
                'new_values' => [
                    'seat_ids' => $seats->pluck('id')->values()->all(),
                    'seat_numbers' => $seats->pluck('seat_number')->values()->all(),
                    'booked_seats_count' => $booking->booked_seats_count,
                    'paid_amount_for_this_step' => $totalAmount,
                ],
                'edited_columns' => [
                    'booked_seats_count',
                    'paid_amount',
                    'available_seats',
                ],
            ];

            $this->bookingLogRepository->create($logData);
            Log::channel('booking_logs_file')->info('booking_log_created', $logData);

            $logData = [
                'booking_id' => $booking->id,
                'event_id' => $event->id,
                'user_id' => $user->id,
                'action' => 'payment_success',
                'description' => 'Payment completed successfully.',
                'new_values' => [
                    'amount' => $payment->amount,
                    'payment_method' => $payment->payment_method,
                    'paid_at' => $payment->paid_at,
                ],
                'edited_columns' => [
                    'amount',
                    'payment_method',
                    'paid_at',
                ],
            ];

            $this->bookingLogRepository->create($logData);
            Log::channel('booking_logs_file')->info('booking_log_created', $logData);

            return $this->bookingRepository->findDetailedById($booking->id);
        });
    }

    public function cancelSeats(User $user, CancelBookingSeatsDTO $dto): Booking
    {
        return DB::transaction(function () use ($user, $dto) {
            $booking = $this->bookingRepository->lockByIdAndUser($dto->bookingId, $user->id);

            if (! $booking) {
                throw ValidationException::withMessages([
                    'booking' => ['Booking not found.'],
                ]);
            }

            if ($booking->status === 'cancelled' || $booking->booked_seats_count <= 0) {
                throw ValidationException::withMessages([
                    'booking' => ['This booking has no active seats to cancel.'],
                ]);
            }

            if ($booking->event && $booking->event->status === 'ended') {
                throw ValidationException::withMessages([
                    'booking' => ['Cannot cancel seats for an ended event.'],
                ]);
            }

            $oldBookedSeatsCount = $booking->booked_seats_count;
            $oldStatus = $booking->status;

            $bookingSeats = $booking->bookingSeats()
                ->where('status', 'booked')
                ->whereIn('seat_id', $dto->seatIds)
                ->with('seat:id,event_id,seat_number,status')
                ->lockForUpdate()
                ->get();

            if ($bookingSeats->count() !== count($dto->seatIds)) {
                throw ValidationException::withMessages([
                    'seat_ids' => ['One or more selected seats are not active in this booking.'],
                ]);
            }

            $seatIds = $bookingSeats->pluck('seat_id')->all();
            $seatNumbers = $bookingSeats->pluck('seat.seat_number')->all();
            $cancelCount = count($seatIds);

            foreach ($bookingSeats as $bookingSeat) {
                $bookingSeat->update([
                    'status' => 'cancelled',
                    'cancelled_at' => now(),
                ]);
            }

            $this->seatRepository->markManyAvailable($seatIds);
            $this->eventRepository->incrementAvailableSeatsBy($booking->event, $cancelCount);

            $newBookedCount = $booking->booked_seats_count - $cancelCount;

            $booking->update([
                'booked_seats_count' => $newBookedCount,
                'status' => $newBookedCount > 0 ? 'booked' : 'cancelled',
            ]);

            $booking->refresh();

            $logData = [
                'booking_id' => $booking->id,
                'event_id' => $booking->event_id,
                'user_id' => $user->id,
                'action' => $newBookedCount > 0 ? 'booking_seats_cancelled' : 'booking_cancelled',
                'description' => $newBookedCount > 0
                    ? 'Some seats were cancelled by the user. No refund applied.'
                    : 'The whole booking was cancelled by the user. No refund applied.',
                'old_values' => [
                    'booked_seats_count' => $oldBookedSeatsCount,
                    'status' => $oldStatus,
                ],
                'new_values' => [
                    'booked_seats_count' => $newBookedCount,
                    'status' => $booking->status,
                    'released_seat_ids' => $seatIds,
                    'released_seat_numbers' => $seatNumbers,
                ],
                'edited_columns' => [
                    'booked_seats_count',
                    'status',
                    'available_seats',
                ],
            ];

            $this->bookingLogRepository->create($logData);
            Log::channel('booking_logs_file')->info('booking_log_created', $logData);

            return $this->bookingRepository->findDetailedById($booking->id);
        });
    }

    public function myBookings(User $user, ?string $status = null)
    {
        $bookings = $this->bookingRepository->listForUser($user->id, $status);

        Log::channel('booking_logs_file')->info('user_bookings_read', [
            'user_id' => $user->id,
            'status' => $status,
            'bookings' => $bookings->toArray(),
        ]);

        return $bookings;
    }

    private function ensureEventCanBeBooked(Event $event): void
    {
        if ($event->status !== 'active') {
            throw ValidationException::withMessages([
                'event' => ['This event is not available for booking.'],
            ]);
        }

        if (now()->gt($event->registration_deadline)) {
            throw ValidationException::withMessages([
                'event' => ['Registration deadline has passed.'],
            ]);
        }

        if ($event->available_seats <= 0) {
            throw ValidationException::withMessages([
                'event' => ['No seats available for this event.'],
            ]);
        }
    }

    private function ensureSeatIsAvailable(Seat $seat): void
    {
        if ($seat->status !== 'available') {
            throw ValidationException::withMessages([
                'seat_ids' => ["Seat {$seat->seat_number} has already been booked."],
            ]);
        }
    }

    private function getOrCreateCard(User $user, CreateBookingDTO $dto): MockCard
    {
        $card = $this->cardRepository->lockActiveByUserId($user->id);

        if ($card) {
            $this->validatePinAgainstCard($card, $dto->pin);
            return $card;
        }

        $this->validateCardData($dto);

        return $this->cardRepository->create([
            'user_id' => $user->id,
            'card_holder_name' => $dto->cardHolderName,
            'card_number_masked' => $this->maskCardNumber($dto->cardNumber),
            'brand' => $dto->brand ?? 'visa',
            'exp_month' => $dto->expMonth,
            'exp_year' => $dto->expYear,
            'pin_hash' => Hash::make($dto->pin),
            'balance' => 100000,
            'currency' => 'USD',
            'status' => 'active',
        ]);
    }

    private function validatePinAgainstCard(MockCard $card, string $pin): void
    {
        if (! Hash::check($pin, $card->pin_hash)) {
            throw ValidationException::withMessages([
                'pin' => ['Invalid card PIN.'],
            ]);
        }
    }

    private function validateCardData(CreateBookingDTO $dto): void
    {
        Validator::make([
            'card_holder_name' => $dto->cardHolderName,
            'card_number' => $dto->cardNumber,
            'brand' => $dto->brand,
            'exp_month' => $dto->expMonth,
            'exp_year' => $dto->expYear,
        ], [
            'card_holder_name' => 'required|string|max:255',
            'card_number' => 'required|string|min:12|max:19',
            'brand' => 'nullable|string|max:50',
            'exp_month' => 'required|integer|min:1|max:12',
            'exp_year' => 'required|integer|min:' . now()->year . '|max:2100',
        ])->validate();
    }

    private function ensureCardHasEnoughBalance(
        MockCard $card,
        int $totalAmount,
        Event $event,
        User $user
    ): void {
        if ($card->balance >= $totalAmount) {
            return;
        }

        $logData = [
            'booking_id' => null,
            'event_id' => $event->id,
            'user_id' => $user->id,
            'action' => 'payment_failed',
            'description' => 'Payment failed because the balance is insufficient.',
            'new_values' => [
                'required_amount' => $totalAmount,
                'current_balance' => $card->balance,
            ],
        ];

        $this->bookingLogRepository->create($logData);
        Log::channel('booking_logs_file')->info('booking_log_created', $logData);

        throw ValidationException::withMessages([
            'payment' => ['Insufficient balance.'],
        ]);
    }

    private function maskCardNumber(?string $cardNumber): string
    {
        $digits = preg_replace('/\D/', '', (string) $cardNumber);
        $last4 = substr($digits, -4);

        return '**** **** **** ' . $last4;
    }
}