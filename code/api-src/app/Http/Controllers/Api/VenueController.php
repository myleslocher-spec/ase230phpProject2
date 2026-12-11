<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Venue;

class VenueController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index()
    {
        return response()->json(Venue::all());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $data = $request->validate([
            'name' => 'required|string|max:150',
            'address' => 'required|string|max:255',
            'capacity' => 'required|integer|min:1|max:999999',
        ]);

        $venue = Venue::create($data);

        return response()->json([
            'id' => $venue->id,
            'message' => 'Venue created'
        ], 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(Venue $venue)
    {
        return response()->json($venue);
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, Venue $venue)
    {
        $data = $request->validate([
            'name' => 'required|string|max:150',
            'address' => 'required|string|max:255',
            'capacity' => 'required|integer|min:1|max:999999',
        ]);

        $venue->update($data);

        return response()->json($venue);
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(Venue $venue)
    {
        $venue->delete();

        return response()->json([
            'message' => 'Venue deleted successfully'
        ]);
    }
}
