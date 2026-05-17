<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Group;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Validator;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    /**
     * Inscription d'un nouvel utilisateur (création d'un groupe)
     */
    public function register(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'phone' => 'required|string|unique:users',
            'password' => 'required|string|min:6',
            'group_name' => 'required|string|max:255',
            'group_type' => 'required|in:funerailles,tontine,famille,association,fete,autre',
            'amount_goal' => 'required|numeric|min:0',
            'periodicity' => 'required|in:monthly,weekly,yearly,one_time',
            'due_date' => 'nullable|date',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Créer l'utilisateur
        $user = User::create([
            'name' => $request->name,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'role' => 'admin',
        ]);

        // Créer le groupe
        $group = Group::create([
            'name' => $request->group_name,
            'type' => $request->group_type,
            'amount_goal' => $request->amount_goal,
            'periodicity' => $request->periodicity,
            'due_date' => $request->due_date,
            'created_by' => $user->id,
        ]);

        // Assigner l'utilisateur au groupe
        $user->group_id = $group->id;
        $user->save();

        // Générer le token
        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Inscription réussie',
            'user' => $user,
            'group' => $group,
            'token' => $token,
        ], 201);
    }

    /**
     * Rejoindre un groupe existant
     */
    public function joinGroup(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'name' => 'required|string|max:255',
            'phone' => 'required|string|unique:users',
            'password' => 'required|string|min:6',
            'invitation_code' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        // Trouver le groupe par code d'invitation
        $group = Group::where('code', $request->invitation_code)->first();

        if (!$group) {
            return response()->json(['message' => 'Code d\'invitation invalide'], 404);
        }

        // Créer l'utilisateur
        $user = User::create([
            'name' => $request->name,
            'phone' => $request->phone,
            'password' => Hash::make($request->password),
            'role' => 'member',
            'group_id' => $group->id,
        ]);

        // Créer la contribution initiale
        $currentPeriod = now()->format('Y-m');
        $user->contributions()->create([
            'group_id' => $group->id,
            'period' => $currentPeriod,
            'total_due' => $group->amount_goal,
            'total_paid' => 0,
            'status' => 'unpaid',
            'due_date' => $group->due_date,
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Vous avez rejoint le groupe',
            'user' => $user,
            'group' => $group,
            'token' => $token,
        ], 201);
    }

    /**
     * Connexion
     */
    public function login(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'phone' => 'required|string',
            'password' => 'required|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = User::where('phone', $request->phone)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            return response()->json(['message' => 'Téléphone ou mot de passe incorrect'], 401);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'message' => 'Connexion réussie',
            'user' => $user,
            'group' => $user->group,
            'token' => $token,
        ]);
    }

    /**
     * Déconnexion
     */
    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Déconnexion réussie']);
    }

    /**
     * Récupérer l'utilisateur connecté
     */
    public function me(Request $request)
    {
        $user = $request->user()->load('group', 'contributions');

        return response()->json([
            'user' => $user,
        ]);
    }

    /**
     * Mettre à jour les numéros Mobile Money
     */
    public function updateMobileNumbers(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'flooz_number' => 'nullable|string',
            'tmoney_number' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }

        $user = $request->user();
        
        if ($request->has('flooz_number')) {
            $user->flooz_number = $request->flooz_number;
        }
        
        if ($request->has('tmoney_number')) {
            $user->tmoney_number = $request->tmoney_number;
        }
        
        $user->save();

        return response()->json([
            'message' => 'Numéros mis à jour',
            'user' => $user,
        ]);
    }
}