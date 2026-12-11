<?php

namespace Database\Seeders;

use App\Models\Venue;
use Illuminate\Database\Seeder;

class VenueSeeder extends Seeder
{
    public function run(): void
    {
        $venues = [
            [
                'name' => 'University Conference Center',
                'address' => '100 University Drive',
                'capacity' => 250,
            ],
            [
                'name' => 'Community Event Hall',
                'address' => '200 Main Street',
                'capacity' => 150,
            ],
            [
                'name' => 'Downtown Convention Center',
                'address' => '300 Central Avenue',
                'capacity' => 500,
            ],
        ];

        foreach ($venues as $venueData) {
            Venue::firstOrCreate(
                ['name' => $venueData['name']],
                $venueData
            );
        }
    }
}