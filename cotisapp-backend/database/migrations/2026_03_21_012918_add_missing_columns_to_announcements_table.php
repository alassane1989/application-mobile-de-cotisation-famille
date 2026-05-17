<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up(): void
    {
        Schema::table('announcements', function (Blueprint $table) {
            // Ajouter group_id si pas présent
            if (!Schema::hasColumn('announcements', 'group_id')) {
                $table->foreignId('group_id')->after('id')->constrained()->onDelete('cascade');
            }
            
            // Ajouter user_id si pas présent
            if (!Schema::hasColumn('announcements', 'user_id')) {
                $table->foreignId('user_id')->after('group_id')->constrained()->onDelete('cascade');
            }
            
            // Ajouter title si pas présent
            if (!Schema::hasColumn('announcements', 'title')) {
                $table->string('title')->after('user_id');
            }
            
            // Ajouter content si pas présent
            if (!Schema::hasColumn('announcements', 'content')) {
                $table->text('content')->after('title');
            }
            
            // Ajouter type si pas présent
            if (!Schema::hasColumn('announcements', 'type')) {
                $table->enum('type', ['general', 'payment', 'meeting'])->default('general')->after('content');
            }
            
            // Ajouter is_pinned si pas présent
            if (!Schema::hasColumn('announcements', 'is_pinned')) {
                $table->boolean('is_pinned')->default(false)->after('type');
            }
            
            // Ajouter pinned_at si pas présent
            if (!Schema::hasColumn('announcements', 'pinned_at')) {
                $table->timestamp('pinned_at')->nullable()->after('is_pinned');
            }
            
            // Ajouter expires_at si pas présent
            if (!Schema::hasColumn('announcements', 'expires_at')) {
                $table->timestamp('expires_at')->nullable()->after('pinned_at');
            }
        });
    }

    public function down(): void
    {
        Schema::table('announcements', function (Blueprint $table) {
            $table->dropForeign(['group_id']);
            $table->dropColumn(['group_id', 'user_id', 'title', 'content', 'type', 'is_pinned', 'pinned_at', 'expires_at']);
        });
    }
};