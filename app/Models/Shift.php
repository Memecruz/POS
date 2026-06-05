<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Shift extends Model
{
    protected $fillable = [
        'route_id', 'pos_user_id', 'opened_at', 'closed_at',
        'total_sales', 'total_collected', 'total_utang'
    ];

    public function route()
    {
        return $this->belongsTo(Route::class);
    }

    public function posUser()
    {
        return $this->belongsTo(User::class, 'pos_user_id');
    }
}