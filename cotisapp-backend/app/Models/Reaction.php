<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Reaction extends Model
{
    use HasFactory;

    protected $fillable = ['announcement_id', 'user_id', 'reaction'];

    // ========== RELATIONS ==========
    
    public function announcement()
    {
        return $this->belongsTo(Announcement::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    // ========== CONSTANTS ==========
    
    public static function getAvailableReactions()
    {
        return ['👍', '✅', '❤️', '😮', '🙏', '🎉'];
    }

    public static function isValidReaction($reaction)
    {
        return in_array($reaction, self::getAvailableReactions());
    }
}