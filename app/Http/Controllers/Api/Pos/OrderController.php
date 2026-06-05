<?php

namespace App\Http\Controllers\Api\Pos;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\OrderItem;
use App\Models\CustomerPrice;

class OrderController extends Controller
{
    // Get order details for a customer (with prices)
    public function show(Request $request, Order $order)
    {
        $order->load(['customer', 'items.product']);

        // Get this customer's prices
        $prices = CustomerPrice::where('customer_id', $order->customer_id)
            ->with('product')
            ->get()
            ->map(fn($p) => [
                'product_id'   => $p->product_id,
                'product_name' => $p->product->name,
                'category'     => $p->product->category,
                'price_per_kg' => $p->price_per_kg,
            ]);

        return response()->json([
            'id'           => $order->id,
            'status'       => $order->status,
            'total_amount' => $order->total_amount,
            'customer'     => [
                'id'      => $order->customer->id,
                'name'    => $order->customer->name,
                'balance' => $order->customer->balance,
            ],
            'prices' => $prices,
            'items'  => $order->items->map(fn($i) => [
                'id'           => $i->id,
                'product_id'   => $i->product_id,
                'product_name' => $i->product->name,
                'price_per_kg' => $i->price_per_kg,
                'weights'      => $i->weights,
                'total_weight' => $i->total_weight,
                'subtotal'     => $i->subtotal,
            ]),
        ]);
    }

    // Add or update item weights in an order
    public function addItem(Request $request, Order $order)
    {
        $request->validate([
            'product_id' => 'required|exists:products,id',
            'weights'    => 'required|array|min:1',
            'weights.*'  => 'required|numeric|min:0.001',
        ]);

        // Get customer price for this product
        $customerPrice = CustomerPrice::where('customer_id', $order->customer_id)
            ->where('product_id', $request->product_id)
            ->first();

        if (!$customerPrice) {
            return response()->json([
                'message' => 'No price set for this product and customer.'
            ], 422);
        }

        $weights     = $request->weights;
        $totalWeight = array_sum($weights);
        $subtotal    = round($totalWeight * $customerPrice->price_per_kg, 2);

        // Update or create item
        $item = OrderItem::updateOrCreate(
            [
                'order_id'   => $order->id,
                'product_id' => $request->product_id,
            ],
            [
                'price_per_kg' => $customerPrice->price_per_kg,
                'weights'      => $weights,
                'total_weight' => $totalWeight,
                'subtotal'     => $subtotal,
            ]
        );

        // Recalculate order total
        $total = $order->items()->sum('subtotal');
        $order->update(['total_amount' => $total]);

        return response()->json([
            'message'      => 'Item updated successfully.',
            'item'         => $item,
            'order_total'  => $total,
        ]);
    }

    // Remove an item from order
    public function removeItem(Request $request, Order $order, OrderItem $item)
    {
        $item->delete();

        // Recalculate order total
        $total = $order->items()->sum('subtotal');
        $order->update(['total_amount' => $total]);

        return response()->json([
            'message'     => 'Item removed.',
            'order_total' => $total,
        ]);
    }

    // Confirm order as delivered
    public function deliver(Order $order)
    {
        if ($order->items()->count() === 0) {
            return response()->json([
                'message' => 'Cannot deliver an order with no items.'
            ], 422);
        }

        $order->update(['status' => 'delivered']);

        return response()->json([
            'message' => 'Order marked as delivered.',
            'order'   => $order,
        ]);
    }
}