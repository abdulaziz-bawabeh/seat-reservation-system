@extends('layouts.app')

@section('title', 'Participants')
@section('subtitle', 'Browse events, participants, and booked seats.')

@section('content')
<div class="row g-4">
    <div class="col-lg-4">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h5 class="mb-3">Events</h5>
                <div id="eventsList"></div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h5 class="mb-3">Participants</h5>
                <div id="participantsList"></div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h5 class="mb-3">Booking Seats</h5>
                <div id="bookingSeatsBox"></div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadParticipantEvents() {
    const box = document.getElementById('eventsList');
    box.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/admin/events/participants-index');
        const events = data.events || [];

        if (!events.length) {
            box.innerHTML = '<p class="text-muted">No events found.</p>';
            return;
        }

        box.innerHTML = events.map(event => `
            <button class="btn btn-outline-primary w-100 text-start mb-2" onclick="loadParticipants(${event.id})">
                ${event.title ?? 'Untitled Event'}
            </button>
        `).join('');
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load events.</p>';
    }
}

async function loadParticipants(eventId) {
    const box = document.getElementById('participantsList');
    document.getElementById('bookingSeatsBox').innerHTML = '';
    box.innerHTML = '<p class="text-muted">Loading participants...</p>';

    try {
        const data = await apiRequest(`/admin/events/${eventId}/participants`);
        const participants = data.participants || [];

        if (!participants.length) {
            box.innerHTML = '<p class="text-muted">No participants found.</p>';
            return;
        }

        box.innerHTML = participants.map(item => `
            <div class="border rounded-3 p-2 mb-2">
                <div><strong>User:</strong> ${item.user?.full_name ?? item.full_name ?? '-'}</div>
                <div><strong>Booking ID:</strong> ${item.id ?? item.booking_id ?? '-'}</div>
                <button class="btn btn-sm btn-outline-dark mt-2" onclick="loadBookingSeats(${item.id ?? item.booking_id})">
                    View Seats
                </button>
            </div>
        `).join('');
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load participants.</p>';
    }
}

async function loadBookingSeats(bookingId) {
    const box = document.getElementById('bookingSeatsBox');
    box.innerHTML = '<p class="text-muted">Loading seats...</p>';

    try {
        const data = await apiRequest(`/admin/bookings/${bookingId}/seats`);
        const seats = data.seats || [];

        if (!seats.length) {
            box.innerHTML = '<p class="text-muted">No seats found.</p>';
            return;
        }

        box.innerHTML = `
            <ul class="mb-0">
                ${seats.map(seat => `<li>Seat #${seat.seat_number ?? seat.id} (ID: ${seat.id})</li>`).join('')}
            </ul>
        `;
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load booking seats.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadParticipantEvents);
</script>
@endpush