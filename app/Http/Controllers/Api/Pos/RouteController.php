<?php

namespace App\Http\Controllers\Api\Pos;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Route;

class RouteController extends Controller
{
    // Get today's assigned route for the logged-in POS
    public function today(Request $request)
    {
        $route = Route::where('pos_user_id', $request->user()->id)
            ->where('date', today())
            ->where('status', 'open')
            ->with(['customers' => function ($q) {
                $q->orderByPivot('sort_order');
            }])
            ->first();

        if (!$route) {
            return response()->json([
                'message' => 'No route assigned for today.'
            ], 404);
        }

        return response()->json([
            'id'     => $route->id,
            'name'   => $route->name,
            'date'   => $route->date,
            'status' => $route->status,
            'customers' => $route->customers->map(fn($c) => [
                'id'         => $c->id,
                'name'       => $c->name,
                'balance'    => $c->balance,
                'sort_order' => $c->pivot->sort_order,
                'order'      => $route->orders()
                    ->where('customer_id', $c->id)
                    ->first()?->only(['id', 'status', 'total_amount']),
            ]),
        ]);
    }
}