@extends('layouts.app')

@section('title', 'Available Events')
@section('subtitle', 'Browse all available events.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <div class="d-flex justify-content-between align-items-center mb-3">
            <h5 class="mb-0">Available Events</h5>
            <button class="btn btn-outline-primary btn-sm" onclick="loadEvents()">Refresh</button>
        </div>

        <div id="eventsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadEvents() {
    const container = document.getElementById('eventsContainer');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/events/available');
        const events = data.events || [];

        if (!events.length) {
            container.innerHTML = '<p class="text-muted">No available events found.</p>';
            return;
        }

        container.innerHTML = events.map(event => `
            <div class="border rounded-4 p-3 mb-3">
                <h4>${event.title ?? 'Untitled Event'}</h4>
                <p class="mb-1"><strong>Location:</strong> ${event.location ?? '-'}</p>
                <p class="mb-1"><strong>Price:</strong> ${event.price ?? 0}</p>
                <p class="mb-1"><strong>Available Seats:</strong> ${event.available_seats ?? 0}</p>
                <p class="mb-3"><strong>Status:</strong> ${event.status ?? '-'}</p>
                <a href="/user/events/${event.id}" class="btn btn-primary btn-sm">View Details</a>
            </div>
        `).join('');
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load events.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadEvents);
</script>
@endpush