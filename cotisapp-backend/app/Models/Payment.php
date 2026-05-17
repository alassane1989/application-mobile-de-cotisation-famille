<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Factories\HasFactory;
use Illuminate\Database\Eloquent\Model;

class Payment extends Model
{
    use HasFactory;

    protected $fillable = [
        'contribution_id', 'user_id', 'group_id', 'amount',
        'payment_date', 'payment_method', 'status',
        'transaction_reference', 'recorded_by', 'notes'
    ];

    protected $casts = [
        'payment_date' => 'date',
    ];

    // ========== RELATIONS ==========
    
    public function contribution()
    {
        return $this->belongsTo(Contribution::class);
    }

    public function user()
    {
        return $this->belongsTo(User::class);
    }

    public function group()
    {
        return $this->belongsTo(Group::class);
    }

    public function recorder()
    {
        return $this->belongsTo(User::class, 'recorded_by');
    }

    // ========== SCOPES ==========
    
    public function scopePending($query)
    {
        return $query->where('status', 'pending');
    }

    public function scopeConfirmed($query)
    {
        return $query->where('status', 'confirmed');
    }

    public function scopeRejected($query)
    {
        return $query->where('status', 'rejected');
    }

    public function scopeByMethod($query, $method)
    {
        return $query->where('payment_method', $method);
    }

    // ========== METHODS ==========
    
    public function confirm()
    {
        $this->status = 'confirmed';
        $this->save();
        
        // Update contribution
        if ($this->contribution) {
            $this->contribution->addPayment($this->amount);
        }
        
        return $this;
    }

    public function reject()
    {
        $this->status = 'rejected';
        $this->save();
        return $this;
    }

    // ========== ACCESSORS ==========
    
    public function getIsMobileMoneyAttribute()
    {
        return in_array($this->payment_method, ['flooz', 'tmoney']);
    }

    public function getIsPendingAttribute()
    {
        return $this->status === 'pending';
    }
}