<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class UserStatus extends Model
{
    use HasFactory;

    protected $fillable = ['user_id', 'group_id', 'status', 'last_activity'];

    protected $casts = [
        'last_activity' => 'datetime',
    ];

    // ========== RELATIONS ==========
    
    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function group()
    {
        return $this->belongsTo(Group::class);
    }

    // ========== SCOPES ==========
    
    public function scopeOnline($query)
    {
        return $query->where('status', 'online');
    }

    public function scopeTyping($query)
    {
        return $query->where('status', 'typing');
    }

    // ========== METHODS ==========
    
    public function setOnline()
    {
        $this->status = 'online';
        $this->last_activity = now();
        $this->save();
        return $this;
    }

    public function setOffline()
    {
        $this->status = 'offline';
        $this->save();
        return $this;
    }

    public function setTyping()
    {
        $this->status = 'typing';
        $this->last_activity = now();
        $this->save();
        return $this;
    }

    // ========== ACCESSORS ==========
    
    public function getIsOnlineAttribute()
    {
        return $this->status === 'online';
    }

    public function getIsTypingAttribute()
    {
        return $this->status === 'typing';
    }
}