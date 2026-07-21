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
        Schema::create('change_requests', function (Blueprint $table) {
            $table->id();
            $table->foreignId('schedule_id')->constrained()->onDelete('cascade');
            $table->time('old_start_time')->nullable();
            $table->time('new_start_time')->nullable();
            $table->time('old_end_time')->nullable();
            $table->time('new_end_time')->nullable();
            $table->string('old_day')->nullable();
            $table->string('new_day')->nullable();
            $table->date('old_date')->nullable();
            $table->date('new_date')->nullable();
            $table->string('requested_by');
            $table->text('reason')->nullable();
            $table->string('status')->default('pending'); // pending | accepted | rejected
            $table->string('reviewed_by')->nullable();
            $table->timestamp('reviewed_at')->nullable();
            $table->timestamps();
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('change_requests');
    }
};
