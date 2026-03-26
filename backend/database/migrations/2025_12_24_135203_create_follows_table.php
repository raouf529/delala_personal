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
        Schema::create('follows', function (Blueprint $table) {
            $table->unsignedBigInteger('follower_id');
            $table->unsignedBigInteger('followed_id');
            $table->timestamp('created_at')->nullable();
            
            $table->primary(['follower_id', 'followed_id']);
            $table->foreign('follower_id')->references('user_id')->on('users')->onDelete('cascade');
            $table->foreign('followed_id')->references('user_id')->on('users')->onDelete('cascade');
            
            //index for created_at to sort follows
            $table->index('created_at');
        });
    }

    /**
     * Reverse the migrations.
     */
    public function down(): void
    {
        Schema::dropIfExists('follows');
    }
};