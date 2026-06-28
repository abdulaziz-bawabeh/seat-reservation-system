@extends('layouts.app')

@section('title', 'Login Logs')
@section('subtitle', 'Review all login activity.')

@section('content')
<div class="card border-0 shadow-sm rounded-4">
    <div class="card-body">
        <h4 class="mb-3">Login Logs</h4>
        <div id="logsContainer"></div>
    </div>
</div>
@endsection

@push('scripts')
<script>
async function loadLoginLogs() {
    const box = document.getElementById('logsContainer');
    box.innerHTML = '<p class="text-muted">Loading...</p>';

    try {
        const data = await apiRequest('/admin/logs/logins');
        const logs = data.logs || [];

        if (!logs.length) {
            box.innerHTML = '<p class="text-muted">No login logs found.</p>';
            return;
        }

        box.innerHTML = logs.map(log => `
            <div class="border rounded-4 p-3 mb-3">
                <p class="mb-1"><strong>Action:</strong> ${log.action ?? '-'}</p>
                <p class="mb-1"><strong>User ID:</strong> ${log.user_id ?? '-'}</p>
                <p class="mb-0"><strong>Email Attempted:</strong> ${log.email_attempted ?? '-'}</p>
            </div>
        `).join('');
    } catch (error) {
        box.innerHTML = '<p class="text-danger">Failed to load login logs.</p>';
    }
}

document.addEventListener('DOMContentLoaded', loadLoginLogs);
</script>
@endpush