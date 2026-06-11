<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Conversation extends Model
{
    public function users()
    {
        return $this->belongsToMany(User::class);
    }

    public function messages()
    {
        return $this->hasMany(Message::class)->latest();
    }

    public function latestMessage()
    {
        return $this->hasOne(Message::class)->latestOfMany();
    }

    /** Find existing DM between two users, or return null */
    public static function between(int $userA, int $userB): ?self
    {
        return self::whereHas('users', fn($q) => $q->where('user_id', $userA))
            ->whereHas('users', fn($q) => $q->where('user_id', $userB))
            ->first();
    }
}
