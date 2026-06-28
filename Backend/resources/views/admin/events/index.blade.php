@extends('layouts.app')

@section('title', 'Events')
@section('subtitle', 'View and manage all events.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <div class="d-flex justify-content-between mb-3">
            <h4 class="mb-0">Events List</h4>

            <select id="statusFilter" class="form-select w-auto" onchange="loadEvents()">
                <option value="">All</option>
                <option value="active">Active</option>
                <option value="registration_closed">Registration Closed</option>
                <option value="ended">Ended</option>
                <option value="cancelled">Cancelled</option>
            </select>
        </div>

        <div id="eventsTable"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadEvents() {
    const box = document.getElementById('eventsTable');
    const status = document.getElementById('statusFilter').value;
    const query = status ? `?status=${status}` : '';

    box.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest(`/admin/events${query}`);
        const events = data.events || [];

        if (!events.length) {
            box.innerHTML = '<p class="text-muted">No events found.</p>';
            return;
        }

        box.innerHTML = `
            <div class="table-responsive">
                <table class="table table-bordered align-middle">
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Title</th>
                            <th>Status</th>
                            <th>Location</th>
                            <th>Seats</th>
                            <th>Price</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        ${events.map(event => `
                            <tr>
                                <td>${event.id}</td>
                                <td>${event.title ?? ''}</td>
                                <td>${event.status ?? ''}</td>
                                <td>${event.location ?? ''}</td>
                                <td>${event.available_seats ?? 0} / ${event.total_seats ?? 0}</td>
                                <td>${event.price ?? 0}</td>
                                <td>
                                    <button class="btn btn-danger btn-sm" onclick="cancelEvent(${event.id})">
                                        Cancel
                                    </button>
                                </td>
                            </tr>
                        `).join('')}
                    </tbody>
                </table>
            </div>
        `;
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load events.</p>';
    }
}

async function cancelEvent(eventId) {
    if (!confirm('Are you sure you want to cancel this event?')) return;

    try {
        const data = await apiRequest(`/admin/events/${eventId}/cancel`, {
            method: 'PATCH'
        });

        alert(data.message || 'Event cancelled successfully.');
        loadEvents();
    } catch (error) {
        alert(error.message || 'Failed to cancel event.');
    }
}

document.addEventListener('DOMContentLoaded', loadEvents);
</script>
@endpush