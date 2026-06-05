<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{
    protected $fillable = ['name', 'category'];

    public function customerPrices()
    {
        return $this->hasMany(CustomerPrice::class);
    }
}