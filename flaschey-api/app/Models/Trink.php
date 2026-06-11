<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Trink extends Model
{
    protected $fillable = [
        'user_id',
        'tumbler_id',
        'ml_amount',
        'photo_path',
        'is_pinned',
        'posted_at',
    ];

    protected $casts = [
        'is_pinned'  => 'boolean',
        'posted_at'  => 'datetime',
    ];

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function tumbler()
    {
        return $this->belongsTo(Tumbler::class);
    }

    public function likes()
    {
        return $this->hasMany(Like::class);
    }

    public function comments()
    {
        return $this->hasMany(Comment::class)->with('user')->latest();
    }

    public function photoUrl(): ?string
    {
        return $this->photo_path
            ? asset('storage/' . $this->photo_path)
            : null;
    }

    public function isLikedBy(User $user): bool
    {
        return $this->likes()->where('user_id', $user->id)->exists();
    }
}
