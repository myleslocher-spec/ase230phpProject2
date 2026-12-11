<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Event extends Model
{
    protected $fillable = [
        'name',
        'description',
        'event_date',
        'venue_id',
    ];

    protected $casts = [
        'venue_id' => 'integer',
    ];
}