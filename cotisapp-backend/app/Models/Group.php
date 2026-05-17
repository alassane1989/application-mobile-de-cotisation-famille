<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Group extends Model
{
    use HasFactory;

    protected $fillable = [
        'name', 'code', 'type', 'description', 'amount_goal',
        'periodicity', 'due_date', 'created_by'
    ];

    protected $casts = [
        'due_date' => 'date',
    ];

    // Auto-generate code on creation
    protected static function boot()
    {
        parent::boot();

        static::creating(function ($group) {
            if (empty($group->code)) {
                $group->code = static::generateCode($group->type);
            }
        });
    }

    public static function generateCode($type)
    {
        $prefix = match($type) {
            'funerailles' => 'FU',
            'tontine' => 'TO',
            'famille' => 'FA',
            'association' => 'AS',
            'fete' => 'FE',
            default => 'GR'
        };
        
        $number = random_int(1000, 9999);
        $code = $prefix . '-' . $number;
        
        while (self::where('code', $code)->exists()) {
            $number = random_int(1000, 9999);
            $code = $prefix . '-' . $number;
        }
        
        return $code;
    }

    // ========== RELATIONS ==========
    
    public function creator()
    {
        return $this->belongsTo(User::class, 'created_by');
    }

    public function members()
    {
        return $this->hasMany(User::class);
    }

    public function contributions()
    {
        return $this->hasMany(Contribution::class);
    }

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    public function invitations()
    {
        return $this->hasMany(Invitation::class);
    }

    public function messages()
    {
        return $this->hasMany(Message::class);
    }

    public function announcements()
    {
        return $this->hasMany(Announcement::class);
    }

    // ========== SCOPES ==========
    
    public function scopeActive($query)
    {
        return $query->whereHas('members');
    }

    // ========== ACCESSORS ==========
    
    public function getMemberCountAttribute()
    {
        return $this->members()->count();
    }

    public function getTotalCollectedAttribute()
    {
        return $this->payments()->where('status', 'confirmed')->sum('amount');
    }

    public function getPaidCountAttribute()
    {
        $currentPeriod = now()->format('Y-m');
        return $this->contributions()
            ->where('period', $currentPeriod)
            ->where('status', 'paid')
            ->count();
    }

    public function getLateMembersCountAttribute()
    {
        $currentPeriod = now()->format('Y-m');
        return $this->members()
            ->whereHas('contributions', function($q) use ($currentPeriod) {
                $q->where('period', $currentPeriod)
                  ->where('status', '!=', 'paid');
            })
            ->count();
    }

    public function getLateMembersAttribute()
    {
        $currentPeriod = now()->format('Y-m');
        return $this->members()
            ->whereHas('contributions', function($q) use ($currentPeriod) {
                $q->where('period', $currentPeriod)
                  ->where('status', '!=', 'paid');
            })
            ->with(['contributions' => function($q) use ($currentPeriod) {
                $q->where('period', $currentPeriod);
            }])
            ->get();
    }
}