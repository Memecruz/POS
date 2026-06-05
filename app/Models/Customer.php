<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Customer extends Model
{
    protected $fillable = ['name', 'balance'];

    public function prices()
    {
        return $this->hasMany(CustomerPrice::class);
    }

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function routes()
    {
        return $this->belongsToMany(Route::class, 'route_customers')
                    ->withPivot('sort_order')
                    ->withTimestamps();
    }
}