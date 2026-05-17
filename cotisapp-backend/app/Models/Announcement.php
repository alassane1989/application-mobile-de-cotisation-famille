<?php

namespace App\Models;

use Illuminate\Support\Facades\DB;
use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Facades\Auth;


class Announcement extends Model
{
    use HasFactory;

    protected $fillable = [
        'group_id', 'user_id', 'title', 'content', 
        'type', 'is_pinned', 'pinned_at', 'expires_at'
    ];

    protected $casts = [
        'is_pinned' => 'boolean',
        'pinned_at' => 'datetime',
        'expires_at' => 'datetime',
    ];

    // ========== RELATIONS ==========
    
    public function group()
    {
        return $this->belongsTo(Group::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function reactions()
    {
        return $this->hasMany(Reaction::class);
    }

    // ========== SCOPES ==========
    
    public function scopePinned($query)
    {
        return $query->where('is_pinned', true)->orderBy('pinned_at', 'desc');
    }

    public function scopeActive($query)
    {
        return $query->where(function($q) {
            $q->whereNull('expires_at')->orWhere('expires_at', '>', now());
        });
    }

    public function scopeByType($query, $type)
    {
        return $query->where('type', $type);
    }

    // ========== METHODS ==========
    
    public function pin()
    {
        $this->is_pinned = true;
        $this->pinned_at = now();
        $this->save();
        return $this;
    }

    public function unpin()
    {
        $this->is_pinned = false;
        $this->pinned_at = null;
        $this->save();
        return $this;
    }

    // ========== ACCESSORS ==========
    
    public function getReactionCountsAttribute()
    {
        return $this->reactions()
            ->select('reaction', DB::raw('count(*) as count'))
            ->groupBy('reaction')
            ->pluck('count', 'reaction')
            ->toArray();
    }

    public function getUserReactionAttribute()
    {
        $userId = auth::id();
        if (!$userId) return null;
        
        return $this->reactions()
            ->where('user_id', $userId)
            ->first()
            ?->reaction;
    }
}     