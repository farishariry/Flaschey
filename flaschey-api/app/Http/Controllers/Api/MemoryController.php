<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Trink;
use Illuminate\Http\Request;

class MemoryController extends Controller
{
    // GET /api/memories
    // Returns list of months that have at least 1 trink, with summary stats
    public function index(Request $request)
    {
        $user = $request->user();

        $months = Trink::where('user_id', $user->id)
            ->selectRaw("
                DATE_FORMAT(posted_at, '%Y-%m') as month_key,
                MIN(DATE_FORMAT(posted_at, '%M %Y'))  as month_label,
                COUNT(*)                         as trink_count,
                SUM(ml_amount)                   as total_ml,
                COUNT(DISTINCT DATE(posted_at))  as active_days,
                DAY(LAST_DAY(MIN(posted_at)))    as days_in_month
            ")
            ->groupByRaw("DATE_FORMAT(posted_at, '%Y-%m')")
            ->orderByRaw("month_key DESC")
            ->get()
            ->map(fn($row) => [
                'month_key'    => $row->month_key,
                'month_label'  => $row->month_label,
                'trink_count'  => (int) $row->trink_count,
                'total_ml'     => (int) $row->total_ml,
                'active_days'  => (int) $row->active_days,
                'days_in_month'=> (int) $row->days_in_month,
                'completion'   => round($row->active_days / $row->days_in_month, 2),
            ]);

        return response()->json(['data' => $months]);
    }

    // GET /api/memories/{yearMonth}   e.g. 2024-06
    // Returns detailed data for one month: heatmap + trink list
    public function show(Request $request, string $yearMonth)
    {
        abort_unless(preg_match('/^\d{4}-\d{2}$/', $yearMonth), 422, 'Invalid format. Use YYYY-MM.');

        $user  = $request->user();
        [$year, $month] = explode('-', $yearMonth);

        $trinks = Trink::where('user_id', $user->id)
            ->whereYear('posted_at', $year)
            ->whereMonth('posted_at', $month)
            ->with('tumbler')
            ->latest('posted_at')
            ->get();

        // Heatmap: ml per day  {day_number: total_ml}
        $heatmap = $trinks
            ->groupBy(fn($t) => (int) $t->posted_at->format('j'))
            ->map(fn($group) => $group->sum('ml_amount'));

        $stats = [
            'total_ml'    => $trinks->sum('ml_amount'),
            'trink_count' => $trinks->count(),
            'active_days' => $heatmap->count(),
            'best_day_ml' => $heatmap->max() ?? 0,
            'avg_ml'      => $heatmap->count() > 0
                ? round($heatmap->sum() / $heatmap->count())
                : 0,
        ];

        return response()->json([
            'month_label' => \Carbon\Carbon::createFromDate($year, $month, 1)->format('F Y'),
            'stats'       => $stats,
            'heatmap'     => $heatmap,
            'trinks'      => $trinks->map(fn($t) => [
                'id'          => $t->id,
                'ml_amount'   => $t->ml_amount,
                'photo_url'   => $t->photoUrl(),
                'posted_at'   => $t->posted_at,
                'tumbler'     => $t->tumbler ? [
                    'name'        => $t->tumbler->name,
                    'capacity_ml' => $t->tumbler->capacity_ml,
                ] : null,
            ]),
        ]);
    }
}
