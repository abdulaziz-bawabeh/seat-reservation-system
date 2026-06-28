@extends('layouts.app')

@section('title', 'Booking Logs')
@section('subtitle', 'Review all booking log records.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h4 class="mb-3">Booking Logs</h4>
        <div id="logsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadBookingLogs() {
    const box = document.getElementById('logsContainer');
    box.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/admin/logs/bookings');
        const logs = data.logs || [];

        if (!logs.length) {
            box.innerHTML = '<p class="text-muted">No booking logs found.</p>';
            return;
        }

        box.innerHTML = logs.map(log => `
            <div class="border rounded-4 p-3 mb-3">
                <p class="mb-1"><strong>Action:</strong> ${log.action ?? '-'}</p>
                <p class="mb-1"><strong>Description:</strong> ${log.description ?? '-'}</p>
                <p class="mb-1"><strong>Booking ID:</strong> ${log.booking_id ?? '-'}</p>
                <p class="mb-0"><strong>Event ID:</strong> ${log.event_id ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load booking logs.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadBookingLogs);
</script>
@endpush