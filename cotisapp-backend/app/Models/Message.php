<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Message extends Model
{
    use HasFactory;

    protected $fillable = [
        'group_id', 'user_id', 'content', 'type', 'parent_id', 'is_pinned'
    ];

    protected $casts = [
        'is_pinned' => 'boolean',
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

    public function parent()
    {
        return $this->belongsTo(Message::class, 'parent_id');
    }

    public function replies()
    {
        return $this->hasMany(Message::class, 'parent_id');
    }

    // ========== SCOPES ==========
    
    public function scopePinned($query)
    {
        return $query->where('is_pinned', true);
    }

    public function scopeNotPinned($query)
    {
        return $query->where('is_pinned', false);
    }

    public function scopeByType($query, $type)
    {
        return $query->where('type', $type);
    }

    // ========== METHODS ==========
    
    public function pin()
    {
        $this->is_pinned = true;
        $this->save();
        return $this;
    }

    public function unpin()
    {
        $this->is_pinned = false;
        $this->save();
        return $this;
    }

    // ========== ACCESSORS ==========
    
    public function isSystemMessage()
    {
        return $this->type === 'system';
    }

    public function isPaymentReminder()
    {
        return $this->type === 'payment_reminder';
    }
}