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
        Schema::create('events', function (Blueprint $table) {
            $table->id();
            $table->string('title');
            $table->text('description')->nullable();
            $table->string('location');
            $table->dateTime('event_start_at');
            $table->dateTime('event_end_at');
            $table->dateTime('registration_deadline');
            $table->unsignedInteger('total_seats');
            $table->unsignedInteger('available_seats');
            $table->integer('price')->default(0);
            $table->enum('status', ['active', 'registration_closed', 'ended', 'cancelled'])->default('active');
            $table->foreignId('created_by')->constrained('users')->cascadeOnUpdate()->restrictOnDelete();
            $table->timestamps();
            $table->softDeletes();

            $table->index('status');
            $table->index('registration_deadline');
            $table->index('event_start_at');
            $table->index('event_end_at');
        });
    }
    

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('events');
    }
};
