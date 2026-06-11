<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class ProfileController extends Controller
{
    // GET /api/users/{username}
    public function show(Request $request, string $username)
    {
        $user = User::where('username', $username)->firstOrFail();

        return response()->json($this->profilePayload($user, $request->user()));
    }

    // PATCH /api/profile
    public function update(Request $request)
    {
        $data = $request->validate([
            'name'     => 'sometimes|string|max:100',
            'username' => 'sometimes|string|max:30|unique:users,username,' . $request->user()->id . '|regex:/^[a-zA-Z0-9_.]+$/',
        ]);

        $request->user()->update($data);

        return response()->json($this->profilePayload($request->user()->fresh(), $request->user()));
    }

    // POST /api/profile/avatar
    public function updateAvatar(Request $request)
    {
        $request->validate(['avatar' => 'required|image|max:4096']);

        $user = $request->user();

        // Remove old avatar
        if ($user->avatar_path) {
            Storage::disk('public')->delete($user->avatar_path);
        }

        $path = $request->file('avatar')->store('avatars', 'public');
        $user->update(['avatar_path' => $path]);

        return response()->json(['avatar_url' => $user->avatarUrl()]);
    }

    // GET /api/profile/trinks
    public function trinks(Request $request)
    {
        $trinks = $request->user()
            ->trinks()
            ->with(['tumbler', 'likes', 'comments'])
            ->latest('posted_at')
            ->paginate(15);

        return response()->json([
            'data'         => $trinks->map(fn($t) => [
                'id'          => $t->id,
                'ml_amount'   => $t->ml_amount,
                'photo_url'   => $t->photoUrl(),
                'is_pinned'   => $t->is_pinned,
                'posted_at'   => $t->posted_at,
                'likes_count' => $t->likes->count(),
            ]),
            'current_page' => $trinks->currentPage(),
            'last_page'    => $trinks->lastPage(),
        ]);
    }

    // ── Private ────────────────────────────────────────────────────────────────

    private function profilePayload(User $user, User $auth): array
    {
        $friendIds   = $user->friendIds();
        $friendCount = count($friendIds);

        // followers = users who sent a friend request that was accepted (addressee = $user)
        $followerCount = \App\Models\Friendship::where('addressee_id', $user->id)
            ->where('status', 'accepted')->count();

        // following = users $user sent accepted requests to (requester = $user)
        $followingCount = \App\Models\Friendship::where('requester_id', $user->id)
            ->where('status', 'accepted')->count();

        return [
            'id'              => $user->id,
            'name'            => $user->name,
            'username'        => $user->username,
            'avatar_url'      => $user->avatarUrl(),
            'streak_count'    => $user->streak_count,
            'last_trink_date' => $user->last_trink_date?->toDateString(),
            'friends_count'   => $friendCount,
            'followers_count' => $followerCount,
            'following_count' => $followingCount,
            'is_me'           => $auth->id === $user->id,
            'friendship'      => $this->friendshipStatus($auth, $user),
            'pinned_trinks'   => $user->trinks()
                ->where('is_pinned', true)
                ->with(['likes'])
                ->latest('posted_at')
                ->take(6)
                ->get()
                ->map(fn($t) => [
                    'id'          => $t->id,
                    'photo_url'   => $t->photoUrl(),
                    'ml_amount'   => $t->ml_amount,
                    'posted_at'   => $t->posted_at,
                    'likes_count' => $t->likes->count(),
                ]),
        ];
    }

    private function friendshipStatus(User $auth, User $target): ?string
    {
        if ($auth->id === $target->id) return null;

        $friendship = \App\Models\Friendship::where(function ($q) use ($auth, $target) {
            $q->where('requester_id', $auth->id)->where('addressee_id', $target->id);
        })->orWhere(function ($q) use ($auth, $target) {
            $q->where('requester_id', $target->id)->where('addressee_id', $auth->id);
        })->first();

        if (! $friendship) return 'none';

        if ($friendship->status === 'accepted') return 'friends';

        if ($friendship->status === 'pending') {
            return $friendship->requester_id === $auth->id ? 'request_sent' : 'request_received';
        }

        return $friendship->status;
    }
}
