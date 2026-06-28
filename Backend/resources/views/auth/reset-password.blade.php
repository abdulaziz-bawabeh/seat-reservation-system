@extends('layouts.guest')

@section('title', 'Reset Password')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-6 col-lg-5">
        <div class="card border-0 shadow rounded-4">
            <div class="card-body p-4">
                <h3 class="text-center mb-4">Reset Password</h3>

                <div id="errorBox" class="alert alert-danger d-none"></div>
                <div id="successBox" class="alert alert-success d-none"></div>

                <form id="resetPasswordForm">
                    <div class="mb-3">
                        <label class="form-label">Email</label>
                        <input type="email" id="email" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">OTP</label>
                        <input type="text" id="otp" class="form-control" maxlength="6" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">New Password</label>
                        <input type="password" id="password" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Confirm New Password</label>
                        <input type="password" id="password_confirmation" class="form-control" required>
                    </div>

                    <button type="submit" class="btn btn-primary w-100">Reset Password</button>
                </form>

                <div class="text-center mt-3">
                    <a href="/login">Back to Login</a>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script>
document.getElementById('resetPasswordForm').addEventListener('submit', async function(e) {
    e.preventDefault();

    const errorBox = document.getElementById('errorBox');
    const successBox = document.getElementById('successBox');

    errorBox.classList.add('d-none');
    successBox.classList.add('d-none');
    errorBox.innerText = '';
    successBox.innerText = '';

    try {
        const response = await fetch('/api/reset-password', {
            method: 'POST',
            headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                email: document.getElementById('email').value,
                otp: document.getElementById('otp').value,
                password: document.getElementById('password').value,
                password_confirmation: document.getElementById('password_confirmation').value
            })
        });

        const data = await response.json();

        if (!response.ok) {
            throw data;
        }

        successBox.innerText = data.message || 'Password reset successfully.';
        successBox.classList.remove('d-none');
        this.reset();
    } catch (error) {
        errorBox.innerText = error.message || 'Reset password failed.';
        errorBox.classList.remove('d-none');
    }
});
</script>
@endpush