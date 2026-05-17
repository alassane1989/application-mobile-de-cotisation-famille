<?php

namespace App\Http\Controllers;

use App\Models\Group;
use App\Models\Invitation;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class GroupController extends Controller
{
    /**
     * Liste des groupes de l'utilisateur
     */
    public function index(Request $request)
    {
        $groups = $request->user()->group;
        
        return response()->json([
            'group' => $groups,
        ]);
    }

    /**
     * Détails d'un groupe
     */
    public function show(Request $request, $id)
    {
        $group = Group::with(['creator', 'members'])->findOrFail($id);
        
        // Vérifier que l'utilisateur appartient au groupe
        if ($request->user()->group_id != $group->id && $request->user()->role != 'admin') {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        return response()->json([
            'group' => $group,
            'stats' => [
                'member_count' => $group->member_count,
                'total_collected' => $group->total_collected,
                'paid_count' => $group->paid_count,
                'late_count' => $group->late_members_count,
            ],
        ]);
    }

    /**
     * Mettre à jour un groupe (admin seulement)
     */
    public function update(Request $request, $id)
    {
        $group = Group::findOrFail($id);
        
        // Vérifier que l'utilisateur est admin du groupe
        if ($request->user()->id != $group->created_by) {
            return response()->json(['message' => 'Seul l\'administrateur peut modifier le groupe'], 403);
        }
        
        $validator = Validator::make($request->all(), [
            'name' => 'sometimes|string|max:255',
            'description' => 'nullable|string',
            'amount_goal' => 'sometimes|numeric|min:0',
            'periodicity' => 'sometimes|in:monthly,weekly,yearly,one_time',
            'due_date' => 'nullable|date',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $group->update($request->only(['name', 'description', 'amount_goal', 'periodicity', 'due_date']));
        
        return response()->json([
            'message' => 'Groupe mis à jour',
            'group' => $group,
        ]);
    }

    /**
     * Générer un code d'invitation
     */
    public function generateInvitation(Request $request, $id)
    {
        $group = Group::findOrFail($id);
        
        // Vérifier que l'utilisateur est admin
        if ($request->user()->id != $group->created_by) {
            return response()->json(['message' => 'Seul l\'administrateur peut générer des invitations'], 403);
        }
        
        $invitation = Invitation::create([
            'group_id' => $group->id,
            'expires_at' => now()->addDays(7), // Expire dans 7 jours
        ]);
        
        return response()->json([
            'message' => 'Code d\'invitation généré',
            'code' => $invitation->code,
            'expires_at' => $invitation->expires_at,
            'full_code' => $group->code, // Le code principal du groupe
        ]);
    }

    /**
     * Liste des membres du groupe
     */
    public function members(Request $request, $id)
    {
        $group = Group::findOrFail($id);
        
        if ($request->user()->group_id != $group->id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $members = $group->members()
            ->with(['contributions' => function($q) {
                $q->where('period', now()->format('Y-m'));
            }])
            ->get();
        
        return response()->json([
            'members' => $members,
        ]);
    }
}