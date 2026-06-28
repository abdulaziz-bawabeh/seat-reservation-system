@extends('layouts.app')

@section('title', 'Admin Dashboard')
@section('subtitle', 'Manage events and monitor system activity.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h5 class="mb-3">Events Overview</h5>
        <div id="eventsTable"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadAdminEvents() {
    const container = document.getElementById('eventsTable');
    container.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/admin/events');
        const events = data.events || [];

        if (!events.length) {
            container.innerHTML = '<p class="text-muted">No events found.</p>';
            return;
        }

        container.innerHTML = `
            <table class="table table-bordered">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Title</th>
                        <th>Status</th>
                        <th>Location</th>
                        <th>Seats</th>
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
                        </tr>
                    `).join('')}
                </tbody>
            </table>
        `;
    } catch (error) {
        container.innerHTML = '<p class="text-danger">Failed to load admin events.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadAdminEvents);
</script>
@endpush