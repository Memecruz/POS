<?php

namespace App\Models;

use Laravel\Sanctum\HasApiTokens;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;

class User extends Authenticatable
{
    use HasApiTokens, Notifiable;

    protected $fillable = ['name', 'username', 'password', 'role'];
    protected $hidden = ['password'];
    protected $casts = ['password' => 'hashed'];

    public function routes()
    {
        return $this->hasMany(Route::class, 'pos_user_id');
    }

    public function shifts()
    {
        return $this->hasMany(Shift::class, 'pos_user_id');
    }
}