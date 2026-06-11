<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;
use Illuminate\Http\Request;

class ConversationController extends Controller
{
    // GET /api/inbox
    public function index(Request $request)
    {
        $user = $request->user();

        $conversations = $user->conversations()
            ->with([
                'users',
                'latestMessage.sender',
            ])
            ->get()
            ->map(function ($conv) use ($user) {
                $other = $conv->users->firstWhere('id', '!=', $user->id);
                $latest = $conv->latestMessage;

                $unread = Message::where('conversation_id', $conv->id)
                    ->where('sender_id', '!=', $user->id)
                    ->whereNull('read_at')
                    ->count();

                return [
                    'id'             => $conv->id,
                    'other_user'     => [
                        'id'         => $other?->id,
                        'name'       => $other?->name,
                        'username'   => $other?->username,
                        'avatar_url' => $other?->avatarUrl(),
                    ],
                    'latest_message' => $latest ? [
                        'body'       => $latest->body,
                        'sent_at'    => $latest->created_at,
                        'is_mine'    => $latest->sender_id === $user->id,
                    ] : null,
                    'unread_count'   => $unread,
                    'updated_at'     => $conv->updated_at,
                ];
            })
            ->sortByDesc('updated_at')
            ->values();

        return response()->json(['data' => $conversations]);
    }

    // POST /api/inbox/start  — start or find existing DM
    public function start(Request $request)
    {
        $request->validate(['user_id' => 'required|exists:users,id']);

        $targetId = $request->user_id;
        abort_if($targetId === $request->user()->id, 422, 'Cannot DM yourself.');

        $conversation = Conversation::between($request->user()->id, $targetId);

        if (! $conversation) {
            $conversation = Conversation::create();
            $conversation->users()->attach([$request->user()->id, $targetId]);
        }

        return response()->json(['conversation_id' => $conversation->id], 201);
    }

    // GET /api/inbox/{conversation}
    public function messages(Request $request, Conversation $conversation)
    {
        // Ensure auth user is a participant
        abort_unless(
            $conversation->users()->where('user_id', $request->user()->id)->exists(),
            403
        );

        // Mark all received messages as read
        Message::where('conversation_id', $conversation->id)
            ->where('sender_id', '!=', $request->user()->id)
            ->whereNull('read_at')
            ->update(['read_at' => now()]);

        $messages = $conversation->messages()
            ->with('sender')
            ->paginate(40);

        $other = $conversation->users->firstWhere('id', '!=', $request->user()->id);

        return response()->json([
            'other_user'   => [
                'id'         => $other->id,
                'name'       => $other->name,
                'username'   => $other->username,
                'avatar_url' => $other->avatarUrl(),
            ],
            'data'         => $messages->map(fn($m) => [
                'id'         => $m->id,
                'body'       => $m->body,
                'is_mine'    => $m->sender_id === $request->user()->id,
                'read_at'    => $m->read_at,
                'created_at' => $m->created_at,
            ]),
            'current_page' => $messages->currentPage(),
            'last_page'    => $messages->lastPage(),
        ]);
    }

    // POST /api/inbox/{conversation}/messages
    public function send(Request $request, Conversation $conversation)
    {
        abort_unless(
            $conversation->users()->where('user_id', $request->user()->id)->exists(),
            403
        );

        $data = $request->validate(['body' => 'required|string|max:2000']);

        $message = Message::create([
            'conversation_id' => $conversation->id,
            'sender_id'       => $request->user()->id,
            'body'            => $data['body'],
        ]);

        // Touch conversation updated_at so inbox sorting stays accurate
        $conversation->touch();

        return response()->json([
            'id'         => $message->id,
            'body'       => $message->body,
            'is_mine'    => true,
            'read_at'    => null,
            'created_at' => $message->created_at,
        ], 201);
    }
}
