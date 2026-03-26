<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Services\NotificationService;
use Illuminate\Http\Request;

class NotificationController extends Controller
{
    protected $notificationService;

    public function __construct(NotificationService $notificationService)
    {
        $this->notificationService = $notificationService;
    }

    public function index(Request $request)
    {
        $userId = $request->user_id;
        $limit = $request->input('limit', 20);
        
        $notifications = $this->notificationService->getUserNotifications($userId, $limit);
        
        return response()->json([
            'success' => true,
            'notifications' => $notifications
        ]);
    }

    public function unreadCount(Request $request)
    {
        // Implement unread count logic
        return response()->json(['success' => true, 'count' => 0]);
    }

    public function markAsRead(Request $request, $notificationId)
    {
        $result = $this->notificationService->markAsRead($notificationId);
        
        return response()->json(['success' => $result]);
    }

    public function markAllAsRead(Request $request)
    {
        // Implement mark all as read logic
        return response()->json(['success' => true]);
    }

    public function delete($notificationId)
    {
        // Implement delete logic
        return response()->json(['success' => true]);
    }
}