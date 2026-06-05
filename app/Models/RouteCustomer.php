<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class RouteCustomer extends Model
{
    protected $fillable = ['route_id', 'customer_id', 'sort_order'];
}