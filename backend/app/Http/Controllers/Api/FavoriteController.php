<?php

namespace App\Http\Controllers\Api;

use Illuminate\Http\Request;
use App\Services\FirestoreService;
use Illuminate\Support\Facades\Log;

class FavoriteController
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    /**
     * Get all favorites for a user
     */
    public function getFavorites(Request $request)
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
            Log::info('Getting favorites for user', ['user_id' => $userId]);

            // Query Firestore for favorites
            $favorites = $this->firestoreService->queryDocuments('favorites', 'user_id', 'EQUAL', $userId);
            
            if (!$favorites) {
                $favorites = [];
            }

            Log::info('Favorites retrieved', ['count' => count($favorites)]);

            return response()->json([
                'success' => true,
                'message' => 'Favorites retrieved successfully',
                'data' => $favorites
            ]);

        } catch (\Exception $e) {
            Log::error('Get favorites error', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to get favorites',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Add item to favorites
     */
    public function addFavorite(Request $request)
    {
        try {
            $user = $request->user();
            
            if (!$user) {
                return response()->json([
                    'success' => false,
                    'message' => 'Unauthorized'
                ], 401);
            }

            $validated = $request->validate([
                'product_id' => 'required|string'
            ]);

            $userId = $user->user_id;
            $productId = $validated['product_id'];
            $documentId = "{$userId}_{$productId}";

            Log::info('Adding favorite', [
                'user_id' => $userId,
                'product_id' => $productId
            ]);

            // Add to Firestore
            $added = $this->firestoreService->setDocument('favorites', $documentId, [
                'user_id' => $userId,
                'product_id' => $productId,
                'created_at' => now()->toDateTimeString(),
                'updated_at' => now()->toDateTimeString()
            ]);

            if (!$added) {
                throw new \Exception('Failed to save favorite to Firestore');
            }

            Log::info('Favorite added successfully', [
                'user_id' => $userId,
                'product_id' => $productId
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Added to favorites'
            ]);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            Log::error('Add favorite error', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to add favorite',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Remove item from favorites
     */
    public function removeFavorite(Request $request, $productId)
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
            $documentId = "{$userId}_{$productId}";

            Log::info('Removing favorite', [
                'user_id' => $userId,
                'product_id' => $productId
            ]);

            // Delete from Firestore
            $deleted = $this->firestoreService->deleteDocument('favorites', $documentId);

            if (!$deleted) {
                throw new \Exception('Failed to delete favorite from Firestore');
            }

            Log::info('Favorite removed successfully', [
                'user_id' => $userId,
                'product_id' => $productId
            ]);

            return response()->json([
                'success' => true,
                'message' => 'Removed from favorites'
            ]);

        } catch (\Exception $e) {
            Log::error('Remove favorite error', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to remove favorite',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Clear all favorites for a user
     */
    public function clearAllFavorites(Request $request)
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

            Log::info('Clearing all favorites for user', ['user_id' => $userId]);

            // Query all favorites for this user
            $favorites = $this->firestoreService->queryDocuments('favorites', 'user_id', 'EQUAL', $userId);

            if ($favorites && count($favorites) > 0) {
                foreach ($favorites as $favorite) {
                    $documentId = "{$userId}_{$favorite['product_id']}";
                    $this->firestoreService->deleteDocument('favorites', $documentId);
                }
            }

            Log::info('All favorites cleared', ['user_id' => $userId]);

            return response()->json([
                'success' => true,
                'message' => 'All favorites cleared'
            ]);

        } catch (\Exception $e) {
            Log::error('Clear favorites error', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to clear favorites',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Check if product is favorited
     */
    public function isFavorited(Request $request, $productId)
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
            $documentId = "{$userId}_{$productId}";

            Log::info('Checking if product is favorited', [
                'user_id' => $userId,
                'product_id' => $productId
            ]);

            $favorite = $this->firestoreService->getDocument('favorites', $documentId);
            $isFavorited = $favorite !== null;

            return response()->json([
                'success' => true,
                'data' => [
                    'is_favorited' => $isFavorited,
                    'product_id' => $productId
                ]
            ]);

        } catch (\Exception $e) {
            Log::error('Check favorite error', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to check favorite status',
                'error' => $e->getMessage()
            ], 500);
        }
    }
}
