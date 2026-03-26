<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;
use Illuminate\Auth\Passwords\CanResetPassword;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable, CanResetPassword;

    protected $table = 'users';
    protected $primaryKey = 'user_id';
    public $timestamps = false;

    protected $fillable = [
        'user_name',
        'user_email',
        'user_phone',
        'user_password',
        'role',
        'profile_photo',
        'city_id',
        'is_verified',
        'created_at',
    ];

    protected $hidden = [
        'user_password',
    ];

    protected function casts(): array
    {
        return [
            'is_verified' => 'boolean',
            'created_at' => 'datetime',
        ];
    }

    // Override the default password column for authentication
    public function getAuthPassword()
    {
        return $this->user_password;
    }

    // Override email column for password reset
    public function getEmailForPasswordReset()
    {
        return $this->user_email;
    }

    // Relationships
    public function location()
    {
        return $this->belongsTo(Location::class, 'city_id', 'location_id');
    }

    public function products()
    {
        return $this->hasMany(Product::class, 'seller_id', 'user_id');
    }

    public function chatsAsBuyer()
    {
        return $this->hasMany(Chat::class, 'buyer_id', 'user_id');
    }

    public function chatsAsSeller()
    {
        return $this->hasMany(Chat::class, 'seller_id', 'user_id');
    }

    public function messages()
    {
        return $this->hasMany(Message::class, 'sender_id', 'user_id');
    }

    public function favorites()
    {
        return $this->belongsToMany(Product::class, 'favorites', 'user_id', 'product_id')
                    ->withPivot('created_at');
    }

    public function followers()
    {
        return $this->belongsToMany(User::class, 'follows', 'followed_id', 'follower_id')
                    ->withPivot('created_at');
    }

    public function following()
    {
        return $this->belongsToMany(User::class, 'follows', 'follower_id', 'followed_id')
                    ->withPivot('created_at');
    }

    public function notifications()
    {
        return $this->hasMany(Notification::class, 'user_id', 'user_id');
    }
}