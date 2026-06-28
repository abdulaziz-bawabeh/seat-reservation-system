@extends('layouts.app')

@section('title', 'Change Password')
@section('subtitle', 'Update your account password.')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6">
        <div class="card border-0 shadow-sm rounded-4">
            <div class="card-body">
                <h4 class="mb-3">Change Password</h4>

                <div id="messageBox" class="alert d-none"></div>

                <form id="changePasswordForm">
                    <div class="mb-3">
                        <label class="form-label">Current Password</label>
                        <input type="password" id="current_password" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">New Password</label>
                        <input type="password" id="password" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Confirm New Password</label>
                        <input type="password" id="password_confirmation" class="form-control" required>
                    </div>

                    <button type="submit" class="btn btn-primary w-100">Update Password</button>
                </form>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
document.getElementById('changePasswordForm').addEventListener('submit', async function(e) {
    e.preventDefault();

    const box = document.getElementById('messageBox');
    box.className = 'alert d-none';

    try {
        const data = await apiRequest('/user/change-password', {
            method: 'POST',
            body: JSON.stringify({
                current_password: document.getElementById('current_password').value,
                password: document.getElementById('password').value,
                password_confirmation: document.getElementById('password_confirmation').value
            })
        });

        box.className = 'alert alert-success';
        box.innerText = data.message || 'Password updated successfully.';
        this.reset();
    } catch (error) {
        box.className = 'alert alert-danger';
        box.innerText = error.message || 'Failed to update password.';
    }
});
</script>
@endpush