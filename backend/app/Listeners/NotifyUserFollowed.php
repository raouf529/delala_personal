<?php

namespace App\Listeners;

use App\Events\UserFollowed;
use App\Services\NotificationService;
use Illuminate\Contracts\Queue\ShouldQueue;
use Illuminate\Queue\InteractsWithQueue;
use Illuminate\Support\Facades\Log;

class NotifyUserFollowed implements ShouldQueue
{
    use InteractsWithQueue;

    protected NotificationService $notificationService;

    public $tries = 3;
    public $backoff = [10, 30, 60];

    public function __construct(NotificationService $notificationService)
    {
        $this->notificationService = $notificationService;
    }

    public function handle(UserFollowed $event): void
    {
        try {
            Log::info('Processing follow notification', [
                'follower_id' => $event->followerId,
                'followed_id' => $event->followedId
            ]);

            $this->notificationService->sendFollowNotification(
                receiverId: $event->followedId,
                followerId: $event->followerId
            );

            Log::info('Follow notification sent', [
                'follower_id' => $event->followerId,
                'followed_id' => $event->followedId
            ]);

        } catch (\Exception $e) {
            Log::error('Failed to send follow notification', [
                'follower_id' => $event->followerId,
                'followed_id' => $event->followedId,
                'error' => $e->getMessage()
            ]);
            throw $e;
        }
    }

    public function failed(UserFollowed $event, \Throwable $exception): void
    {
        Log::error('NotifyUserFollowed job failed permanently', [
            'follower_id' => $event->followerId,
            'followed_id' => $event->followedId,
            'error' => $exception->getMessage()
        ]);
    }
}