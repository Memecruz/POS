<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
{
    Schema::create('route_customers', function (Blueprint $table) {
        $table->id();
        $table->foreignId('route_id')->constrained()->cascadeOnDelete();
        $table->foreignId('customer_id')->constrained();
        $table->unsignedInteger('sort_order')->default(0);
        $table->timestamps();
    });
}
};
