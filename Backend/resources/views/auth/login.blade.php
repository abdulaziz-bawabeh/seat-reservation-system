@extends('layouts.guest')

@section('title', 'Login')

@section('content')
<div class="row justify-content-center">
    <div class="col-md-5">
        <div class="card border-0 shadow rounded-4">
            <div class="card-body p-4">
                <h3 class="text-center mb-4">Login</h3>

                <div id="errorBox" class="alert alert-danger d-none"></div>

                <form id="loginForm">
                    <div class="mb-3">
                        <label class="form-label">Email Address</label>
                        <input type="email" id="email" class="form-control" required>
                    </div>

                    <div class="mb-3">
                        <label class="form-label">Password</label>
                        <input type="password" id="password" class="form-control" required>
                    </div>

                    <button type="submit" class="btn btn-primary w-100">Login</button>
                </form>

                <div class="text-center mt-3">
                    <a href="/register">Create Account</a> |
                    <a href="/reset-password">Reset Password</a>
                </div>

                <div id="twoFactorBox" class="alert alert-info d-none mt-4">
                    <h5 class="mb-3">Google Authenticator Setup</h5>

                    <p class="mb-2">
                        <strong>Secret Key:</strong>
                        <span id="secretKeyText"></span>
                    </p>

                    <div id="qrCodeBox" class="mt-3"></div>

                    <small class="text-muted d-block mt-3">
                        Scan this QR code with Google Authenticator or copy the secret key manually.
                    </small>

                    <div class="mt-3">
                        <button id="continueBtn" class="btn btn-success w-100">
                            Continue
                        </button>
                    </div>
                </div>
            </div>
        </div>
    </div>
</div>
@endsection

@push('scripts')
<script src="https://cdnjs.cloudflare.com/ajax/libs/qrcodejs/1.0.0/qrcode.min.js"></script>

<script>
document.getElementById('loginForm').addEventListener('submit', async function(e) {
    e.preventDefault();

    const errorBox = document.getElementById('errorBox');
    const twoFactorBox = document.getElementById('twoFactorBox');
    const secretKeyText = document.getElementById('secretKeyText');
    const qrCodeBox = document.getElementById('qrCodeBox');

    errorBox.classList.add('d-none');
    errorBox.innerText = '';
    twoFactorBox.classList.add('d-none');
    secretKeyText.innerText = '';
    qrCodeBox.innerHTML = '';

    try {
        const response = await fetch('/api/login', {
            method: 'POST',
            headers: {
                'Accept': 'application/json',
                'Content-Type': 'application/json'
            },
            body: JSON.stringify({
                email: document.getElementById('email').value,
                password: document.getElementById('password').value
            })
        });

        const data = await response.json();

        if (!response.ok) {
            throw data;
        }

        localStorage.setItem('token', data.token);
        localStorage.setItem('user', JSON.stringify(data.user));

        // يظهر فقط إذا رجع من الـ API
        if (data.secret && data.otpauth_url) {
            twoFactorBox.classList.remove('d-none');
            secretKeyText.innerText = data.secret;

            new QRCode(qrCodeBox, {
                text: data.otpauth_url,
                width: 180,
                height: 180
            });

            document.getElementById('continueBtn').onclick = function () {
                if (data.role === 'admin') {
                    window.location.href = '/admin/dashboard';
                } else {
                    window.location.href = '/user/dashboard';
                }
            };

            return;
        }

        if (data.role === 'admin') {
            window.location.href = '/admin/dashboard';
        } else {
            window.location.href = '/user/dashboard';
        }

    } catch (error) {
        errorBox.innerText = error.message || 'Login failed.';
        errorBox.classList.remove('d-none');
    }
});
</script>
@endpush