<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Trink;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Storage;

class TrinkController extends Controller
{
    // POST /api/trinks
    public function store(Request $request)
    {
        $data = $request->validate([
            'ml_amount'  => 'required|integer|min:50|max:5000',
            'tumbler_id' => 'nullable|exists:tumblers,id',
            'photo'      => 'nullable|image|max:8192', // 8 MB
        ]);

        $photoPath = null;
        if ($request->hasFile('photo')) {
            $photoPath = $request->file('photo')->store('trinks', 'public');
        }

        $trink = Trink::create([
            'user_id'    => $request->user()->id,
            'tumbler_id' => $data['tumbler_id'] ?? null,
            'ml_amount'  => $data['ml_amount'],
            'photo_path' => $photoPath,
            'posted_at'  => now(),
        ]);

        // Update user streak
        $request->user()->updateStreak();

        return response()->json($this->trinkPayload($trink->fresh(['user', 'tumbler', 'likes', 'comments']), $request->user()), 201);
    }

    // GET /api/feed
    public function feed(Request $request)
    {
        $user = $request->user();
        $friendIds = $user->friendIds();
        $ids = array_merge([$user->id], $friendIds);

        $trinks = Trink::with(['user', 'tumbler', 'likes', 'comments.user'])
            ->whereIn('user_id', $ids)
            ->whereDate('posted_at', today())
            ->latest('posted_at')
            ->paginate(20);

        return response()->json([
            'data'         => $trinks->map(fn($t) => $this->trinkPayload($t, $user)),
            'current_page' => $trinks->currentPage(),
            'last_page'    => $trinks->lastPage(),
        ]);
    }

    // GET /api/trinks/{trink}
    public function show(Request $request, Trink $trink)
    {
        $trink->load(['user', 'tumbler', 'likes', 'comments.user']);

        return response()->json($this->trinkPayload($trink, $request->user()));
    }

    // DELETE /api/trinks/{trink}
    public function destroy(Request $request, Trink $trink)
    {
        abort_if($trink->user_id !== $request->user()->id, 403);

        if ($trink->photo_path) {
            Storage::disk('public')->delete($trink->photo_path);
        }
        $trink->delete();

        return response()->json(['message' => 'Deleted.']);
    }

    // POST /api/trinks/{trink}/pin
    public function pin(Request $request, Trink $trink)
    {
        abort_if($trink->user_id !== $request->user()->id, 403);

        $trink->update(['is_pinned' => !$trink->is_pinned]);

        return response()->json(['is_pinned' => $trink->is_pinned]);
    }

    // POST /api/trinks/{trink}/like
    public function like(Request $request, Trink $trink)
    {
        $user = $request->user();
        $like = $trink->likes()->where('user_id', $user->id)->first();

        if ($like) {
            $like->delete();
            $liked = false;
        } else {
            $trink->likes()->create(['user_id' => $user->id]);
            $liked = true;
        }

        return response()->json([
            'liked'       => $liked,
            'likes_count' => $trink->likes()->count(),
        ]);
    }

    // POST /api/trinks/{trink}/comments
    public function comment(Request $request, Trink $trink)
    {
        $data = $request->validate(['body' => 'required|string|max:500']);

        $comment = $trink->comments()->create([
            'user_id' => $request->user()->id,
            'body'    => $data['body'],
        ]);

        $comment->load('user');

        return response()->json([
            'id'         => $comment->id,
            'body'       => $comment->body,
            'created_at' => $comment->created_at,
            'user'       => [
                'id'         => $comment->user->id,
                'name'       => $comment->user->name,
                'username'   => $comment->user->username,
                'avatar_url' => $comment->user->avatarUrl(),
            ],
        ], 201);
    }

    // GET /api/leaderboard/daily
    public function leaderboardDaily(Request $request)
    {
        return $this->buildLeaderboard($request->user(), 'today');
    }

    // GET /api/leaderboard/weekly
    public function leaderboardWeekly(Request $request)
    {
        return $this->buildLeaderboard($request->user(), 'week');
    }

    // ── Private ────────────────────────────────────────────────────────────────

    private function buildLeaderboard(User $auth, string $period)
    {
        $friendIds = $auth->friendIds();
        $ids = array_merge([$auth->id], $friendIds);

        $query = Trink::selectRaw('user_id, SUM(ml_amount) as total_ml')
            ->whereIn('user_id', $ids)
            ->groupBy('user_id')
            ->orderByDesc('total_ml')
            ->with('user');

        if ($period === 'today') {
            $query->whereDate('posted_at', today());
        } else {
            $query->whereBetween('posted_at', [now()->startOfWeek(), now()->endOfWeek()]);
        }

        $results = $query->get()->map(fn($row, $index) => [
            'rank'         => $index + 1,
            'user_id'      => $row->user_id,
            'name'         => $row->user->name,
            'username'     => $row->user->username,
            'avatar_url'   => $row->user->avatarUrl(),
            'streak_count' => $row->user->streak_count,
            'total_ml'     => (int) $row->total_ml,
        ]);

        return response()->json(['data' => $results]);
    }

    private function trinkPayload(Trink $trink, User $auth): array
    {
        return [
            'id'             => $trink->id,
            'ml_amount'      => $trink->ml_amount,
            'photo_url'      => $trink->photoUrl(),
            'is_pinned'      => $trink->is_pinned,
            'posted_at'      => $trink->posted_at,
            'likes_count'    => $trink->likes->count(),
            'comments_count' => $trink->comments->count(),
            'is_liked'       => $trink->isLikedBy($auth),
            'tumbler'        => $trink->tumbler ? [
                'id'          => $trink->tumbler->id,
                'name'        => $trink->tumbler->name,
                'capacity_ml' => $trink->tumbler->capacity_ml,
            ] : null,
            'user' => [
                'id'           => $trink->user->id,
                'name'         => $trink->user->name,
                'username'     => $trink->user->username,
                'avatar_url'   => $trink->user->avatarUrl(),
                'streak_count' => $trink->user->streak_count,
            ],
            'comments' => $trink->comments->map(fn($c) => [
                'id'         => $c->id,
                'body'       => $c->body,
                'created_at' => $c->created_at,
                'user'       => [
                    'id'         => $c->user->id,
                    'name'       => $c->user->name,
                    'username'   => $c->user->username,
                    'avatar_url' => $c->user->avatarUrl(),
                ],
            ]),
        ];
    }
}
