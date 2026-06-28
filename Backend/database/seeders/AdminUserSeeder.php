<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class AdminUserSeeder extends Seeder
{
    public function run(): void
    {
        User::updateOrCreate(
            ['email' => 'admin@example.com'],
            [
                'full_name' => 'System Admin',
                'phone_number' => '0999999991',
                'password' => Hash::make('12345678'),
                'role' => 'admin',
                'status' => 'active',
                'two_factor_enabled' => false,
                'two_factor_secret' => null,
            ]
        );
    }
}