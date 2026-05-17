<?php

namespace App\Http\Controllers;

use App\Models\Announcement;
use App\Models\Reaction;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;
use App\Events\NewAnnouncement;

class AnnouncementController extends Controller
{
    /**
     * Liste des annonces du groupe
     */
    public function index(Request $request, $groupId)
    {
        $user = $request->user();
        
        if ($user->group_id != $groupId) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $announcements = Announcement::where('group_id', $groupId)
            ->with(['user', 'reactions.user'])
            ->orderBy('is_pinned', 'desc')
            ->orderBy('pinned_at', 'desc')
            ->orderBy('created_at', 'desc')
            ->paginate(20);
        
        // Ajouter les compteurs de réactions pour chaque annonce
        foreach ($announcements as $announcement) {
            $announcement->reaction_counts = $announcement->reaction_counts;
            $announcement->user_reaction = $announcement->user_reaction;
        }
        
        return response()->json([
            'announcements' => $announcements,
        ]);
    }
    
    /**
     * Créer une annonce (admin seulement)
     */
    public function store(Request $request, $groupId)
    {
        $user = $request->user();
        
        // Vérifier que l'utilisateur est admin
        if ($user->role != 'admin' || $user->group_id != $groupId) {
            return response()->json(['message' => 'Seul l\'administrateur peut créer des annonces'], 403);
        }
        
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'content' => 'required|string',
            'type' => 'required|in:general,payment,meeting',
            'is_pinned' => 'boolean',
            'expires_at' => 'nullable|date',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $announcement = Announcement::create([
            'group_id' => $groupId,
            'user_id' => $user->id,
            'title' => $request->title,
            'content' => $request->content,
            'type' => $request->type,
            'is_pinned' => $request->is_pinned ?? false,
            'pinned_at' => $request->is_pinned ? now() : null,
            'expires_at' => $request->expires_at,
        ]);
        
        $announcement->load('user');
        
        // Déclencher l'événement pour le temps réel
        broadcast(new NewAnnouncement($announcement))->toOthers();
        
        return response()->json([
            'message' => 'Annonce publiée',
            'announcement' => $announcement,
        ], 201);
    }
    
    /**
     * Ajouter une réaction à une annonce
     */
    public function addReaction(Request $request, $announcementId)
    {
        $validator = Validator::make($request->all(), [
            'reaction' => 'required|string|in:👍,✅,❤️,😮,🙏,🎉',
        ]);
        
        if ($validator->fails()) {
            return response()->json(['errors' => $validator->errors()], 422);
        }
        
        $user = $request->user();
        $announcement = Announcement::findOrFail($announcementId);
        
        // Vérifier que l'utilisateur appartient au groupe
        if ($user->group_id != $announcement->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        // Ajouter ou mettre à jour la réaction
        $reaction = Reaction::updateOrCreate(
            ['announcement_id' => $announcementId, 'user_id' => $user->id],
            ['reaction' => $request->reaction]
        );
        
        return response()->json([
            'message' => 'Réaction ajoutée',
            'reaction' => $reaction,
        ]);
    }
    
    /**
     * Supprimer une réaction
     */
    public function removeReaction(Request $request, $announcementId)
    {
        $user = $request->user();
        
        $reaction = Reaction::where('announcement_id', $announcementId)
            ->where('user_id', $user->id)
            ->first();
        
        if ($reaction) {
            $reaction->delete();
        }
        
        return response()->json([
            'message' => 'Réaction supprimée',
        ]);
    }
    
    /**
     * Épingler une annonce (admin)
     */
    public function pin(Request $request, $id)
    {
        $announcement = Announcement::findOrFail($id);
        $user = $request->user();
        
        if ($user->role != 'admin' || $user->group_id != $announcement->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $announcement->pin();
        
        return response()->json([
            'message' => 'Annonce épinglée',
            'announcement' => $announcement,
        ]);
    }
    
    /**
     * Détacher une annonce (admin)
     */
    public function unpin(Request $request, $id)
    {
        $announcement = Announcement::findOrFail($id);
        $user = $request->user();
        
        if ($user->role != 'admin' || $user->group_id != $announcement->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $announcement->unpin();
        
        return response()->json([
            'message' => 'Annonce détachée',
            'announcement' => $announcement,
        ]);
    }
    
    /**
     * Supprimer une annonce (admin)
     */
    public function destroy(Request $request, $id)
    {
        $announcement = Announcement::findOrFail($id);
        $user = $request->user();
        
        if ($user->role != 'admin' || $user->group_id != $announcement->group_id) {
            return response()->json(['message' => 'Accès non autorisé'], 403);
        }
        
        $announcement->delete();
        
        return response()->json([
            'message' => 'Annonce supprimée',
        ]);
    }
}