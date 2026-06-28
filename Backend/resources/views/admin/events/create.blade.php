@extends('layouts.app')

@section('title', 'Create Event')
@section('subtitle', 'Add a new event.')

@section('content')
<div class="row justify-content-center">
    <div class="col-lg-8">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h4 class="mb-3">Create Event</h4>

                <div id="messageBox" class="alert d-none"></div>

                <form id="createEventForm">
                    <div class="mb-3">
                        <label class="form-label">Title</label>
                        <input type="text" id="title" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Description</label>
                        <textarea id="description" class="form-control"></textarea>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Location</label>
                        <input type="text" id="location" class="form-control" required>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label">Start At</label>
                            <input type="datetime-local" id="event_start_at" class="form-control" required>
                        </div>

                        <div class="col-md-4 mb-3">
                            <label class="form-label">End At</label>
                            <input type="datetime-local" id="event_end_at" class="form-control" required>
                        </div>

                        <div class="col-md-4 mb-3">
                            <label class="form-label">Registration Deadline</label>
                            <input type="datetime-local" id="registration_deadline" class="form-control" required>
                        </div>
                    </div>

                    <div class="row">
                        <div class="col-md-4 mb-3">
                            <label class="form-label">Total Seats</label>
                            <input type="number" id="total_seats" class="form-control" required>
                        </div>

                        <div class="col-md-4 mb-3">
                            <label class="form-label">Price</label>
                            <input type="number" id="price" class="form-control" required>
                        </div>
                    </div>

                    <button type="submit" class="btn btn-primary w-100">Create Event</button>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
document.getElementById('createEventForm').addEventListener('submit', async function(e) {
    e.preventDefault();

    const box = document.getElementById('messageBox');
    box.className = 'alert d-none';

    try {
        const data = await apiRequest('/admin/events', {
            method: 'POST',
            body: JSON.stringify({
                title: document.getElementById('title').value,
                description: document.getElementById('description').value || null,
                location: document.getElementById('location').value,
                event_start_at: document.getElementById('event_start_at').value,
                event_end_at: document.getElementById('event_end_at').value,
                registration_deadline: document.getElementById('registration_deadline').value,
                total_seats: parseInt(document.getElementById('total_seats').value),
                price: parseInt(document.getElementById('price').value),
            })
        });

        box.className = 'alert alert-success';
        box.innerText = data.message || 'Event created successfully.';
        this.reset();
    } catch (error) {
        box.className = 'alert alert-danger';
        box.innerText = error.message || 'Failed to create event.';
    }
});
</script>
@endpush