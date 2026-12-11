<?php

namespace Database\Seeders;

use App\Models\Event;
use App\Models\Venue;
use Illuminate\Database\Seeder;

class EventSeeder extends Seeder
{
    public function run(): void
    {
        $venue1 = Venue::where(
            'name', 'University Conference Center'
        )->firstOrFail();

        $venue2 = Venue::where(
            'name', 'Community Event Hall'
        )->firstOrFail();

        $venue3 = Venue::where(
            'name', 'Downtown Convention Center'
        )->firstOrFail();

        $events = [
            [
                'name' => 'Technology Conference',
                'description' => 'A conference covering new technology.',
                'event_date' => '2027-02-15 10:00:00',
                'venue_id' => $venue1->id,
            ],
            [
                'name' => 'Community Fundraiser',
                'description' => 'A fundraiser for the local community.',
                'event_date' => '2027-03-10 18:00:00',
                'venue_id' => $venue2->id,
            ],
            [
                'name' => 'Career Fair',
                'description' => 'An event connecting students with employers.',
                'event_date' => '2027-04-20 09:00:00',
                'venue_id' => $venue3->id,
            ],
        ];

        foreach ($events as $eventData) {
            Event::firstOrCreate(
                [
                    'name' => $eventData['name'],
                    'event_date' => $eventData['event_date'],
                    'venue_id' => $eventData['venue_id'],
                ],
                $eventData
            );
        }
    }
}