<?php

namespace App\Http\Controllers\Api\Pos;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use App\Models\Shift;
use App\Models\Route;

class ShiftController extends Controller
{
    public function close(Request $request)
    {
        $route = Route::where('pos_user_id', $request->user()->id)
            ->where('date', today())
            ->where('status', 'open')
            ->first();

        if (!$route) {
            return response()->json(['message' => 'No open route found.'], 404);
        }

        $shift = Shift::where('route_id', $route->id)->first();

        // Calculate totals from all orders in this route
        $orders = $route->orders()->with('payment')->get();

        $totalSales     = $orders->sum('total_amount');
        $totalCollected = $orders->sum(fn($o) => $o->payment?->amount_paid ?? 0);
        $totalUtang     = $orders->sum(fn($o) => max(0,
            $o->total_amount - ($o->payment?->amount_paid ?? 0)
        ));

        // Close shift
        $shift->update([
            'closed_at'       => now(),
            'total_sales'     => $totalSales,
            'total_collected' => $totalCollected,
            'total_utang'     => $totalUtang,
        ]);

        // Close route
        $route->update(['status' => 'closed']);

        return response()->json([
            'message'         => 'Shift closed successfully.',
            'summary' => [
                'route'           => $route->name,
                'date'            => $route->date,
                'total_sales'     => $totalSales,
                'total_collected' => $totalCollected,
                'total_utang'     => $totalUtang,
                'opened_at'       => $shift->opened_at,
                'closed_at'       => $shift->closed_at,
            ],
        ]);
    }
}