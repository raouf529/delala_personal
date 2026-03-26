<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use App\Services\FirestoreService;
use App\Services\ProfileService;
use App\Events\UserFollowed;
use Illuminate\Support\Facades\Storage;
use Cloudinary\Cloudinary;
use Cloudinary\Configuration\Configuration;

class ProfileController extends Controller
{
    protected $firestoreService;
    protected $profileService;

    public function __construct(FirestoreService $firestoreService, ProfileService $profileService)
    {
        $this->firestoreService = $firestoreService;
        $this->profileService = $profileService;
    }

    /**
     * Get current authenticated user's profile
     */
    public function show(Request $request)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                \Log::error('No authenticated user found in show()');
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $userId = $user->user_id;

            \Log::info('Fetching current user profile', ['user_id' => $userId]);

            $firestoreUser = $this->firestoreService->getUser($userId);

            if (!$firestoreUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'User not found'
                ], 404);
            }

            unset($firestoreUser['user_password']);

            return response()->json([
                'success' => true,
                'data' => $firestoreUser
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to fetch user profile', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to fetch user profile'
            ], 500);
        }
    }

    /**
     * Get user profile by ID
     */
    public function getUserById(Request $request, $userId)
    {
        try {
            $currentUser = $request->user();
            $currentUserId = $currentUser ? $currentUser->user_id : null;

            \Log::info('Fetching user profile by ID', [
                'target_user_id' => $userId,
                'current_user_id' => $currentUserId,
                'current_user_exists' => $currentUser !== null
            ]);

            $firestoreUser = $this->firestoreService->getUser($userId);

            if (!$firestoreUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'User not found'
                ], 404);
            }

            unset($firestoreUser['user_password']);

            // Get follower/following counts
            $followersCount = $this->profileService->getFollowersCount($userId);
            $followingCount = $this->profileService->getFollowingCount($userId);

            // Check if this is the current user's profile
            $isCurrentUser = $currentUserId && ((string)$currentUserId === (string)$userId);

            // Check if current user is following this profile
            $isFollowing = false;
            if ($currentUserId && !$isCurrentUser) {
                $isFollowing = $this->profileService->isFollowing($currentUserId, $userId);
            }
                 // Log the profile photo path for debugging
        $profilePhoto = $firestoreUser['profile_photo'] ?? null;
        \Log::info('Fetched profile photo path from Firestore', [
            'user_id' => $userId,
            'profile_photo' => $profilePhoto
        ]);

        // Optional: convert to absolute URL if needed
        if ($profilePhoto) {
            $firestoreUser['profile_photo'] = url($profilePhoto);
            \Log::info('Converted profile photo to absolute URL', [
                'user_id' => $userId,
                'profile_photo' => $firestoreUser['profile_photo']
            ]);
        }

            return response()->json([
                'success' => true,
                'data' => [
                    'user' => $firestoreUser,
                    'is_current_user' => $isCurrentUser,
                    'is_following' => $isFollowing,
                    'followers_count' => $followersCount,
                    'following_count' => $followingCount
                ]
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to fetch user profile by ID', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to fetch user profile'
            ], 500);
        }
    }

    /**
     * Update current user's profile
     */
    public function update(Request $request)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $userId = $user->user_id;

            $validated = $request->validate([
                'user_name' => 'sometimes|string|max:255',
                'user_phone' => 'sometimes|nullable|string|max:20',
                'profile_photo' => 'sometimes|nullable|string',
                'city_id' => 'sometimes|nullable|integer|between:1,58',
            ]);

            if (empty($validated)) {
                return response()->json([
                    'success' => false,
                    'message' => 'No data provided for update'
                ], 400);
            }

            $validated['updated_at'] = now()->toDateTimeString();

            \Log::info('Updating user profile in Firestore', [
                'user_id' => $userId,
                'data' => $validated
            ]);

            $updated = $this->firestoreService->updateUser($userId, $validated);

            if (!$updated) {
                throw new \Exception('Failed to update user in Firestore');
            }

            // Update MySQL cache 
            try {
                $mysqlUser = User::where('user_id', $userId)->first();
                if ($mysqlUser) {
                    $mysqlUser->update($validated);
                    \Log::info('User profile cached in MySQL');
                }
            } catch (\Exception $e) {
                \Log::warning('MySQL cache update failed (non-critical)', [
                    'error' => $e->getMessage()
                ]);
            }

            // Get updated user data
            $updatedUser = $this->firestoreService->getUser($userId);

            if (!$updatedUser) {
                throw new \Exception('Failed to retrieve updated user data');
            }

            unset($updatedUser['user_password']);

            return response()->json([
                'success' => true,
                'message' => 'Profile updated successfully',
                'data' => $updatedUser
            ]);

        } catch (\Illuminate\Validation\ValidationException $e) {
            \Log::error('Validation failed', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Failed to update user profile', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to update profile'
            ], 500);
        }
    }

    /**
 * Update profile photo
 */
public function updateProfilePhoto(Request $request)
{
    try {
        $user = $request->user();
        
        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthorized'
            ], 401);
        }

        $userId = $user->user_id;

        $validated = $request->validate([
            'profile_photo' => 'required|image|mimes:jpeg,png,jpg,gif,svg|max:2048',
        ]);

        if ($request->hasFile('profile_photo')) {
            // Get old photo for deletion
            $oldUser = $this->firestoreService->getUser($userId);
            $oldPhoto = $oldUser['profile_photo'] ?? null;

            // Upload to Cloudinary
            $file = $request->file('profile_photo');
            
            // Configure Cloudinary
            \Cloudinary\Configuration\Configuration::instance([
                'cloud' => [
                    'cloud_name' => env('CLOUDINARY_CLOUD_NAME'),
                    'api_key' => env('CLOUDINARY_API_KEY'),
                    'api_secret' => env('CLOUDINARY_API_SECRET'),
                ],
                'url' => [
                    'secure' => true
                ]
            ]);
            
            // Upload file to Cloudinary
            $uploadResult = (new \Cloudinary\Api\Upload\UploadApi())->upload($file->getRealPath(), [
                'folder' => 'profile_photos',
                'public_id' => 'profile_' . $userId . '_' . time(),
                'overwrite' => true,
                'resource_type' => 'image'
            ]);
            
            // Get the secure URL
            $photoUrl = $uploadResult['secure_url'];

            \Log::info('Profile photo uploaded to Cloudinary', [
                'user_id' => $userId,
                'url' => $photoUrl,
            ]);

            // Update in Firestore
            $updated = $this->firestoreService->updateUser($userId, [
                'profile_photo' => $photoUrl,
                'updated_at' => now()->toDateTimeString(),
            ]);

            if (!$updated) {
                throw new \Exception('Failed to update profile photo in Firestore');
            }

            // Delete old photo from Cloudinary if it exists
            if ($oldPhoto && strpos($oldPhoto, 'cloudinary.com') !== false) {
                try {
                    // Extract public_id from Cloudinary URL
                    // URL format: https://res.cloudinary.com/CLOUD_NAME/image/upload/v123456/profile_photos/profile_123_456.jpg
                    preg_match('/\/profile_photos\/([^\.]+)/', $oldPhoto, $matches);
                    if (!empty($matches[1])) {
                        $oldPublicId = 'profile_photos/' . $matches[1];
                        (new \Cloudinary\Api\Admin\AdminApi())->deleteAssets([$oldPublicId]);
                        \Log::info('Old profile photo deleted from Cloudinary', ['public_id' => $oldPublicId]);
                    }
                } catch (\Exception $e) {
                    \Log::warning('Failed to delete old profile photo from Cloudinary', [
                        'error' => $e->getMessage()
                    ]);
                }
            }

            // Update MySQL cache (non-critical)
            try {
                $mysqlUser = User::where('user_id', $userId)->first();
                if ($mysqlUser) {
                    $mysqlUser->update(['profile_photo' => $photoUrl]);
                }
            } catch (\Exception $e) {
                \Log::warning('MySQL cache update for profile photo failed (non-critical)', [
                    'error' => $e->getMessage()
                ]);
            }

            return response()->json([
                'success' => true,
                'message' => 'Profile photo updated successfully',
                'data' => [
                    'profile_photo' => $photoUrl
                ]
            ]);
        }

        return response()->json([
            'success' => false,
            'message' => 'No profile photo uploaded'
        ], 400);

    } catch (\Illuminate\Validation\ValidationException $e) {
        \Log::error('Validation failed for profile photo update', ['errors' => $e->errors()]);
        return response()->json([
            'success' => false,
            'message' => 'Validation failed',
            'errors' => $e->errors()
        ], 422);
    } catch (\Exception $e) {
        \Log::error('Failed to update profile photo', [
            'error' => $e->getMessage(),
            'trace' => $e->getTraceAsString()
        ]);
        return response()->json([
            'success' => false,
            'message' => 'Failed to update profile photo'
        ], 500);
    }
}
    

    /**
     * Follow a user
     */
    public function followUser(Request $request, $followedId)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $followerId = $user->user_id;

            if ((string)$followerId === (string)$followedId) {
                return response()->json([
                    'success' => false,
                    'message' => 'You cannot follow yourself'
                ], 400);
            }

            // Check if target user exists
            $targetUser = $this->firestoreService->getUser($followedId);
            if (!$targetUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'User not found'
                ], 404);
            }

            $result = $this->profileService->followUser($followerId, $followedId);

            if (!$result) {
                throw new \Exception('Failed to follow user');
            }

            // Dispatch event to send notification
            event(new UserFollowed($followerId, $followedId));

            // Get updated counts
            $followersCount = $this->profileService->getFollowersCount($followedId);
            $followingCount = $this->profileService->getFollowingCount($followerId);

            return response()->json([
                'success' => true,
                'message' => 'User followed successfully',
                'data' => [
                    'is_following' => true,
                    'followers_count' => $followersCount,
                    'following_count' => $followingCount
                ]
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to follow user', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to follow user'
            ], 500);
        }
    }

    /**
     * Unfollow a user
     */
    public function unfollowUser(Request $request, $followedId)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $followerId = $user->user_id;

            if ((string)$followerId === (string)$followedId) {
                return response()->json([
                    'success' => false,
                    'message' => 'You cannot unfollow yourself'
                ], 400);
            }

            $result = $this->profileService->unfollowUser($followerId, $followedId);

            if (!$result) {
                throw new \Exception('Failed to unfollow user');
            }

            // Get updated counts
            $followersCount = $this->profileService->getFollowersCount($followedId);
            $followingCount = $this->profileService->getFollowingCount($followerId);

            return response()->json([
                'success' => true,
                'message' => 'User unfollowed successfully',
                'data' => [
                    'is_following' => false,
                    'followers_count' => $followersCount,
                    'following_count' => $followingCount
                ]
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to unfollow user', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to unfollow user'
            ], 500);
        }
    }

    /**
     * Get followers list
     */
    public function getFollowers(Request $request, $userId)
    {
        try {
            $followers = $this->profileService->getFollowers($userId);

            return response()->json([
                'success' => true,
                'data' => $followers,
                'count' => count($followers)
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to get followers', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to get followers'
            ], 500);
        }
    }

    /**
     * Get following list
     */
    public function getFollowing(Request $request, $userId)
    {
        try {
            $following = $this->profileService->getFollowing($userId);

            return response()->json([
                'success' => true,
                'data' => $following,
                'count' => count($following)
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to get following', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to get following'
            ], 500);
        }
    }

    /**
     * Check if current user is following a user
     */
    public function isFollowing(Request $request, $userId)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $followerId = $user->user_id;

            if ((string)$followerId === (string)$userId) {
                return response()->json([
                    'success' => true,
                    'data' => [
                        'is_following' => false
                    ]
                ]);
            }

            $isFollowing = $this->profileService->isFollowing($followerId, $userId);

            return response()->json([
                'success' => true,
                'data' => [
                    'is_following' => $isFollowing
                ]
            ]);

        } catch (\Exception $e) {
            \Log::error('Failed to check follow status', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to check follow status'
            ], 500);
        }
    }

    /**
 * Get user's products
 */
public function getUserProducts(Request $request, $userId)
{
    try {
        $products = $this->profileService->getUserProducts($userId);

        return response()->json([
            'success' => true,
            'data' => $products,
            'count' => count($products)
        ]);

    } catch (\Exception $e) {
        \Log::error('Failed to fetch user products', [
            'error' => $e->getMessage(),
            'trace' => $e->getTraceAsString()
        ]);
        return response()->json([
            'success' => false,
            'message' => 'Failed to fetch user products'
        ], 500);
    }
}
}