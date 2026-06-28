<?php

namespace App\Console\Commands;

use App\Models\Event;
use App\Models\EventLog;
use Illuminate\Console\Command;

class UpdateEventStatus extends Command
{
    protected $signature = 'events:update-status';

    protected $description = 'Update event status based on registration deadline and event end time';

    public function handle()
    {
        $now = now();

        $endedCount = 0;
        $registrationClosedCount = 0;

        // 1) إذا انتهى وقت الحدث نفسه -> ended
        Event::whereIn('status', ['active', 'registration_closed'])
            ->where('event_end_at', '<', $now)
            ->chunkById(100, function ($events) use (&$endedCount) {
                foreach ($events as $event) {
                    $oldStatus = $event->status;

                    $event->update([
                        'status' => 'ended',
                    ]);

                    EventLog::create([
                        'event_id' => $event->id,
                        'performed_by' => null,
                        'action' => 'ended',
                        'description' => 'Event automatically marked as ended by command.',
                        'old_values' => [
                            'status' => $oldStatus,
                        ],
                        'new_values' => [
                            'status' => 'ended',
                        ],
                        'edited_columns' => ['status'],
                    ]);

                    $endedCount++;
                }
            });

        // 2) إذا انتهى التسجيل والحدث لم ينته بعد -> registration_closed
        Event::where('status', 'active')
            ->where('registration_deadline', '<', $now)
            ->where('event_end_at', '>=', $now)
            ->chunkById(100, function ($events) use (&$registrationClosedCount) {
                foreach ($events as $event) {
                    $oldStatus = $event->status;

                    $event->update([
                        'status' => 'registration_closed',
                    ]);

                    EventLog::create([
                        'event_id' => $event->id,
                        'performed_by' => null,
                        'action' => 'registration_closed',
                        'description' => 'Registration automatically closed by command.',
                        'old_values' => [
                            'status' => $oldStatus,
                        ],
                        'new_values' => [
                            'status' => 'registration_closed',
                        ],
                        'edited_columns' => ['status'],
                    ]);

                    $registrationClosedCount++;
                }
            });

        $this->info("Ended events updated: {$endedCount}");
        $this->info("Registration closed events updated: {$registrationClosedCount}");

        return Command::SUCCESS;
    }
}
// php artisan migrate:fresh --seed
// php artisan schedule:work
// php artisan seat:race 1 3