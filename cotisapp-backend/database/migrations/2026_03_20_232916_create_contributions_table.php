<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('contributions', function (Blueprint $table) {
            $table->id();
            $table->foreignId('user_id')->constrained()->onDelete('cascade');
            $table->foreignId('group_id')->constrained()->onDelete('cascade');
            $table->string('period'); // ex: "2026-03" ou "fete_paques_2026"
            $table->decimal('total_due', 10, 0)->default(0);
            $table->decimal('total_paid', 10, 0)->default(0);
            $table->enum('status', ['paid', 'partial', 'unpaid'])->default('unpaid');
            $table->date('due_date')->nullable();
            $table->timestamps();
            
            $table->unique(['user_id', 'group_id', 'period']);
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('contributions');
    }
};