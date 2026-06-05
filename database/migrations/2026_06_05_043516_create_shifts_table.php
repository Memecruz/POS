<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
{
    Schema::create('shifts', function (Blueprint $table) {
        $table->id();
        $table->foreignId('route_id')->constrained();
        $table->foreignId('pos_user_id')->constrained('users');
        $table->timestamp('opened_at')->nullable();
        $table->timestamp('closed_at')->nullable();
        $table->decimal('total_sales', 10, 2)->default(0);
        $table->decimal('total_collected', 10, 2)->default(0);
        $table->decimal('total_utang', 10, 2)->default(0);
        $table->timestamps();
    });
}
};
