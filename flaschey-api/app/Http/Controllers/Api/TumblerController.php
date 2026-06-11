<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Tumbler;
use Illuminate\Http\Request;

class TumblerController extends Controller
{
    // GET /api/tumblers
    public function index(Request $request)
    {
        $tumblers = $request->user()->tumblers()->latest()->get();

        return response()->json([
            'data' => $tumblers->map(fn($t) => $this->payload($t)),
        ]);
    }

    // POST /api/tumblers
    public function store(Request $request)
    {
        $data = $request->validate([
            'name'        => 'required|string|max:100',
            'capacity_ml' => 'required|integer|min:50|max:5000',
        ]);

        $tumbler = $request->user()->tumblers()->create($data);

        return response()->json($this->payload($tumbler), 201);
    }

    // DELETE /api/tumblers/{tumbler}
    public function destroy(Request $request, Tumbler $tumbler)
    {
        abort_if($tumbler->user_id !== $request->user()->id, 403);

        $tumbler->delete();

        return response()->json(['message' => 'Deleted.']);
    }

    // ── Private ────────────────────────────────────────────────────────────────

    private function payload(Tumbler $t): array
    {
        return [
            'id'          => $t->id,
            'name'        => $t->name,
            'capacity_ml' => $t->capacity_ml,
            'created_at'  => $t->created_at,
        ];
    }
}
