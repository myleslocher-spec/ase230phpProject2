<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Event;

class EventController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return response()->json(Event::all());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:150',
            'description' => 'required|string',
            'event_date' => 'required|date_format:Y-m-d H:i:s',
            'venue_id' => 'required|integer|min:1|exists:venues,id',
        ]);

        $event = Event::create($data);

        return response()->json([
            'id' => $event->id,
            'message' => 'Event created'
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Event $event)
    {
        return response()->json($event);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Event $event)
    {
        $data = $request->validate([
            'name' => 'required|string|max:150',
            'description' => 'required|string',
            'event_date' => 'required|date_format:Y-m-d H:i:s',
            'venue_id' => 'required|integer|min:1|exists:venues,id',
        ]);

        $event->update($data);

        return response()->json($event);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Event $event)
    {
        $event->delete();

        return response()->json([
            'message' => 'Event deleted successfully'
        ]);
    }
}
