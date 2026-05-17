<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::create('groups', function (Blueprint $table) {
            $table->id();
            $table->string('name');
            $table->string('code')->unique();
            $table->enum('type', ['funerailles', 'tontine', 'famille', 'association', 'fete', 'autre'])->default('famille');
            $table->text('description')->nullable();
            $table->decimal('amount_goal', 10, 0)->default(0);
            $table->enum('periodicity', ['monthly', 'weekly', 'yearly', 'one_time'])->default('monthly');
            $table->date('due_date')->nullable();
            $table->foreignId('created_by')->constrained('users')->onDelete('cascade');
            $table->timestamps();
        });
    }

    public function down(): void
    {
        Schema::dropIfExists('groups');
    }
};