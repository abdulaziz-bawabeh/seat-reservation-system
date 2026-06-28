@extends('layouts.app')

@section('title', 'Event Details')
@section('subtitle', 'View event details and book seats.')

@section('content')
<div id="eventPage" data-event-id="{{ $eventId }}">
    <div class="row g-4">
        <div class="col-lg-7">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body">
                    <h4 class="mb-3">Event Information</h4>
                    <div id="eventDetails">
                        <p class="text-muted">Loading...</p>
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-5">
            <div class="card border-0 shadow-sm rounded-4">
                <div class="card-body">
                    <h4 class="mb-3">Book Event</h4>

                    <div id="bookingMessage" class="alert d-none"></div>

                    <form id="bookingForm">
                        <div class="mb-3">
                            <label class="form-label">Seat IDs (comma separated)</label>
                            <input type="text" id="seat_ids" class="form-control" placeholder="1,2,3" required>
                            <div class="form-text mt-2">
                                <strong>Available Seat IDs:</strong>
                                <span id="availableSeatIdsText" class="text-success">Loading...</span>
                            </div>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">PIN</label>
                            <input type="text" id="pin" class="form-control" required>
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Card Holder Name</label>
                            <input type="text" id="card_holder_name" class="form-control">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Card Number</label>
                            <input type="text" id="card_number" class="form-control">
                        </div>

                        <div class="mb-3">
                            <label class="form-label">Brand</label>
                            <input type="text" id="brand" class="form-control" placeholder="visa">
                        </div>

                        <div class="row">
                            <div class="col-md-6 mb-3">
                                <label class="form-label">Exp Month</label>
                                <input type="number" id="exp_month" class="form-control" min="1" max="12">
                            </div>

                            <div class="col-md-6 mb-3">
                                <label class="form-label">Exp Year</label>
                                <input type="number" id="exp_year" class="form-control" min="{{ now()->year }}">
                            </div>
                        </div>

                        <button type="submit" class="btn btn-primary w-100">Book Now</button>
                    </form>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
const EVENT_ID = document.getElementById('eventPage').dataset.eventId;

async function loadEventDetails() {
    const container = document.getElementById('eventDetails');
    const availableSeatIdsText = document.getElementById('availableSeatIdsText');

    container.innerHTML = '<p class="text-muted">Loading...</p>';
    availableSeatIdsText.innerText = 'Loading...';

    try {
        const data = await apiRequest(`/user/events/${EVENT_ID}`);
        const event = data.event || {};
        const seats = event.seats || [];

        const availableSeats = seats.filter(seat => seat.status === 'available');
        const availableSeatIds = availableSeats.map(seat => seat.id);

        container.innerHTML = `
            <h3>${event.title ?? 'Untitled Event'}</h3>
            <p><strong>Description:</strong> ${event.description ?? '-'}</p>
            <p><strong>Location:</strong> ${event.location ?? '-'}</p>
            <p><strong>Price:</strong> ${event.price ?? 0}</p>
            <p><strong>Total Seats:</strong> ${event.total_seats ?? 0}</p>
            <p><strong>Available Seats:</strong> ${event.available_seats ?? 0}</p>
            <p><strong>Status:</strong> ${event.status ?? '-'}</p>
            <p><strong>Start At:</strong> ${event.event_start_at ?? '-'}</p>
            <p><strong>End At:</strong> ${event.event_end_at ?? '-'}</p>
            <p><strong>Registration Deadline:</strong> ${event.registration_deadline ?? '-'}</p>
        `;

        availableSeatIdsText.innerText = availableSeatIds.length
            ? availableSeatIds.join(', ')
            : 'No available seats';
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load event details.</p>';
        availableSeatIdsText.innerText = 'Failed to load available seat IDs';
        console.error('Event details error:', error);
    }
}

document.getElementById('bookingForm').addEventListener('submit', async function (e) {
    e.preventDefault();

    const messageBox = document.getElementById('bookingMessage');
    messageBox.className = 'alert d-none';
    messageBox.innerText = '';

    try {
        const seatIds = document.getElementById('seat_ids').value
            .split(',')
            .map(id => parseInt(id.trim()))
            .filter(id => !isNaN(id));

        const payload = {
            event_id: parseInt(EVENT_ID),
            seat_ids: seatIds,
            pin: document.getElementById('pin').value,
            card_holder_name: document.getElementById('card_holder_name').value || null,
            card_number: document.getElementById('card_number').value || null,
            brand: document.getElementById('brand').value || null,
            exp_month: document.getElementById('exp_month').value
                ? parseInt(document.getElementById('exp_month').value)
                : null,
            exp_year: document.getElementById('exp_year').value
                ? parseInt(document.getElementById('exp_year').value)
                : null
        };

        const data = await apiRequest('/user/bookings', {
            method: 'POST',
            body: JSON.stringify(payload)
        });

        messageBox.className = 'alert alert-success';
        messageBox.innerText = data.message || 'Booking created successfully.';
        this.reset();
        loadEventDetails();
    } catch (error) {
        messageBox.className = 'alert alert-danger';

        if (error?.errors) {
            messageBox.innerText = Object.values(error.errors).flat().join(' | ');
        } else {
            messageBox.innerText = error.message || 'Booking failed.';
        }

        console.error('Booking error:', error);
    }
});

document.addEventListener('DOMContentLoaded', loadEventDetails);
</script>
@endpush