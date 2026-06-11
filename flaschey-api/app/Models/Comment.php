<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Comment extends Model
{
    protected $fillable = ['user_id', 'trink_id', 'body'];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function trink()
    {
        return $this->belongsTo(Trink::class);
    }
}
