<?php

namespace App\Http\Controllers;

use App\Models\Contribution;
use App\Models\Payment;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    /**
     * Tableau de bord principal
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $group = $user->group;
        
        if (!$group) {
            return response()->json(['message' => 'Vous n\'appartenez à aucun groupe'], 404);
        }
        
        $currentPeriod = now()->format('Y-m');
        
        // Statistiques
        $totalCollected = Payment::where('group_id', $group->id)
            ->where('status', 'confirmed')
            ->sum('amount');
        
        $memberCount = $group->members()->count();
        
        $paidCount = Contribution::where('group_id', $group->id)
            ->where('period', $currentPeriod)
            ->where('status', 'paid')
            ->count();
        
        $lateMembers = $group->late_members;
        
        // Progression
        $totalDue = $memberCount * $group->amount_goal;
        $progress = $totalDue > 0 ? round(($totalCollected / $totalDue) * 100) : 0;
        
        return response()->json([
            'dashboard' => [
                'total_collected' => $totalCollected,
                'member_count' => $memberCount,
                'paid_count' => $paidCount,
                'late_count' => count($lateMembers),
                'progress' => $progress,
                'amount_goal' => $group->amount_goal,
                'current_period' => $currentPeriod,
            ],
            'late_members' => $lateMembers->map(function($member) use ($group) {
                return [
                    'id' => $member->id,
                    'name' => $member->name,
                    'phone' => $member->phone,
                    'amount_due' => $group->amount_goal,
                    'contribution' => $member->contributions->first(),
                ];
            }),
        ]);
    }
    
    /**
     * Graphique des cotisations (derniers 6 mois)
     */
    public function chart(Request $request)
    {
        $user = $request->user();
        $group = $user->group;
        
        $months = collect();
        for ($i = 5; $i >= 0; $i--) {
            $months->push(now()->subMonths($i)->format('Y-m'));
        }
        
        $data = [];
        foreach ($months as $month) {
            $total = Payment::where('group_id', $group->id)
                ->where('status', 'confirmed')
                ->whereYear('payment_date', substr($month, 0, 4))
                ->whereMonth('payment_date', substr($month, 5, 2))
                ->sum('amount');
            
            $data[] = [
                'period' => $month,
                'total' => $total,
            ];
        }
        
        return response()->json([
            'chart' => $data,
        ]);
    }
}