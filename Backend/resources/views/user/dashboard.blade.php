@extends('layouts.app')

@section('title', 'User Dashboard')
@section('subtitle', 'Browse available events and view your bookings.')

@section('content')
<div class="row g-4">
    <div class="col-lg-8">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <div class="d-flex justify-content-between mb-3">
                    <h5>Available Events</h5>
                    <button class="btn btn-sm btn-outline-primary" onclick="loadAvailableEvents()">Refresh</button>
                </div>
                <div id="availableEvents"></div>
            </div>
        </div>
    </div>

    <div class="col-lg-4">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h5 class="mb-3">My Bookings</h5>
                <div id="myBookings"></div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadAvailableEvents() {
    const container = document.getElementById('availableEvents');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/events/available');
        const events = data.events || [];

        if (!events.length) {
            container.innerHTML = '<p class="text-muted">No available events found.</p>';
            return;
        }

        container.innerHTML = events.map(event => `
            <div class="border rounded-3 p-3 mb-3">
                <h5>${event.title ?? 'Untitled Event'}</h5>
                <p class="mb-1"><strong>Location:</strong> ${event.location ?? '-'}</p>
                <p class="mb-1"><strong>Price:</strong> ${event.price ?? 0}</p>
                <p class="mb-1"><strong>Available Seats:</strong> ${event.available_seats ?? 0}</p>
                <p class="mb-0"><strong>Status:</strong> ${event.status ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load events.</p>';
    }
}

async function loadBookings() {
    const container = document.getElementById('myBookings');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/bookings');
        const bookings = data.bookings || [];

        if (!bookings.length) {
            container.innerHTML = '<p class="text-muted">No bookings found.</p>';
            return;
        }

        container.innerHTML = bookings.map(booking => `
            <div class="border rounded-3 p-3 mb-2">
                <p class="mb-1"><strong>Booking ID:</strong> ${booking.id}</p>
                <p class="mb-1"><strong>Status:</strong> ${booking.status}</p>
                <p class="mb-1"><strong>Booked Seats:</strong> ${booking.booked_seats_count ?? 0}</p>
                <p class="mb-0"><strong>Paid Amount:</strong> ${booking.paid_amount ?? 0}</p>
            </div>
        `).join('');
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load bookings.</p>';
    }
}

document.addEventListener('DOMContentLoaded', () => {
    loadAvailableEvents();
    loadBookings();
});
</script>
@endpush