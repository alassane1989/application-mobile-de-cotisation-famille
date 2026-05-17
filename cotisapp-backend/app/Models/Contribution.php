<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Contribution extends Model
{
    use HasFactory;

    protected $fillable = [
        'user_id', 'group_id', 'period', 'total_due',
        'total_paid', 'status', 'due_date'
    ];

    protected $casts = [
        'due_date' => 'date',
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

    public function payments()
    {
        return $this->hasMany(Payment::class);
    }

    // ========== SCOPES ==========
    
    public function scopeUnpaid($query)
    {
        return $query->where('status', 'unpaid');
    }

    public function scopePartial($query)
    {
        return $query->where('status', 'partial');
    }

    public function scopePaid($query)
    {
        return $query->where('status', 'paid');
    }

    public function scopeLate($query)
    {
        return $query->where('status', '!=', 'paid')
            ->where('due_date', '<', now());
    }

    public function scopeForPeriod($query, $period)
    {
        return $query->where('period', $period);
    }

    // ========== METHODS ==========
    
    public function updateStatus()
    {
        if ($this->total_paid >= $this->total_due) {
            $this->status = 'paid';
        } elseif ($this->total_paid > 0) {
            $this->status = 'partial';
        } else {
            $this->status = 'unpaid';
        }
        $this->save();
        return $this;
    }

    public function addPayment($amount)
    {
        $this->total_paid += $amount;
        return $this->updateStatus();
    }

    // ========== ACCESSORS ==========
    
    public function getRemainingAmountAttribute()
    {
        return $this->total_due - $this->total_paid;
    }

    public function getProgressPercentageAttribute()
    {
        if ($this->total_due == 0) return 0;
        return round(($this->total_paid / $this->total_due) * 100);
    }
}