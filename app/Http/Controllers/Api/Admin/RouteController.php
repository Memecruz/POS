<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Route;
use App\Models\Order;
use App\Models\Shift;

class RouteController extends Controller
{
    // List all routes
    public function index()
    {
        $routes = Route::with('posUser')
            ->orderByDesc('date')
            ->get()
            ->map(fn($r) => [
                'id'       => $r->id,
                'name'     => $r->name,
                'date'     => $r->date,
                'status'   => $r->status,
                'pos_user' => $r->posUser->name,
            ]);

        return response()->json($routes);
    }

    // Create a daily route + assign customers
    public function store(Request $request)
    {
        $request->validate([
            'name'        => 'required|string',
            'pos_user_id' => 'required|exists:users,id',
            'date'        => 'required|date',
            'customers'   => 'required|array|min:1',
            'customers.*' => 'exists:customers,id',
        ]);

        $route = Route::create([
            'name'        => $request->name,
            'pos_user_id' => $request->pos_user_id,
            'date'        => $request->date,
            'status'      => 'open',
        ]);

        // Attach customers in order
        foreach ($request->customers as $index => $customerId) {
            $route->customers()->attach($customerId, [
                'sort_order' => $index + 1,
            ]);

            // Auto-create a pending order per customer
            Order::create([
                'route_id'     => $route->id,
                'customer_id'  => $customerId,
                'status'       => 'pending',
                'total_amount' => 0,
            ]);
        }

        // Auto-create shift
        Shift::create([
            'route_id'    => $route->id,
            'pos_user_id' => $request->pos_user_id,
            'opened_at'   => now(),
        ]);

        return response()->json([
            'message' => 'Route created successfully.',
            'route'   => $route->load('customers', 'posUser'),
        ], 201);
    }

    // Show route with customers + orders
    public function show(Route $route)
    {
        $route->load(['customers', 'orders.customer', 'orders.items.product', 'posUser']);

        return response()->json([
            'id'       => $route->id,
            'name'     => $route->name,
            'date'     => $route->date,
            'status'   => $route->status,
            'pos_user' => $route->posUser->name,
            'customers' => $route->customers->map(fn($c) => [
                'id'         => $c->id,
                'name'       => $c->name,
                'balance'    => $c->balance,
                'sort_order' => $c->pivot->sort_order,
            ]),
            'orders' => $route->orders->map(fn($o) => [
                'id'           => $o->id,
                'customer'     => $o->customer->name,
                'status'       => $o->status,
                'total_amount' => $o->total_amount,
                'items'        => $o->items->map(fn($i) => [
                    'product'      => $i->product->name,
                    'price_per_kg' => $i->price_per_kg,
                    'weights'      => $i->weights,
                    'total_weight' => $i->total_weight,
                    'subtotal'     => $i->subtotal,
                ]),
            ]),
        ]);
    }

    // Close a route
    public function close(Route $route)
    {
        $route->update(['status' => 'closed']);

        return response()->json(['message' => 'Route closed successfully.']);
    }
}