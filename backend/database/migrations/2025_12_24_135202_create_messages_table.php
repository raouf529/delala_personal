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
        Schema::create('messages', function (Blueprint $table) {
            $table->id('message_id');
            $table->unsignedBigInteger('chat_id')->nullable();
            $table->unsignedBigInteger('sender_id')->nullable();
            $table->text('text')->nullable();
            $table->string('message_type')->nullable();
            $table->boolean('is_read')->default(false);
            $table->string('file_path')->nullable();
            $table->timestamp('sent_at')->nullable();
            
            $table->foreign('chat_id')->references('chat_id')->on('chats')->onDelete('cascade');
            $table->foreign('sender_id')->references('user_id')->on('users')->onDelete('cascade');
            
            //indexes for message queries
            $table->index('is_read');
            $table->index('sent_at');
            $table->index('message_type');
            
            // Composite indexes for common queries
            $table->index(['chat_id', 'sent_at']);
            $table->index(['sender_id', 'is_read']);
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('messages');
    }
};