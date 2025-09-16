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
        Schema::create('sales_tasks', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->string('kind'); // 'Meeting' or 'Follow-Up'
            $table->string('lead_id');
            $table->string('meeting_id');
            $table->string('name');
            $table->string('email');
            $table->date('date');
            $table->time('time');
            $table->string('status')->default('Pending'); // 'Pending', 'Completed', 'Cancelled'
            $table->text('notes')->nullable();
            $table->json('attachments')->nullable();
            $table->string('location')->nullable();
            $table->text('agenda')->nullable();
            $table->text('follow_up_task')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('sales_tasks');
    }
};
