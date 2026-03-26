<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Services\FirestoreService;

class CategorySeeder extends Seeder
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    public function run()
    {
        $categories = [
            1 => "Electronics",
            2 => "Fashion",
            3 => "Cars",
            4 => "Home Appliances",
            5 => "Furniture",
            6 => "Books",
            7 => "Sports",
            8 => "Toys",
            9 => "Beauty",
        ];

        $this->command->info('Starting category seeding...');
        $successCount = 0;
        $failCount = 0;

        foreach ($categories as $id => $name) {
            try {
                $categoryData = [
                    'category_id' => $id,
                    'category_name' => $name,
                    'created_at' => now()->toDateTimeString(),
                    'updated_at' => now()->toDateTimeString(),
                ];

                // Seed to Firestore (PRIMARY)
                if ($this->firestoreService->isEnabled()) {
                    $firestoreResult = $this->firestoreService->setDocument(
                        'categories',
                        (string)$id,
                        $categoryData
                    );

                    if ($firestoreResult) {
                        $this->command->info("✓ Firestore: {$id} - {$name}");
                    } else {
                        $this->command->error("✗ Firestore failed: {$id} - {$name}");
                        $failCount++;
                        continue;
                    }
                } else {
                    $this->command->warn("⚠ Firestore not enabled, skipping cloud sync for: {$id} - {$name}");
                }

                // Seed to MySQL (CACHE)
                try {
                    DB::table('categories')->updateOrInsert(
                        ['category_id' => $id],
                        [
                            'category_name' => $name,
                            'created_at' => now(),
                            'updated_at' => now(),
                        ]
                    );
                    $this->command->info("✓ MySQL cache: {$id} - {$name}");
                } catch (\Exception $e) {
                    $this->command->warn("⚠ MySQL cache failed (non-critical): {$id} - {$name}");
                    \Log::warning('MySQL category seeding failed', [
                        'category_id' => $id,
                        'error' => $e->getMessage()
                    ]);
                }

                $successCount++;

            } catch (\Exception $e) {
                $this->command->error("✗ Failed to seed category {$id} - {$name}: {$e->getMessage()}");
                \Log::error('Category seeding failed', [
                    'category_id' => $id,
                    'category_name' => $name,
                    'error' => $e->getMessage()
                ]);
                $failCount++;
            }
        }

        $this->command->newLine();
        $this->command->info("========================================");
        $this->command->info("Category Seeding Complete!");
        $this->command->info("Success: {$successCount}");
        if ($failCount > 0) {
            $this->command->error("Failed: {$failCount}");
        }
        $this->command->info("========================================");
    }
}