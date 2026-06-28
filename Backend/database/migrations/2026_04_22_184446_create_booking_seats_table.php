<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('booking_seats', function (Blueprint $table) {
            $table->id();

            $table->foreignId('booking_id')->constrained('bookings')->cascadeOnUpdate()->cascadeOnDelete();
            $table->foreignId('seat_id')->constrained('seats')->cascadeOnUpdate()->restrictOnDelete();

            $table->enum('status', ['booked', 'cancelled'])->default('booked');
            $table->timestamp('cancelled_at')->nullable();

            $table->timestamps();

            $table->unique(['booking_id', 'seat_id']);
            $table->index(['booking_id', 'status']);
            $table->index(['seat_id', 'status']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('booking_seats');
    }
};