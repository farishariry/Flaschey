<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Friendship;
use App\Models\User;
use Illuminate\Http\Request;

class FriendshipController extends Controller
{
    // POST /api/friends/request/{user}
    public function sendRequest(Request $request, User $user)
    {
        abort_if($request->user()->id === $user->id, 422, 'Cannot add yourself.');

        $existing = Friendship::where(function ($q) use ($request, $user) {
            $q->where('requester_id', $request->user()->id)
              ->where('addressee_id', $user->id);
        })->orWhere(function ($q) use ($request, $user) {
            $q->where('requester_id', $user->id)
              ->where('addressee_id', $request->user()->id);
        })->first();

        if ($existing) {
            return response()->json(['message' => 'Already exists.', 'status' => $existing->status], 409);
        }

        $friendship = Friendship::create([
            'requester_id' => $request->user()->id,
            'addressee_id' => $user->id,
            'status'       => 'pending',
        ]);

        return response()->json(['status' => $friendship->status], 201);
    }

    // POST /api/friends/accept/{user}
    public function accept(Request $request, User $user)
    {
        $friendship = Friendship::where('requester_id', $user->id)
            ->where('addressee_id', $request->user()->id)
            ->where('status', 'pending')
            ->firstOrFail();

        $friendship->update(['status' => 'accepted']);

        return response()->json(['status' => 'accepted']);
    }

    // DELETE /api/friends/{user}
    public function remove(Request $request, User $user)
    {
        Friendship::where(function ($q) use ($request, $user) {
            $q->where('requester_id', $request->user()->id)
              ->where('addressee_id', $user->id);
        })->orWhere(function ($q) use ($request, $user) {
            $q->where('requester_id', $user->id)
              ->where('addressee_id', $request->user()->id);
        })->delete();

        return response()->json(['message' => 'Removed.']);
    }

    // GET /api/friends
    public function friends(Request $request)
    {
        $users = $request->user()->friends()->get();

        return response()->json([
            'data' => $users->map(fn($u) => $this->userCard($u)),
        ]);
    }

    // GET /api/friends/followers
    public function followers(Request $request)
    {
        $users = User::whereHas('sentFriendships', function ($q) use ($request) {
            $q->where('addressee_id', $request->user()->id)
              ->where('status', 'accepted');
        })->get();

        return response()->json([
            'data' => $users->map(fn($u) => $this->userCard($u)),
        ]);
    }

    // GET /api/friends/following
    public function following(Request $request)
    {
        $users = User::whereHas('receivedFriendships', function ($q) use ($request) {
            $q->where('requester_id', $request->user()->id)
              ->where('status', 'accepted');
        })->get();

        return response()->json([
            'data' => $users->map(fn($u) => $this->userCard($u)),
        ]);
    }

    // GET /api/friends/suggestions
    public function suggestions(Request $request)
    {
        $user = $request->user();
        $friendIds = $user->friendIds();
        $excludeIds = array_merge([$user->id], $friendIds);

        // Simple suggestion: users not yet friends, ordered by mutual count (approximate)
        $users = User::whereNotIn('id', $excludeIds)
            ->inRandomOrder()
            ->take(10)
            ->get();

        return response()->json([
            'data' => $users->map(fn($u) => $this->userCard($u)),
        ]);
    }

    // GET /api/friends/search?q=
    public function search(Request $request)
    {
        $q = $request->query('q', '');
        abort_if(strlen($q) < 2, 422, 'Query too short.');

        $users = User::where('username', 'like', "%{$q}%")
            ->orWhere('name', 'like', "%{$q}%")
            ->where('id', '!=', $request->user()->id)
            ->take(20)
            ->get();

        return response()->json([
            'data' => $users->map(fn($u) => $this->userCard($u)),
        ]);
    }

    // GET /api/friends/requests
    public function pendingRequests(Request $request)
    {
        $requests = Friendship::where('addressee_id', $request->user()->id)
            ->where('status', 'pending')
            ->with('requester')
            ->latest()
            ->get();

        return response()->json([
            'data' => $requests->map(fn($f) => $this->userCard($f->requester)),
        ]);
    }

    // ── Private ────────────────────────────────────────────────────────────────

    private function userCard(User $user): array
    {
        return [
            'id'           => $user->id,
            'name'         => $user->name,
            'username'     => $user->username,
            'avatar_url'   => $user->avatarUrl(),
            'streak_count' => $user->streak_count,
        ];
    }
}
