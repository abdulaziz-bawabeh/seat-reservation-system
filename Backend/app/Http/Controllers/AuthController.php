<?php

namespace App\Http\Controllers;

use App\Models\LoginLog;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Crypt;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Log;
use PragmaRX\Google2FA\Google2FA;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'full_name' => 'required|string|max:255',
            'email' => 'required|email|unique:users,email',
            'phone_number' => 'required|string|max:20|unique:users,phone_number',
            'password' => 'required|string|min:8|confirmed',
        ]);

        $user = User::create([
            'full_name' => $request->full_name,
            'email' => $request->email,
            'phone_number' => $request->phone_number,
            'password' => Hash::make($request->password),
            'role' => 'user',
            'status' => 'active',
            'two_factor_enabled' => false,
        ]);

        return response()->json([
            'message' => 'Account created successfully',
            'user' => $user,
        ], 201);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required|string',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            $logData = [
                'user_id' => null,
                'email_attempted' => $request->email,
                'action' => 'login_failed',
            ];

            LoginLog::create($logData);
            Log::channel('login_logs_file')->info('login_log_created', $logData);

            return response()->json([
                'message' => 'Invalid email or password',
            ], 401);
        }

        if ($user->status !== 'active') {
            $logData = [
                'user_id' => $user->id,
                'email_attempted' => $request->email,
                'action' => 'login_failed',
            ];

            LoginLog::create($logData);
            Log::channel('login_logs_file')->info('login_log_created', $logData);

            return response()->json([
                'message' => 'Your account is suspended',
            ], 403);
        }

        if (! Hash::check($request->password, $user->password)) {
            $logData = [
                'user_id' => $user->id,
                'email_attempted' => $request->email,
                'action' => 'login_failed',
            ];

            LoginLog::create($logData);
            Log::channel('login_logs_file')->info('login_log_created', $logData);

            return response()->json([
                'message' => 'Invalid email or password',
            ], 401);
        }

        $secret = null;
        $otpauthUrl = null;

        if ($user->role !== 'admin') {
            $google2fa = new Google2FA();

            if (! $user->two_factor_secret) {
                $secret = $google2fa->generateSecretKey();

                $user->update([
                    'two_factor_secret' => Crypt::encryptString($secret),
                    'two_factor_enabled' => true,
                ]);

                $issuer = config('app.name', 'EventBookingSystem');
                $label = $issuer . ':' . $user->email;

                $otpauthUrl = 'otpauth://totp/' . rawurlencode($label)
                    . '?secret=' . $secret
                    . '&issuer=' . rawurlencode($issuer);
            }
        }

        $tokenExpiry = $user->role === 'admin'
            ? now()->addMinutes(60)
            : now()->addMinutes(30);

        $token = $user->createToken(
            'auth_token',
            ['*'],
            $tokenExpiry
        )->plainTextToken;

        $logData = [
            'user_id' => $user->id,
            'email_attempted' => $request->email,
            'action' => 'login_success',
        ];

        LoginLog::create($logData);
        Log::channel('login_logs_file')->info('login_log_created', $logData);

        return response()->json([
            'message' => 'Login successful',
            'user' => $user,
            'token' => $token,
            'token_expires_at' => $tokenExpiry,
            'two_factor_enabled' => $user->two_factor_enabled,
            'secret' => $secret,
            'role' => $user->role,
            'otpauth_url' => $otpauthUrl,
            'note' => $secret
                ? 'Add this secret or URL to Google Authenticator. It is returned only when generated for the first time.'
                : null,
        ], 200);
    }

    public function logout(Request $request)
    {
        $user = $request->user();

        $logData = [
            'user_id' => $user->id,
            'email_attempted' => $user->email,
            'action' => 'logout',
        ];

        LoginLog::create($logData);
        Log::channel('login_logs_file')->info('login_log_created', $logData);

        $user->currentAccessToken()?->delete();

        return response()->json([
            'message' => 'Logged out successfully',
        ], 200);
    }

    public function forgotPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            return response()->json([
                'message' => 'User not found.',
            ], 404);
        }

        if (! $user->two_factor_secret) {
            return response()->json([
                'message' => 'Google Authenticator is not configured for this account.',
            ], 422);
        }

        return response()->json([
            'message' => 'Enter the OTP from Google Authenticator.',
            'email' => $user->email,
        ], 200);
    }

    public function resetPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'otp' => 'required|digits:6',
            'password' => 'required|string|min:8|confirmed',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user) {
            return response()->json([
                'message' => 'User not found.',
            ], 404);
        }

        if (! $user->two_factor_secret) {
            return response()->json([
                'message' => 'Google Authenticator is not configured for this account.',
            ], 422);
        }

        $google2fa = new Google2FA();
        $secret = Crypt::decryptString($user->two_factor_secret);

        $isValidOtp = $google2fa->verifyKey($secret, $request->otp);

        if (! $isValidOtp) {
            return response()->json([
                'message' => 'Invalid OTP.',
            ], 422);
        }

        $user->update([
            'password' => Hash::make($request->password),
        ]);

        $user->tokens()->delete();

        return response()->json([
            'message' => 'Password reset successfully.',
        ], 200);
    }

    public function changePassword(Request $request)
    {
        $request->validate([
            'current_password' => 'required|string',
            'password' => 'required|string|min:8|confirmed',
        ]);

        $user = $request->user();

        if (! Hash::check($request->current_password, $user->password)) {
            return response()->json([
                'message' => 'Current password is incorrect.',
            ], 422);
        }

        if (Hash::check($request->password, $user->password)) {
            return response()->json([
                'message' => 'New password cannot be the same as the current password.',
            ], 422);
        }

        $user->update([
            'password' => Hash::make($request->password),
        ]);

        $user->tokens()->delete();

        return response()->json([
            'message' => 'Password changed successfully. Please login again.',
        ], 200);
    }
}