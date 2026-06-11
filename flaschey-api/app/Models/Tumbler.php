<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Tumbler extends Model
{
    protected $fillable = ['user_id', 'name', 'capacity_ml'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function trinks()
    {
        return $this->hasMany(Trink::class);
    }
}
