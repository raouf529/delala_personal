<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;

class ProfileService
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    /**
     * Follow a user
     */
    public function followUser($followerId, $followedId)
    {
        try {
            \Log::info('Following user', [
                'follower_id' => $followerId,
                'followed_id' => $followedId
            ]);

            $followId = $followerId . '_' . $followedId;
            $followData = [
                'follower_id' => (int)$followerId,
                'followed_id' => (int)$followedId,
                'created_at' => now()->toDateTimeString(),
            ];

            $result = $this->firestoreService->setDocument('follows', $followId, $followData);
            
            \Log::info('Follow result', ['success' => $result]);
            
            return $result;
        } catch (\Exception $e) {
            \Log::error("Error following user", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }

    /**
     * Unfollow a user
     */
    public function unfollowUser($followerId, $followedId)
    {
        try {
            \Log::info('Unfollowing user', [
                'follower_id' => $followerId,
                'followed_id' => $followedId
            ]);

            $followId = $followerId . '_' . $followedId;
            $result = $this->firestoreService->deleteDocument('follows', $followId);
            
            \Log::info('Unfollow result', ['success' => $result]);
            
            return $result;
        } catch (\Exception $e) {
            \Log::error("Error unfollowing user", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }

    /**
     * Check if a user is following another user
     */
    public function isFollowing($followerId, $followedId)
    {
        try {
            \Log::info('Checking follow status', [
                'follower_id' => $followerId,
                'followed_id' => $followedId
            ]);

            $followId = $followerId . '_' . $followedId;
            $followDoc = $this->firestoreService->getDocument('follows', $followId);
            
            $isFollowing = $followDoc !== null;
            
            \Log::info('Follow status result', ['is_following' => $isFollowing]);
            
            return $isFollowing;
        } catch (\Exception $e) {
            \Log::error("Error checking follow status", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return false;
        }
    }

    /**
     * Get followers count for a user
     */
    public function getFollowersCount($userId)
    {
        try {
            \Log::info('Getting followers count', ['user_id' => $userId]);

            $followers = $this->firestoreService->queryDocuments(
                'follows',
                'followed_id',
                'EQUAL',
                (int)$userId
            );

            $count = count($followers);
            
            \Log::info('Followers count result', ['count' => $count]);
            
            return $count;
        } catch (\Exception $e) {
            \Log::error("Error getting followers count", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return 0;
        }
    }

    /**
     * Get following count for a user
     */
    public function getFollowingCount($userId)
    {
        try {
            \Log::info('Getting following count', ['user_id' => $userId]);

            $following = $this->firestoreService->queryDocuments(
                'follows',
                'follower_id',
                'EQUAL',
                (int)$userId
            );

            $count = count($following);
            
            \Log::info('Following count result', ['count' => $count]);
            
            return $count;
        } catch (\Exception $e) {
            \Log::error("Error getting following count", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return 0;
        }
    }

    /**
     * Get list of followers for a user
     */
    public function getFollowers($userId)
    {
        try {
            \Log::info('Getting followers list', ['user_id' => $userId]);

            $follows = $this->firestoreService->queryDocuments(
                'follows',
                'followed_id',
                'EQUAL',
                (int)$userId
            );

            $followers = [];

            foreach ($follows as $follow) {
                if (isset($follow['follower_id'])) {
                    $user = $this->firestoreService->getUser($follow['follower_id']);
                    if ($user) {
                        unset($user['user_password']);
                        $followers[] = $user;
                    }
                }
            }

            \Log::info('Followers list result', ['count' => count($followers)]);

            return $followers;
        } catch (\Exception $e) {
            \Log::error("Error getting followers", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return [];
        }
    }

    /**
     * Get list of users that a user is following
     */
    public function getFollowing($userId)
    {
        try {
            \Log::info('Getting following list', ['user_id' => $userId]);

            $follows = $this->firestoreService->queryDocuments(
                'follows',
                'follower_id',
                'EQUAL',
                (int)$userId
            );

            $following = [];

            foreach ($follows as $follow) {
                if (isset($follow['followed_id'])) {
                    $user = $this->firestoreService->getUser($follow['followed_id']);
                    if ($user) {
                        unset($user['user_password']);
                        $following[] = $user;
                    }
                }
            }

            \Log::info('Following list result', ['count' => count($following)]);

            return $following;
        } catch (\Exception $e) {
            \Log::error("Error getting following", [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return [];
        }
    }

    /**
 * Get all products for a user (matching ProductController format)
 */
public function getUserProducts($userId)
{
    try {
        \Log::info('========== START getUserProducts ==========');
        \Log::info('Getting user products', ['user_id' => $userId, 'user_id_type' => gettype($userId)]);

        // Query products by owner_id (matching ProductController's store method)
        $products = $this->firestoreService->queryDocuments(
            'products',
            'owner_id',
            'EQUAL',
            (int)$userId, 
            10
        );

        \Log::info('Raw products from Firestore', [
            'count' => count($products),
            'products' => json_encode($products, JSON_PRETTY_PRINT)
        ]);

        // Log each product's structure
        foreach ($products as $index => $product) {
            \Log::info("Product #{$index} structure", [
                'id' => $product['id'] ?? 'NO_ID',
                'name' => $product['name'] ?? 'NO_NAME',
                'images_exists' => isset($product['images']),
                'images_type' => isset($product['images']) ? gettype($product['images']) : 'NOT_SET',
                'images_is_array' => isset($product['images']) && is_array($product['images']),
                'images_count' => isset($product['images']) && is_array($product['images']) ? count($product['images']) : 0,
                'images_value' => isset($product['images']) ? json_encode($product['images']) : 'NULL',
                'all_keys' => array_keys($product)
            ]);
        }

        // Transform products to match the format from ProductController
        $formattedProducts = [];
        foreach ($products as $product) {
            // Ensure images is an array
            $images = [];
            if (isset($product['images'])) {
                if (is_array($product['images'])) {
                    $images = $product['images'];
                } elseif (is_string($product['images'])) {
                    // If it's a JSON string, decode it
                    $decoded = json_decode($product['images'], true);
                    $images = is_array($decoded) ? $decoded : [$product['images']];
                }
            }
            
            $formattedProduct = [
                'id' => $product['id'] ?? null,
                'name' => $product['name'] ?? null,
                'price' => $product['price'] ?? null,
                'description' => $product['description'] ?? null,
                'images' => $images, // Array of image URLs
                'category_id' => $product['category_id'] ?? null,
                'owner_id' => $product['owner_id'] ?? null,
                'created_at' => $product['created_at'] ?? null,
                'updated_at' => $product['updated_at'] ?? null,
            ];
            
            \Log::info('Formatted product details', [
                'id' => $formattedProduct['id'],
                'name' => $formattedProduct['name'],
                'images_count' => count($formattedProduct['images']),
                'images' => json_encode($formattedProduct['images'])
            ]);
            
            $formattedProducts[] = $formattedProduct;
        }

        \Log::info('========== END getUserProducts ==========', [
            'total_count' => count($formattedProducts),
            'final_response' => json_encode($formattedProducts, JSON_PRETTY_PRINT)
        ]);

        return $formattedProducts;
    } catch (\Exception $e) {
        \Log::error("Error getting user products", [
            'error' => $e->getMessage(),
            'trace' => $e->getTraceAsString()
        ]);
        return [];
    }
    }
}