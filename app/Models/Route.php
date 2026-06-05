<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Route extends Model
{
    protected $fillable = ['name', 'pos_user_id', 'date', 'status'];

    public function posUser()
    {
        return $this->belongsTo(User::class, 'pos_user_id');
    }

    public function customers()
    {
        return $this->belongsToMany(Customer::class, 'route_customers')
                    ->withPivot('sort_order')
                    ->orderByPivot('sort_order')
                    ->withTimestamps();
    }

    public function orders()
    {
        return $this->hasMany(Order::class);
    }

    public function shift()
    {
        return $this->hasOne(Shift::class);
    }
}