<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;
use Illuminate\Support\Str;

class Invitation extends Model
{
    use HasFactory;

    protected $fillable = ['group_id', 'code', 'expires_at'];

    protected $casts = [
        'expires_at' => 'datetime',
    ];

    protected static function boot()
    {
        parent::boot();

        static::creating(function ($invitation) {
            if (empty($invitation->code)) {
                $invitation->code = strtoupper(Str::random(8));
            }
        });
    }

    // ========== RELATIONS ==========
    
    public function group()
    {
        return $this->belongsTo(Group::class);
    }

    // ========== METHODS ==========
    
    public function isValid()
    {
        if ($this->expires_at && $this->expires_at->isPast()) {
            return false;
        }
        return true;
    }

    public function getGroupInfo()
    {
        return $this->group;
    }
}