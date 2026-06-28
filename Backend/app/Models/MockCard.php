<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class MockCard extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id',
        'card_holder_name',
        'card_number_masked',
        'brand',
        'exp_month',
        'exp_year',
        'pin_hash',
        'balance',
        'currency',
        'status',
    ];

    protected $hidden = [
        'pin_hash',
    ];

    protected $casts = [
        'balance' => 'integer',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }
}