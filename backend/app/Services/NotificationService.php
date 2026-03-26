<?php

namespace App\Services;

use Illuminate\Support\Facades\Log;
use Illuminate\Support\Facades\Http;

class NotificationService
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    /**
     * Send notification when a user is followed
     */
    public function sendFollowNotification(int $receiverId, int $followerId): void
    {
        try {
            Log::info('Sending follow notification', [
                'receiver_id' => $receiverId,
                'follower_id' => $followerId
            ]);

            // Get receiver's FCM token
            $receiver = $this->firestoreService->getUser($receiverId);
            
            if (!$receiver || !isset($receiver['fcm_token'])) {
                Log::warning('No FCM token for user', ['user_id' => $receiverId]);
                return;
            }

            $fcmToken = $receiver['fcm_token'];

            // Get follower name
            $followerName = 'Someone';
            $follower = $this->firestoreService->getUser($followerId);
            if ($follower && isset($follower['user_name'])) {
                $followerName = $follower['user_name'];
            }

            $payload = [
                'message' => [
                    'token' => $fcmToken,
                    'notification' => [
                        'title' => 'New Follower',
                        'body' => "$followerName started following you"
                    ],
                    'data' => [
                        'type' => 'new_follower',
                        'follower_id' => (string)$followerId,
                        'click_action' => 'FLUTTER_NOTIFICATION_CLICK'
                    ],
                    'android' => [
                        'priority' => 'high',
                        'notification' => [
                            'sound' => 'default',
                            'click_action' => 'FLUTTER_NOTIFICATION_CLICK'
                        ]
                    ],
                    'apns' => [
                        'payload' => [
                            'aps' => [
                                'sound' => 'default'
                            ]
                        ]
                    ]
                ]
            ];

            // Send notification via FCM
            $this->sendToFcm($payload);

            // Store notification in Firestore
            $this->storeNotification([
                'receiver_id' => $receiverId,
                'sender_id' => $followerId,
                'type' => 'new_follower',
                'title' => 'New Follower',
                'body' => "$followerName started following you",
                'is_read' => false,
                'created_at' => now()->toDateTimeString()
            ]);

            Log::info('Follow notification sent successfully', [
                'receiver_id' => $receiverId,
                'follower_id' => $followerId
            ]);

        } catch (\Exception $e) {
            Log::error('Failed to send follow notification', [
                'receiver_id' => $receiverId,
                'follower_id' => $followerId,
                'error' => $e->getMessage()
            ]);
        }
    }

    protected function sendToFcm(array $payload): void
    {
        try {
            $credentialsPath = storage_path('firebase/firebase_credentials.json');
            
            if (!file_exists($credentialsPath)) {
                Log::error('Firebase credentials file not found', ['path' => $credentialsPath]);
                return;
            }

            $credentials = json_decode(file_get_contents($credentialsPath), true);
            $projectId = $credentials['project_id'] ?? null;

            if (!$projectId) {
                Log::error('Project ID not found in credentials');
                return;
            }

            $serviceAccount = new \Google\Auth\Credentials\ServiceAccountCredentials(
                'https://www.googleapis.com/auth/firebase.messaging',
                $credentials
            );

            $token = $serviceAccount->fetchAuthToken();
            $accessToken = $token['access_token'] ?? null;

            if (!$accessToken) {
                Log::error('Failed to get FCM access token');
                return;
            }

            $url = "https://fcm.googleapis.com/v1/projects/{$projectId}/messages:send";

            $response = Http::withHeaders([
                'Authorization' => 'Bearer ' . $accessToken,
                'Content-Type' => 'application/json',
            ])->post($url, $payload);

            if ($response->successful()) {
                Log::info('FCM notification sent successfully');
            } else {
                Log::error('FCM notification failed', [
                    'status' => $response->status(),
                    'body' => $response->body()
                ]);
            }

        } catch (\Exception $e) {
            Log::error('Error sending FCM notification', [
                'error' => $e->getMessage()
            ]);
        }
    }

    protected function storeNotification(array $notificationData): void
    {
        try {
            $notificationId = uniqid('notif_', true);
            
            $this->firestoreService->setDocument(
                'notifications',
                $notificationId,
                $notificationData
            );

            Log::info('Notification stored in Firestore', ['notification_id' => $notificationId]);

        } catch (\Exception $e) {
            Log::error('Failed to store notification', [
                'error' => $e->getMessage()
            ]);
        }
    }

    public function markAsRead(string $notificationId): bool
    {
        try {
            return $this->firestoreService->setDocument(
                'notifications',
                $notificationId,
                ['is_read' => true]
            );
        } catch (\Exception $e) {
            Log::error('Failed to mark notification as read', [
                'notification_id' => $notificationId,
                'error' => $e->getMessage()
            ]);
            return false;
        }
    }

    public function getUserNotifications(int $userId, int $limit = 20): array
    {
        try {
            return $this->firestoreService->queryDocuments(
                'notifications',
                'receiver_id',
                'EQUAL',
                $userId
            );
        } catch (\Exception $e) {
            Log::error('Failed to get user notifications', [
                'user_id' => $userId,
                'error' => $e->getMessage()
            ]);
            return [];
        }
    }
}