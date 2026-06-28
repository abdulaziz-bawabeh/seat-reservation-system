@extends('layouts.app')

@section('title', 'My Bookings')
@section('subtitle', 'View your bookings, seats, and cancel seats.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h4 class="mb-3">My Bookings</h4>
        <div id="bookingsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadBookings() {
    const container = document.getElementById('bookingsContainer');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/bookings');
        const bookings = data.bookings || [];

        if (!bookings.length) {
            container.innerHTML = '<p class="text-muted">No bookings found.</p>';
            return;
        }

        container.innerHTML = bookings.map(booking => `
            <div class="border rounded-4 p-3 mb-3">
                <h5>Booking #${booking.id}</h5>
                <p class="mb-1"><strong>Status:</strong> ${booking.status ?? '-'}</p>
                <p class="mb-1"><strong>Booked Seats Count:</strong> ${booking.booked_seats_count ?? 0}</p>
                <p class="mb-3"><strong>Paid Amount:</strong> ${booking.paid_amount ?? 0}</p>

                <button class="btn btn-outline-primary btn-sm me-2" onclick="loadSeats(${booking.id})">
                    View Seats
                </button>

                <button class="btn btn-outline-danger btn-sm" onclick="cancelSeats(${booking.id})">
                    Cancel Seats
                </button>

                <div id="seats-${booking.id}" class="mt-3"></div>
            </div>
        `).join('');
    } catch (error) {
        console.error('Bookings error:', error);
        container.innerHTML = '<p class="text-danger">Failed to load bookings.</p>';
    }
}

async function loadSeats(bookingId) {
    const box = document.getElementById(`seats-${bookingId}`);
    box.innerHTML = '<p class="text-muted">Loading seats...</p>';

    try {
        const data = await apiRequest(`/user/bookings/${bookingId}/seats`);
        const seats = data.seats || [];

        if (!seats.length) {
            box.innerHTML = '<p class="text-muted">No seats found.</p>';
            return;
        }

        box.innerHTML = `
            <div class="mt-2">
                <strong>Seats:</strong>
                <ul class="mb-0">
                    ${seats.map(seat => `<li>Seat #${seat.seat_number ?? seat.id} (ID: ${seat.id})</li>`).join('')}
                </ul>
            </div>
        `;
    } catch (error) {
        console.error('Seats error:', error);
        box.innerHTML = '<p class="text-danger">Failed to load seats.</p>';
    }
}

async function cancelSeats(bookingId) {
    const input = prompt('Enter seat IDs to cancel, separated by commas:');

    if (!input) return;

    const seatIds = input
        .split(',')
        .map(id => parseInt(id.trim()))
        .filter(id => !isNaN(id));

    if (!seatIds.length) return;

    try {
        const data = await apiRequest(`/user/bookings/${bookingId}/cancel-seats`, {
            method: 'PATCH',
            body: JSON.stringify({ seat_ids: seatIds })
        });

        alert(data.message || 'Seats cancelled successfully.');
        loadBookings();
    } catch (error) {
        console.error('Cancel seats error:', error);
        alert(error.message || 'Failed to cancel seats.');
    }
}

document.addEventListener('DOMContentLoaded', loadBookings);
</script>
@endpush