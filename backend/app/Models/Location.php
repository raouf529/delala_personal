<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Location extends Model
{
    use HasFactory;

    protected $table = 'locations';
    protected $primaryKey = 'location_id';
    public $timestamps = false;

    protected $fillable = [
        'wilaya',
    ];

    // Relationships
    public function users()
    {
        return $this->hasMany(User::class, 'city_id', 'location_id');
    }

    public function products()
    {
        return $this->hasMany(Product::class, 'location_id', 'location_id');
    }
}