@extends('layouts.app')

@section('title', 'My Cancelled Events')
@section('subtitle', 'Events where your booking was cancelled.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h5 class="mb-3">My Cancelled Events</h5>
        <div id="myCancelledEventsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadMyCancelledEvents() {
    const container = document.getElementById('myCancelledEventsContainer');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/events/my-cancelled');
        const events = data.events || [];

        if (!events.length) {
            container.innerHTML = '<p class="text-muted">No cancelled bookings found.</p>';
            return;
        }

        container.innerHTML = events.map(event => `
            <div class="border rounded-4 p-3 mb-3">
                <h4>${event.title ?? 'Untitled Event'}</h4>
                <p class="mb-1"><strong>Location:</strong> ${event.location ?? '-'}</p>
                <p class="mb-1"><strong>Status:</strong> ${event.status ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load your cancelled events.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadMyCancelledEvents);
</script>
@endpush