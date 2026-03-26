<?php

namespace App\Http\Middleware;

use Closure;
use Illuminate\Http\Request;
use App\Services\FirestoreService;
use App\Models\User;
use Laravel\Sanctum\PersonalAccessToken;

class FirestoreAuthMiddleware
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    /**
     * Handle an incoming request.
     */
    public function handle(Request $request, Closure $next)
    {
        // Get token from header
        $token = $request->bearerToken();

        if (!$token) {
            return response()->json([
                'success' => false,
                'message' => 'Unauthenticated.'
            ], 401);
        }

        try {
            // Try to find token in MySQL first (faster)
            $accessToken = PersonalAccessToken::findToken($token);
            
            if ($accessToken) {
                \Log::info('Token found in MySQL cache');
                
                // Get user from MySQL
                $user = $accessToken->tokenable;
                
                if ($user) {
                    // Update last_used_at
                    $accessToken->forceFill(['last_used_at' => now()])->save();
                    
                    // Set authenticated user
                    $request->setUserResolver(function () use ($user) {
                        return $user;
                    });
                    
                    return $next($request);
                }
            }

            // Token not in MySQL, check Firestore
            \Log::info('Token not in MySQL, checking Firestore');
            
            // Hash the token to match Firestore storage
            $tokenParts = explode('|', $token);
            if (count($tokenParts) !== 2) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid token format.'
                ], 401);
            }

            $tokenId = $tokenParts[0];
            $hashedToken = hash('sha256', $tokenParts[1]);

            // Get token from Firestore
            $firestoreToken = $this->firestoreService->getToken($tokenId);

            if (!$firestoreToken || $firestoreToken['token'] !== $hashedToken) {
                return response()->json([
                    'success' => false,
                    'message' => 'Invalid token.'
                ], 401);
            }

            \Log::info('Token found in Firestore', ['token_id' => $tokenId]);

            // Get user from Firestore
            $userId = $firestoreToken['tokenable_id'];
            $firestoreUser = $this->firestoreService->getUser($userId);

            if (!$firestoreUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'User not found.'
                ], 401);
            }

            // Cache user to MySQL for faster future requests
            try {
                $user = User::updateOrCreate(
                    ['user_id' => $userId],
                    [
                        'user_name' => $firestoreUser['user_name'],
                        'user_email' => $firestoreUser['user_email'],
                        'user_password' => $firestoreUser['user_password'],
                        'user_phone' => $firestoreUser['user_phone'] ?? null,
                        'role' => $firestoreUser['role'],
                        'city_id' => $firestoreUser['city_id'],
                        'is_verified' => $firestoreUser['is_verified'] ?? false,
                        'profile_photo' => $firestoreUser['profile_photo'] ?? null,
                    ]
                );

                // Cache token to MySQL
                PersonalAccessToken::create([
                    'id' => $tokenId,
                    'tokenable_type' => 'App\\Models\\User',
                    'tokenable_id' => $userId,
                    'name' => $firestoreToken['name'] ?? 'auth_token',
                    'token' => $hashedToken,
                    'abilities' => $firestoreToken['abilities'] ?? ['*'],
                    'last_used_at' => now(),
                    'expires_at' => null,
                    'created_at' => now(),
                    'updated_at' => now(),
                ]);

                \Log::info('Token and user cached to MySQL');
            } catch (\Exception $e) {
                // If caching fails, create a temporary user object
                \Log::warning('MySQL caching failed, using temporary user object');
                $user = new User($firestoreUser);
                $user->user_id = $userId;
            }

            // Update last_used_at in Firestore
            try {
                $this->firestoreService->updateToken($tokenId, [
                    'last_used_at' => now()->toDateTimeString()
                ]);
            } catch (\Exception $e) {
                \Log::warning('Failed to update last_used_at in Firestore');
            }

            // Set authenticated user
            $request->setUserResolver(function () use ($user) {
                return $user;
            });

            return $next($request);

        } catch (\Exception $e) {
            \Log::error('Authentication error', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);

            return response()->json([
                'success' => false,
                'message' => 'Authentication failed.'
            ], 401);
        }
    }
}