<?php

namespace Database\Seeders;

use App\Models\MockCard;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class MockCardSeeder extends Seeder
{
    public function run(): void
    {
        $users = User::where('role', 'user')->get();

        foreach ($users as $user) {
            MockCard::updateOrCreate(
                ['user_id' => $user->id],
                [
                    'card_holder_name' => $user->full_name,
                    'card_number_masked' => '**** **** **** 1111',
                    'brand' => 'visa',
                    'exp_month' => 12,
                    'exp_year' => 2028,
                    'pin_hash' => Hash::make('1234'),
                    'balance' => 100000,
                    'currency' => 'USD',
                    'status' => 'active',
                ]
            );
        }
    }
}