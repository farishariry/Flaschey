<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name',
        'username',
        'email',
        'password',
        'avatar_path',
        'streak_count',
        'last_trink_date',
    ];

    protected $hidden = [
        'password',
        'remember_token',
    ];

    protected $casts = [
        'last_trink_date' => 'date',
    ];

    // ── Relationships ──────────────────────────────────────────────────────────

    public function tumblers()
    {
        return $this->hasMany(Tumbler::class);
    }

    public function trinks()
    {
        return $this->hasMany(Trink::class);
    }

    public function likes()
    {
        return $this->hasMany(Like::class);
    }

    public function comments()
    {
        return $this->hasMany(Comment::class);
    }

    public function conversations()
    {
        return $this->belongsToMany(Conversation::class);
    }

    public function sentMessages()
    {
        return $this->hasMany(Message::class, 'sender_id');
    }

    // ── Friendships ────────────────────────────────────────────────────────────

    /** Requests I sent */
    public function sentFriendships()
    {
        return $this->hasMany(Friendship::class, 'requester_id');
    }

    /** Requests I received */
    public function receivedFriendships()
    {
        return $this->hasMany(Friendship::class, 'addressee_id');
    }

    /** Accepted friends (union of both directions) */
    public function friends()
    {
        $sent = Friendship::where('requester_id', $this->id)
            ->where('status', 'accepted')
            ->pluck('addressee_id');

        $received = Friendship::where('addressee_id', $this->id)
            ->where('status', 'accepted')
            ->pluck('requester_id');

        return User::whereIn('id', $sent->merge($received));
    }

    /** IDs of all accepted friends */
    public function friendIds(): array
    {
        return $this->friends()->pluck('id')->toArray();
    }

    public function isFriendWith(User $user): bool
    {
        return Friendship::where(function ($q) use ($user) {
            $q->where('requester_id', $this->id)
              ->where('addressee_id', $user->id);
        })->orWhere(function ($q) use ($user) {
            $q->where('requester_id', $user->id)
              ->where('addressee_id', $this->id);
        })->where('status', 'accepted')->exists();
    }

    // ── Helpers ────────────────────────────────────────────────────────────────

    public function avatarUrl(): ?string
    {
        return $this->avatar_path
            ? asset('storage/' . $this->avatar_path)
            : null;
    }

    /** Recalculate and persist streak based on last_trink_date */
    public function updateStreak(): void
    {
        $today = now()->toDateString();
        $yesterday = now()->subDay()->toDateString();
        $last = $this->last_trink_date?->toDateString();

        if ($last === $today) {
            return; // already trinked today, no change
        }

        if ($last === $yesterday) {
            $this->increment('streak_count');
        } else {
            $this->streak_count = 1;
        }

        $this->last_trink_date = $today;
        $this->save();
    }
}
