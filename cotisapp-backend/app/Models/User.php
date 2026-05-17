<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Foundation\Auth\User as Authenticatable;
use Illuminate\Notifications\Notifiable;
use Laravel\Sanctum\HasApiTokens;

class User extends Authenticatable
{
    use HasApiTokens, HasFactory, Notifiable;

    protected $fillable = [
        'name', 'phone', 'email', 'flooz_number', 'tmoney_number',
        'password', 'role', 'group_id'
    ];

    protected $hidden = [
        'password', 'remember_token',
    ];

    protected $casts = [
        'password' => 'hashed',
    ];

    // ========== RELATIONS ==========
    
    public function group()
    {
        return $this->belongsTo(Group::class);
    }

    public function contributions()
    {
        return $this->hasMany(Contribution::class);
    }

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function createdGroups()
    {
        return $this->hasMany(Group::class, 'created_by');
    }

    public function recordedPayments()
    {
        return $this->hasMany(Payment::class, 'recorded_by');
    }

    public function messages()
    {
        return $this->hasMany(Message::class);
    }

    public function announcements()
    {
        return $this->hasMany(Announcement::class);
    }

    public function reactions()
    {
        return $this->hasMany(Reaction::class);
    }

    public function status()
    {
        return $this->hasOne(UserStatus::class);
    }

    // ========== SCOPES ==========
    
    public function scopeAdmins($query)
    {
        return $query->where('role', 'admin');
    }

    public function scopeMembers($query)
    {
        return $query->where('role', 'member');
    }

    // ========== ACCESSORS ==========
    
    public function getIsAdminAttribute()
    {
        return $this->role === 'admin';
    }

    public function getFullPhoneAttribute()
    {
        return $this->phone;
    }

    public function getMobileMoneyNumbersAttribute()
    {
        return array_filter([
            'flooz' => $this->flooz_number,
            'tmoney' => $this->tmoney_number,
        ]);
    }
}