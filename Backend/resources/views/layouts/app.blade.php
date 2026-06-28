<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>@yield('title', 'Event Booking System')</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <style>
        body {
            background-color: #f8f9fa;
        }

        .sidebar {
            min-height: 100vh;
            background-color: #212529;
        }

        .sidebar a {
            text-decoration: none;
        }

        .sidebar .nav-link {
            color: #f8f9fa;
            border-radius: 8px;
            padding: 10px 12px;
            margin-bottom: 6px;
        }

        .sidebar .nav-link:hover {
            background-color: #343a40;
            color: #ffffff;
        }

        .content-wrapper {
            min-height: 100vh;
        }
    </style>
</head>
<body>
    <div class="container-fluid">
        <div class="row">
            <aside class="col-md-3 col-lg-2 sidebar text-white p-3">
                <h4 class="mb-4">Event Booking</h4>

                <div class="mb-4">
                    <div id="userName" class="fw-bold">User</div>
                    <div id="userRole" class="small text-warning">-</div>
                </div>

                <nav id="sidebarMenu" class="nav flex-column"></nav>

                <div class="mt-4">
                    <button class="btn btn-danger w-100" onclick="logout()">Logout</button>
                </div>
            </aside>

            <main class="col-md-9 col-lg-10 p-4 content-wrapper">
                <div class="mb-4">
                    <h2 class="mb-1">@yield('title')</h2>
                    <p class="text-muted mb-0">@yield('subtitle')</p>
                </div>

                @yield('content')
            </main>
        </div>
    </div>

    <script>
        const API_BASE = '/api';

        function getToken() {
            return localStorage.getItem('token');
        }

        function getUser() {
            try {
                return JSON.parse(localStorage.getItem('user'));
            } catch {
                return null;
            }
        }

        async function apiRequest(url, options = {}) {
            const token = getToken();

            const response = await fetch(API_BASE + url, {
                headers: {
                    'Accept': 'application/json',
                    'Content-Type': 'application/json',
                    ...(token ? { Authorization: `Bearer ${token}` } : {})
                },
                ...options
            });

            const data = await response.json();

            if (!response.ok) throw data;

            return data;
        }

        async function logout() {
            try {
                await apiRequest('/logout', { method: 'POST' });
            } catch (e) {}

            localStorage.removeItem('token');
            localStorage.removeItem('user');
            window.location.href = '/login';
        }

        function renderSidebar() {
            const user = getUser();

            if (!user) {
                window.location.href = '/login';
                return;
            }

            document.getElementById('userName').innerText = user.full_name ?? 'User';
            document.getElementById('userRole').innerText = user.role ?? '-';

            const sidebarMenu = document.getElementById('sidebarMenu');

            if (user.role === 'admin') {
                sidebarMenu.innerHTML = `
                    <a href="/admin/dashboard" class="nav-link">Dashboard</a>
                    <a href="/admin/events" class="nav-link">Events</a>
                    <a href="/admin/events/create" class="nav-link">Create Event</a>
                    <a href="/admin/participants/events" class="nav-link">Participants</a>
                    <a href="/admin/logs/events" class="nav-link">Event Logs</a>
                    <a href="/admin/logs/bookings" class="nav-link">Booking Logs</a>
                    <a href="/admin/logs/logins" class="nav-link">Login Logs</a>
                `;
            } else {
                sidebarMenu.innerHTML = `
                    <a href="/user/dashboard" class="nav-link">Dashboard</a>
                    <a href="/user/events" class="nav-link">Available Events</a>
                    <a href="/user/cancelled-events" class="nav-link">Cancelled Events</a>
                    <a href="/user/my-cancelled-events" class="nav-link">My Cancelled Events</a>
                    <a href="/user/bookings" class="nav-link">My Bookings</a>
                    <a href="/user/change-password" class="nav-link">Change Password</a>
                `;
            }
        }

        document.addEventListener('DOMContentLoaded', renderSidebar);
    </script>

    @stack('scripts')
</body>
</html>