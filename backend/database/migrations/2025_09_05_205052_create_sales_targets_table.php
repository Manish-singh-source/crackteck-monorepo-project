<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     */
    public function up(): void
    {
        Schema::create('sales_targets', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('period'); // 'daily', 'weekly', 'monthly', 'yearly'
            $table->date('period_start');
            $table->date('period_end');
            $table->decimal('target_amount', 10, 2);
            $table->decimal('achieved_amount', 10, 2)->default(0);
            $table->timestamps();

            // Ensure unique period per user
            $table->unique(['user_id', 'period', 'period_start']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('sales_targets');
    }
};
