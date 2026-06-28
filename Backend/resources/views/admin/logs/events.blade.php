@extends('layouts.app')

@section('title', 'Event Logs')
@section('subtitle', 'Review all event log records.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h4 class="mb-3">Event Logs</h4>
        <div id="logsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadEventLogs() {
    const box = document.getElementById('logsContainer');
    box.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/admin/logs/events');
        const logs = data.logs || [];

        if (!logs.length) {
            box.innerHTML = '<p class="text-muted">No event logs found.</p>';
            return;
        }

        box.innerHTML = logs.map(log => `
            <div class="border rounded-4 p-3 mb-3">
                <p class="mb-1"><strong>Action:</strong> ${log.action ?? '-'}</p>
                <p class="mb-1"><strong>Description:</strong> ${log.description ?? '-'}</p>
                <p class="mb-0"><strong>Event ID:</strong> ${log.event_id ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load event logs.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadEventLogs);
</script>
@endpush