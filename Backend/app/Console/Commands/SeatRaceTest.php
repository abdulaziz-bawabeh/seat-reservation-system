<?php

namespace App\Console\Commands;

use App\Models\User;
use GuzzleHttp\Client;
use GuzzleHttp\Promise\Utils;
use Illuminate\Console\Command;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class SeatRaceTest extends Command
{
    /**
     * تعريف اسم الأمر والمعاملات والخيارات التي يستقبلها من terminal.
     *
     * event_id  : رقم الحدث
     * seat_id   : رقم الكرسي المراد اختبار الحجز عليه
     * requests  : عدد الطلبات المتزامنة
     * pin       : رقم PIN المستخدم في الحجز
     * base      : رابط السيرفر المحلي
     * create-users : إذا لم يوجد عدد كافٍ من المستخدمين، يتم إنشاء مستخدمين إضافيين تلقائيًا
     */
    protected $signature = 'seat:race
                            {event_id : Event ID}
                            {seat_id : Seat ID}
                            {--requests=20 : Number of concurrent requests}
                            {--pin=1234 : Card PIN}
                            {--base=http://127.0.0.1:8000 : Base URL}
                            {--create-users : Create missing users automatically}';

    /**
     * وصف مختصر للأمر يظهر في artisan list
     */
    protected $description = 'Send concurrent booking requests for the same seat using different users';

    public function handle(): int
    {
        // قراءة المعاملات والخيارات القادمة من terminal
        $eventId = (int) $this->argument('event_id');
        $seatId = (int) $this->argument('seat_id');
        $requestsCount = (int) $this->option('requests');
        $pin = (string) $this->option('pin');
        $baseUrl = rtrim((string) $this->option('base'), '/');
        $createUsers = (bool) $this->option('create-users');

        // جلب عدد من المستخدمين العاديين النشطين حسب العدد المطلوب
        $users = User::query()
            ->where('role', 'user')
            ->where('status', 'active')
            ->orderBy('id')
            ->take($requestsCount)
            ->get();

        // إذا كان عدد المستخدمين أقل من المطلوب
        // ومع تفعيل خيار create-users
        // سيتم إنشاء مستخدمين جدد تلقائيًا
        if ($users->count() < $requestsCount && $createUsers) {
            $missing = $requestsCount - $users->count();
            $this->warn("Only {$users->count()} active users found. Creating {$missing} additional users...");

            for ($i = 1; $i <= $missing; $i++) {
                $suffix = Str::lower(Str::random(8));

                $users->push(User::create([
                    'full_name' => "Race User {$suffix}",
                    'email' => "race_{$suffix}@example.com",
                    'phone_number' => '079' . str_pad((string) random_int(1000000, 9999999), 7, '0', STR_PAD_LEFT),
                    'password' => Hash::make('password123'),
                    'role' => 'user',
                    'status' => 'active',
                    'two_factor_enabled' => false,
                ]));
            }

            // إعادة ضبط القائمة لتأخذ العدد المطلوب فقط
            $users = $users->take($requestsCount)->values();
        }

        // إذا بقي العدد أقل من المطلوب بعد ذلك، يتوقف الأمر
        if ($users->count() < $requestsCount) {
            $this->error("Not enough active users. Found {$users->count()}, required {$requestsCount}.");
            $this->line("Run again with --create-users or create more users manually.");
            return self::FAILURE;
        }

        // إنشاء HTTP Client لإرسال الطلبات إلى الـ API
        $client = new Client([
            'base_uri' => $baseUrl,
            'http_errors' => false, // لا يوقف التنفيذ عند أخطاء 4xx و 5xx
            'timeout' => 30,
        ]);

        // مصفوفة لتجميع جميع الطلبات غير المتزامنة
        $promises = [];

        foreach ($users as $index => $user) {
            // إنشاء token جديد لكل مستخدم
            // حتى يتم إرسال الطلب كأنه صادر من مستخدم حقيقي مختلف
            $token = $user->createToken('seat_race_token')->plainTextToken;

            // البيانات المرسلة مع كل طلب حجز
            $payload = [
                'event_id' => $eventId,
                'seat_ids' => [$seatId],
                'pin' => $pin,

                // إذا لم يكن لدى المستخدم بطاقة مسبقًا
                // ستُستخدم هذه البيانات لإنشاء بطاقة mock card
                'card_holder_name' => $user->full_name,
                'card_number' => '411111111111' . str_pad((string) ($index + 1), 4, '0', STR_PAD_LEFT),
                'brand' => 'visa',
                'exp_month' => 12,
                'exp_year' => 2030,
            ];

            // إنشاء طلب غير متزامن postAsync لكل مستخدم
            $promises[$user->id] = $client->postAsync('/api/user/bookings', [
                'headers' => [
                    'Accept' => 'application/json',
                    'Authorization' => 'Bearer ' . $token,
                ],
                'json' => $payload,
            ]);
        }

        // تنفيذ جميع الطلبات وانتظار النتائج
        $results = Utils::settle($promises)->wait();

        $success = 0;
        $failed = 0;

        // تحليل النتائج النهائية لكل مستخدم
        foreach ($results as $userId => $result) {
            if ($result['state'] === 'fulfilled') {
                $response = $result['value'];
                $status = $response->getStatusCode();
                $body = (string) $response->getBody();

                // إذا كان status code من 200 إلى 299 نعد الطلب ناجحًا
                if ($status >= 200 && $status < 300) {
                    $success++;
                    $this->info("User #{$userId}: SUCCESS ({$status})");
                } else {
                    $failed++;
                    $this->warn("User #{$userId}: FAILED ({$status})");
                    $this->line($body);
                }
            } else {
                // في حال فشل الطلب نفسه قبل الحصول على response
                $failed++;
                $this->error("User #{$userId}: ERROR");
                $this->line($result['reason']->getMessage());
            }
        }

        // طباعة الملخص النهائي
        $this->newLine();
        $this->info("Successful requests: {$success}");
        $this->info("Failed requests: {$failed}");

        return self::SUCCESS;
    }
}