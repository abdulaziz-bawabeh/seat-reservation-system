<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class EventLog extends Model
{
    use HasFactory;
    protected $table = 'event_logs';

    public $timestamps = true;
    const UPDATED_AT = null;

    protected $fillable = [
        'event_id',
        'performed_by',
        'action',
        'description',
        'old_values',
        'new_values',
        'edited_columns',
    ];

    protected $casts = [
        'old_values' => 'array',
        'new_values' => 'array',
        'edited_columns' => 'array',
        'created_at' => 'datetime',
    ];

    public function event()
    {
        return $this->belongsTo(Event::class);
    }

    public function performer()
    {
        return $this->belongsTo(User::class, 'performed_by');
    }

}
