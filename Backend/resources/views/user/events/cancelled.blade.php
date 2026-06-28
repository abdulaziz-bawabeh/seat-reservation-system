@extends('layouts.app')

@section('title', 'Cancelled Events')
@section('subtitle', 'Events cancelled by the administration.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h5 class="mb-3">Cancelled Events</h5>
        <div id="cancelledEventsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadCancelledEvents() {
    const container = document.getElementById('cancelledEventsContainer');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/user/events/cancelled');
        const events = data.events || [];

        if (!events.length) {
            container.innerHTML = '<p class="text-muted">No cancelled events found.</p>';
            return;
        }

        container.innerHTML = events.map(event => `
            <div class="border rounded-4 p-3 mb-3">
                <h4>${event.title ?? 'Untitled Event'}</h4>
                <p class="mb-1"><strong>Location:</strong> ${event.location ?? '-'}</p>
                <p class="mb-1"><strong>Price:</strong> ${event.price ?? 0}</p>
                <p class="mb-0"><strong>Status:</strong> ${event.status ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load cancelled events.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadCancelledEvents);
</script>
@endpush