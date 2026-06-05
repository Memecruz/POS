<?php

namespace App\Http\Controllers\Api\Admin;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Customer;
use App\Models\CustomerPrice;
use App\Models\Product;

class CustomerController extends Controller
{
    // List all customers with balance
    public function index()
    {
        $customers = Customer::orderBy('name')
            ->get()
            ->map(fn($c) => [
                'id'      => $c->id,
                'name'    => $c->name,
                'balance' => $c->balance,
            ]);

        return response()->json($customers);
    }

    // Create customer + set prices
    public function store(Request $request)
    {
        $request->validate([
            'name'            => 'required|string',
            'prices'          => 'required|array',
            'prices.*.product_id'   => 'required|exists:products,id',
            'prices.*.price_per_kg' => 'required|numeric|min:0',
        ]);

        $customer = Customer::create([
            'name'    => $request->name,
            'balance' => 0,
        ]);

        foreach ($request->prices as $price) {
            CustomerPrice::create([
                'customer_id'  => $customer->id,
                'product_id'   => $price['product_id'],
                'price_per_kg' => $price['price_per_kg'],
            ]);
        }

        return response()->json([
            'message'  => 'Customer created successfully.',
            'customer' => $customer->load('prices.product'),
        ], 201);
    }

    // Show single customer with prices
    public function show(Customer $customer)
    {
        return response()->json([
            'id'      => $customer->id,
            'name'    => $customer->name,
            'balance' => $customer->balance,
            'prices'  => $customer->prices->map(fn($p) => [
                'product_id'   => $p->product_id,
                'product_name' => $p->product->name,
                'price_per_kg' => $p->price_per_kg,
            ]),
        ]);
    }

    // Update customer name + prices
    public function update(Request $request, Customer $customer)
    {
        $request->validate([
            'name'                  => 'sometimes|string',
            'prices'                => 'sometimes|array',
            'prices.*.product_id'   => 'required_with:prices|exists:products,id',
            'prices.*.price_per_kg' => 'required_with:prices|numeric|min:0',
        ]);

        if ($request->has('name')) {
            $customer->update(['name' => $request->name]);
        }

        if ($request->has('prices')) {
            foreach ($request->prices as $price) {
                CustomerPrice::updateOrCreate(
                    [
                        'customer_id' => $customer->id,
                        'product_id'  => $price['product_id'],
                    ],
                    ['price_per_kg' => $price['price_per_kg']]
                );
            }
        }

        return response()->json([
            'message'  => 'Customer updated successfully.',
            'customer' => $customer->load('prices.product'),
        ]);
    }

    // Get customer prices (used in POS order screen)
    public function prices(Customer $customer)
    {
        $prices = $customer->prices->map(fn($p) => [
            'product_id'   => $p->product_id,
            'product_name' => $p->product->name,
            'category'     => $p->product->category,
            'price_per_kg' => $p->price_per_kg,
        ]);

        return response()->json($prices);
    }
}