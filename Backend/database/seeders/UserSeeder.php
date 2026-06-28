<?php

namespace Database\Seeders;

use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class UserSeeder extends Seeder
{
    public function run(): void
    {
        for ($i = 1; $i <= 20; $i++) {
            User::updateOrCreate(
                ['email' => "user{$i}@example.com"],
                [
                    'full_name' => "User {$i}",
                    'phone_number' => '0999999' . str_pad((string) $i, 3, '0', STR_PAD_LEFT),
                    'password' => Hash::make('12345678'),
                    'role' => 'user',
                    'status' => 'active',
                    'two_factor_enabled' => false,
                    'two_factor_secret' => null,
                ]
            );
        }
    }
}