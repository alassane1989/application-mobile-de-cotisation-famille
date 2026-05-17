<?php

namespace App\Http\Controllers;

use App\Models\Contribution;
use App\Models\Payment;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class ContributionController extends Controller
{
    /**
     * Liste des contributions du groupe
     */
    public function index(Request $request)
    {
        $user = $request->user();
        
        $contributions = Contribution::where('group_id', $user->group_id)
            ->with(['user', 'payments'])
            ->orderBy('period', 'desc')
            ->get();
        
        return response()->json([
            'contributions' => $contributions,
        ]);
    }

    /**
     * Détails d'une contribution
     */
    public function show(Request $request, $id)
    {
        $contribution = Contribution::with(['user', 'payments.recorder'])
            ->findOrFail($id);
        
        if ($request->user()->group_id != $contribution->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        return response()->json([
            'contribution' => $contribution,
        ]);
    }

    /**
     * Enregistrer un paiement
     */
    public function storePayment(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'user_id' => 'required|exists:users,id',
            'amount' => 'required|numeric|min:1',
            'payment_method' => 'required|in:cash,flooz,tmoney',
            'payment_date' => 'required|date',
            'transaction_reference' => 'nullable|string',
            'notes' => 'nullable|string',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = $request->user();
        $targetUser = \App\Models\User::findOrFail($request->user_id);
        
        // Vérifier que l'utilisateur cible est dans le même groupe
        if ($targetUser->group_id != $user->group_id) {
            return response()->json(['message' => 'Utilisateur non trouvé dans votre groupe'], 404);
        }
        
        // Trouver ou créer la contribution pour la période en cours
        $currentPeriod = now()->format('Y-m');
        $contribution = Contribution::firstOrCreate(
            [
                'user_id' => $targetUser->id,
                'group_id' => $user->group_id,
                'period' => $currentPeriod,
            ],
            [
                'total_due' => $targetUser->group->amount_goal,
                'total_paid' => 0,
                'status' => 'unpaid',
                'due_date' => $targetUser->group->due_date,
            ]
        );
        
        // Créer le paiement
        $payment = Payment::create([
            'contribution_id' => $contribution->id,
            'user_id' => $targetUser->id,
            'group_id' => $user->group_id,
            'amount' => $request->amount,
            'payment_date' => $request->payment_date,
            'payment_method' => $request->payment_method,
            'status' => $request->payment_method == 'cash' ? 'confirmed' : 'pending',
            'transaction_reference' => $request->transaction_reference,
            'recorded_by' => $user->id,
            'notes' => $request->notes,
        ]);
        
        // Si c'est un paiement cash, mettre à jour directement la contribution
        if ($payment->status == 'confirmed') {
            $contribution->addPayment($request->amount);
        }
        
        return response()->json([
            'message' => 'Paiement enregistré',
            'payment' => $payment,
            'contribution' => $contribution->fresh(),
        ], 201);
    }

    /**
     * Confirmer un paiement (admin)
     */
    public function confirmPayment(Request $request, $id)
    {
        $payment = Payment::findOrFail($id);
        $user = $request->user();
        
        // Vérifier que l'utilisateur est admin
        if ($user->role != 'admin' || $user->group_id != $payment->group_id) {
            return response()->json(['message' => 'Seul l\'administrateur peut confirmer les paiements'], 403);
        }
        
        $payment->confirm();
        
        return response()->json([
            'message' => 'Paiement confirmé',
            'payment' => $payment,
        ]);
    }

    /**
     * Rejeter un paiement (admin)
     */
    public function rejectPayment(Request $request, $id)
    {
        $payment = Payment::findOrFail($id);
        $user = $request->user();
        
        if ($user->role != 'admin' || $user->group_id != $payment->group_id) {
            return response()->json(['message' => 'Seul l\'administrateur peut rejeter les paiements'], 403);
        }
        
        $payment->reject();
        
        return response()->json([
            'message' => 'Paiement rejeté',
            'payment' => $payment,
        ]);
    }

    /**
     * Liste des paiements en attente (admin)
     */
    public function pendingPayments(Request $request)
    {
        $user = $request->user();
        
        if ($user->role != 'admin') {
            return response()->json(['message' => 'Accès réservé aux administrateurs'], 403);
        }
        
        $payments = Payment::where('group_id', $user->group_id)
            ->where('status', 'pending')
            ->with(['user', 'recorder'])
            ->orderBy('created_at', 'desc')
            ->get();
        
        return response()->json([
            'payments' => $payments,
        ]);
    }

    /**
     * Historique des paiements avec filtres
     */
    public function history(Request $request)
    {
        $user = $request->user();
        
        $query = Payment::where('group_id', $user->group_id)
            ->with(['user', 'recorder']);
        
        // Filtre par membre
        if ($request->has('user_id')) {
            $query->where('user_id', $request->user_id);
        }
        
        // Filtre par date
        if ($request->has('start_date')) {
            $query->whereDate('payment_date', '>=', $request->start_date);
        }
        
        if ($request->has('end_date')) {
            $query->whereDate('payment_date', '<=', $request->end_date);
        }
        
        // Filtre par statut
        if ($request->has('status')) {
            $query->where('status', $request->status);
        }
        
        $payments = $query->orderBy('payment_date', 'desc')
            ->paginate(20);
        
        return response()->json([
            'payments' => $payments,
        ]);
    }
}