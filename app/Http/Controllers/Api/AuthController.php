<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use App\Models\User;
use App\Models\Route;

class AuthController extends Controller
{
    public function login(Request $request)
    {
        $request->validate([
            'username' => 'required|string',
            'password' => 'required|string',
        ]);

        $user = User::where('username', $request->username)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json([
                'message' => 'Invalid username or password.'
            ], 401);
        }

        // Delete old tokens
        $user->tokens()->delete();

        // Create new token
        $token = $user->createToken('auth_token')->plainTextToken;

        // If POS — check if there's an open route assigned today
        $route = null;
        if ($user->role === 'pos') {
            $route = Route::where('pos_user_id', $user->id)
                ->where('date', today())
                ->where('status', 'open')
                ->first();
        }

        return response()->json([
            'token' => $token,
            'user'  => [
                'id'    => $user->id,
                'name'  => $user->name,
                'role'  => $user->role,
            ],
            'route' => $route ? [
                'id'   => $route->id,
                'name' => $route->name,
                'date' => $route->date,
            ] : null,
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->tokens()->delete();

        return response()->json(['message' => 'Logged out successfully.']);
    }

    public function me(Request $request)
    {
        return response()->json([
            'user' => [
                'id'   => $request->user()->id,
                'name' => $request->user()->name,
                'role' => $request->user()->role,
            ]
        ]);
    }
}