<?php
// app/Events/NewAnnouncement.php

namespace App\Events;

use App\Models\Announcement;
use Illuminate\Broadcasting\Channel;
use Illuminate\Broadcasting\InteractsWithSockets;
use Illuminate\Broadcasting\PresenceChannel;
use Illuminate\Contracts\Broadcasting\ShouldBroadcast;
use Illuminate\Foundation\Events\Dispatchable;
use Illuminate\Queue\SerializesModels;

class NewAnnouncement implements ShouldBroadcast
{
    use Dispatchable, InteractsWithSockets, SerializesModels;

    public $announcement;

    public function __construct(Announcement $announcement)
    {
        $this->announcement = $announcement->load('user');
    }

    public function broadcastOn()
    {
        return new PresenceChannel('group.' . $this->announcement->group_id);
    }

    public function broadcastAs()
    {
        return 'new-announcement';
    }

    public function broadcastWith()
    {
        return [
            'id' => $this->announcement->id,
            'title' => $this->announcement->title,
            'content' => $this->announcement->content,
            'type' => $this->announcement->type,
            'is_pinned' => $this->announcement->is_pinned,
            'user' => [
                'id' => $this->announcement->user->id,
                'name' => $this->announcement->user->name,
                'role' => $this->announcement->user->role,
            ],
            'created_at' => $this->announcement->created_at,
        ];
    }
}