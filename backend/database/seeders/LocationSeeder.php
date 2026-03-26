<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;
use App\Services\FirestoreService;

class LocationSeeder extends Seeder
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    public function run()
    {
        $locations = [
            1 => "Adrar",
            2 => "Chlef",
            3 => "Laghouat",
            4 => "Oum El Bouaghi",
            5 => "Batna",
            6 => "Béjaïa",
            7 => "Biskra",
            8 => "Béchar",
            9 => "Blida",
            10 => "Bouira",
            11 => "Tamanrasset",
            12 => "Tébessa",
            13 => "Tlemcen",
            14 => "Tiaret",
            15 => "Tizi Ouzou",
            16 => "Algiers",
            17 => "Djelfa",
            18 => "Jijel",
            19 => "Sétif",
            20 => "Saïda",
            21 => "Skikda",
            22 => "Sidi Bel Abbès",
            23 => "Annaba",
            24 => "Guelma",
            25 => "Constantine",
            26 => "Médéa",
            27 => "Mostaganem",
            28 => "M'Sila",
            29 => "Mascara",
            30 => "Ouargla",
            31 => "Oran",
            32 => "El Bayadh",
            33 => "Illizi",
            34 => "Bordj Bou Arréridj",
            35 => "Boumerdès",
            36 => "El Tarf",
            37 => "Tindouf",
            38 => "Tissemsilt",
            39 => "El Oued",
            40 => "Khenchela",
            41 => "Souk Ahras",
            42 => "Tipaza",
            43 => "Mila",
            44 => "Aïn Defla",
            45 => "Naâma",
            46 => "Aïn Témouchent",
            47 => "Ghardaïa",
            48 => "Relizane",
            49 => "El M'Ghair",
            50 => "El Menia",
            51 => "Ouled Djellal",
            52 => "Bordj Badji Mokhtar",
            53 => "Béni Abbès",
            54 => "Timimoun",
            55 => "Touggourt",
            56 => "Djanet",
            57 => "In Salah",
            58 => "In Guezzam",
        ];

        $this->command->info('Starting location seeding...');
        $successCount = 0;
        $failCount = 0;

        foreach ($locations as $id => $name) {
            try {
                $locationData = [
                    'location_id' => $id,
                    'wilaya' => $name,
                    'created_at' => now()->toDateTimeString(),
                    'updated_at' => now()->toDateTimeString(),
                ];

                // Seed to Firestore (PRIMARY)
                if ($this->firestoreService->isEnabled()) {
                    $firestoreResult = $this->firestoreService->setDocument(
                        'locations',
                        (string)$id,
                        $locationData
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
                    DB::table('locations')->updateOrInsert(
                        ['location_id' => $id],
                        ['wilaya' => $name]
                    );
                    $this->command->info("✓ MySQL cache: {$id} - {$name}");
                } catch (\Exception $e) {
                    $this->command->warn("⚠ MySQL cache failed (non-critical): {$id} - {$name}");
                    \Log::warning('MySQL location seeding failed', [
                        'location_id' => $id,
                        'error' => $e->getMessage()
                    ]);
                }

                $successCount++;

            } catch (\Exception $e) {
                $this->command->error("✗ Failed to seed location {$id} - {$name}: {$e->getMessage()}");
                \Log::error('Location seeding failed', [
                    'location_id' => $id,
                    'wilaya' => $name,
                    'error' => $e->getMessage()
                ]);
                $failCount++;
            }
        }

        $this->command->newLine();
        $this->command->info("========================================");
        $this->command->info("Location Seeding Complete!");
        $this->command->info("Success: {$successCount}");
        if ($failCount > 0) {
            $this->command->error("Failed: {$failCount}");
        }
        $this->command->info("========================================");
    }
}