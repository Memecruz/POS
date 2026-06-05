<?php

namespace App\Http\Controllers\Api\Pos;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Order;
use App\Models\Payment;
use App\Models\Receipt;
use Illuminate\Support\Facades\DB;

class PaymentController extends Controller
{
    public function store(Request $request, Order $order)
    {
        $request->validate([
            'amount_paid'    => 'required|numeric|min:0',
            'payment_method' => 'required|in:cash,gcash,utang',
        ]);

        // Prevent duplicate payment
        if ($order->payment) {
            return response()->json([
                'message' => 'Order already has a payment recorded.'
            ], 422);
        }

        DB::transaction(function () use ($request, $order) {
            $customer      = $order->customer;
            $balanceBefore = $customer->balance;

            // New balance = old balance + order total - amount paid
            $balanceAfter  = round(
                $balanceBefore + $order->total_amount - $request->amount_paid, 2
            );

            // Record payment
            $payment = Payment::create([
                'order_id'       => $order->id,
                'customer_id'    => $order->customer_id,
                'amount_paid'    => $request->amount_paid,
                'payment_method' => $request->payment_method,
                'balance_before' => $balanceBefore,
                'balance_after'  => $balanceAfter,
                'paid_at'        => now(),
            ]);

            // Update customer balance
            $customer->update(['balance' => $balanceAfter]);

            // Generate receipt
            Receipt::create([
                'payment_id'     => $payment->id,
                'receipt_number' => 'RCP-' . strtoupper(uniqid()),
                'issued_at'      => now(),
            ]);
        });

        // Reload order with payment and receipt
        $order->load(['payment.receipt', 'items.product', 'customer']);

        return response()->json([
            'message' => 'Payment recorded successfully.',
            'receipt' => [
                'receipt_number' => $order->payment->receipt->receipt_number,
                'issued_at'      => $order->payment->receipt->issued_at,
                'customer'       => $order->customer->name,
                'items'          => $order->items->map(fn($i) => [
                    'product'      => $i->product->name,
                    'price_per_kg' => $i->price_per_kg,
                    'weights'      => $i->weights,
                    'total_weight' => $i->total_weight,
                    'subtotal'     => $i->subtotal,
                ]),
                'order_total'    => $order->total_amount,
                'amount_paid'    => $order->payment->amount_paid,
                'payment_method' => $order->payment->payment_method,
                'balance_before' => $order->payment->balance_before,
                'balance_after'  => $order->payment->balance_after,
            ],
        ]);
    }
}