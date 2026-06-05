<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
{
    Schema::create('routes', function (Blueprint $table) {
        $table->id();
        $table->string('name');
        $table->foreignId('pos_user_id')->constrained('users');
        $table->date('date');
        $table->enum('status', ['open', 'closed'])->default('open');
        $table->timestamps();
    });
}
};
