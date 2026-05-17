<?php

namespace App\Http\Controllers;

use App\Models\Message;
use App\Models\UserStatus;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Events\NewMessage;
use App\Events\UserTyping;

class MessageController extends Controller
{
    /**
     * Récupérer les messages d'un groupe
     */
    public function index(Request $request, $groupId)
    {
        $user = $request->user();
        
        // Vérifier que l'utilisateur appartient au groupe
        if ($user->group_id != $groupId) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $messages = Message::where('group_id', $groupId)
            ->with(['user', 'replies.user'])
            ->orderBy('created_at', 'asc')
            ->paginate(50);
        
        return response()->json([
            'messages' => $messages,
        ]);
    }
    
    /**
     * Envoyer un message
     */
    public function store(Request $request, $groupId)
    {
        $validator = Validator::make($request->all(), [
            'content' => 'required|string|max:1000',
            'parent_id' => 'nullable|exists:messages,id',
            'type' => 'nullable|in:text,system,payment_reminder',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = $request->user();
        
        // Vérifier que l'utilisateur appartient au groupe
        if ($user->group_id != $groupId) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $message = Message::create([
            'group_id' => $groupId,
            'user_id' => $user->id,
            'content' => $request->content,
            'type' => $request->type ?? 'text',
            'parent_id' => $request->parent_id,
            'is_pinned' => false,
        ]);
        
        $message->load('user');
        
        // Déclencher l'événement pour le temps réel
       broadcast(new NewMessage($message))->toOthers();
        
        return response()->json([
            'message' => 'Message envoyé',
            'data' => $message,
        ], 201);
    }
    
    /**
     * Épingler un message (admin seulement)
     */
    public function pin(Request $request, $id)
    {
        $message = Message::findOrFail($id);
        $user = $request->user();
        
        // Vérifier que l'utilisateur est admin
        if ($user->role != 'admin' || $user->group_id != $message->group_id) {
            return response()->json(['message' => 'Seul l\'administrateur peut épingler des messages'], 403);
        }
        
        $message->pin();
        
        return response()->json([
            'message' => 'Message épinglé',
            'data' => $message,
        ]);
    }
    
    /**
     * Détacher un message (admin seulement)
     */
    public function unpin(Request $request, $id)
    {
        $message = Message::findOrFail($id);
        $user = $request->user();
        
        if ($user->role != 'admin' || $user->group_id != $message->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $message->unpin();
        
        return response()->json([
            'message' => 'Message détaché',
            'data' => $message,
        ]);
    }
    
    /**
     * Supprimer un message (admin ou auteur)
     */
    public function destroy(Request $request, $id)
    {
        $message = Message::findOrFail($id);
        $user = $request->user();
        
        if ($user->id != $message->user_id && $user->role != 'admin') {
            return response()->json(['message' => 'Non autorisé'], 403);
        }
        
        $message->delete();
        
        return response()->json([
            'message' => 'Message supprimé',
        ]);
    }
    
    /**
     * Indicateur de frappe
     */
    public function typing(Request $request, $groupId)
    {
        $user = $request->user();
        
        if ($user->group_id != $groupId) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        // Mettre à jour le statut
        $status = UserStatus::updateOrCreate(
            ['user_id' => $user->id, 'group_id' => $groupId],
            ['status' => 'typing', 'last_activity' => now()]
        );
        
        // Déclencher l'événement
        broadcast(new UserTyping($user, $groupId))->toOthers();
        
        return response()->json(['status' => 'ok']);
    }
    
    /**
     * Arrêter l'indicateur de frappe
     */
    public function stopTyping(Request $request, $groupId)
    {
        $user = $request->user();
        
        UserStatus::updateOrCreate(
            ['user_id' => $user->id, 'group_id' => $groupId],
            ['status' => 'online', 'last_activity' => now()]
        );
        
        return response()->json(['status' => 'ok']);
    }
}