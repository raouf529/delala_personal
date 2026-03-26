<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use App\Services\FirestoreService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Validation\ValidationException;

class AuthController extends Controller
{
    protected $firestoreService;

    public function __construct(FirestoreService $firestoreService)
    {
        $this->firestoreService = $firestoreService;
    }

    public function register(Request $request)
    {
        \Log::info('Register request received:', $request->all());

        try {
            $validated = $request->validate([
                'user_name' => 'required|string|max:255',
                'user_email' => 'required|string|email|max:255',
                'user_password' => 'required|string|min:8|confirmed',
                'user_phone' => 'nullable|string|max:20',
                'role' => 'required|in:user,admin',
                'city_id' => 'required|integer|between:1,58',
            ]);

            \Log::info('Validation passed');

        } catch (ValidationException $e) {
            \Log::error('Validation failed:', ['errors' => $e->errors()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Validation exception:', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Validation error',
                'error' => $e->getMessage()
            ], 500);
        }

        try {
            // Check if email already exists in Firestore
            \Log::info('Checking if email exists in Firestore');
            $existingUser = $this->firestoreService->getUserByEmail($validated['user_email']);
            
            if ($existingUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'Validation failed',
                    'errors' => [
                        'user_email' => ['The user email has already been taken.']
                    ]
                ], 422);
            }

            // Generate unique user_id
            $userId = $this->firestoreService->generateUserId();
            \Log::info('Generated user_id:', ['user_id' => $userId]);

            // Prepare user data for Firestore
            $userData = [
                'user_id' => $userId,
                'user_name' => $validated['user_name'],
                'user_email' => $validated['user_email'],
                'user_password' => Hash::make($validated['user_password']),
                'user_phone' => $validated['user_phone'] ?? null,
                'role' => $validated['role'],
                'city_id' => $validated['city_id'],
                'is_verified' => false,
                'profile_photo' => null,
                'created_at' => now()->toDateTimeString(),
                'updated_at' => now()->toDateTimeString(),
            ];

            // Create user in Firestore (PRIMARY DATABASE)
            \Log::info('Creating user in Firestore');
            $created = $this->firestoreService->createUser($userId, $userData);

            if (!$created) {
                throw new \Exception('Failed to create user in Firestore');
            }

            \Log::info('User created in Firestore successfully');

            // Create user in MySQL for local caching/Laravel compatibility
            $user = null;
            try {
                \Log::info('Creating user in MySQL for local cache');
                $user = User::create([
                    'user_id' => $userId,
                    'user_name' => $validated['user_name'],
                    'user_email' => $validated['user_email'],
                    'user_password' => $userData['user_password'],
                    'user_phone' => $validated['user_phone'] ?? null,
                    'role' => $validated['role'],
                    'city_id' => $validated['city_id'],
                    'is_verified' => false,
                    'created_at' => now(),
                ]);
                \Log::info('User cached in MySQL');
            } catch (\Exception $e) {
                // MySQL cache failed but Firestore succeeded - that's OK
                \Log::warning('MySQL cache failed (non-critical):', ['error' => $e->getMessage()]);
                // Create a temporary user object for token generation
                $user = new User([
                    'user_id' => $userId,
                    'user_name' => $validated['user_name'],
                    'user_email' => $validated['user_email'],
                ]);
                $user->user_id = $userId;
            }

            // Create token using Sanctum
            \Log::info('Creating token');
            $tokenResult = $user->createToken('auth_token');
            $token = $tokenResult->plainTextToken;
            $tokenId = $tokenResult->accessToken->id;
            \Log::info('Token created successfully', ['token_id' => $tokenId]);

            // Store token in Firestore for cross-PC access
            try {
                $this->firestoreService->createToken($tokenId, [
                    'token_id' => $tokenId,
                    'tokenable_type' => 'App\\Models\\User',
                    'tokenable_id' => $userId,
                    'name' => 'auth_token',
                    'token' => hash('sha256', explode('|', $token)[1]),
                    'abilities' => ['*'],
                    'last_used_at' => null,
                    'expires_at' => null,
                    'created_at' => now()->toDateTimeString(),
                    'updated_at' => now()->toDateTimeString(),
                ]);
                \Log::info('Token stored in Firestore');
            } catch (\Exception $e) {
                \Log::error('Failed to store token in Firestore:', ['error' => $e->getMessage()]);
                // Continue anyway - token is in MySQL
            }

            // Return success response
            \Log::info('Registration successful, sending response');
            
            return response()->json([
                'success' => true,
                'message' => 'User registered successfully',
                'data' => [
                    'user' => [
                        'user_id' => $userId,
                        'user_name' => $userData['user_name'],
                        'user_email' => $userData['user_email'],
                        'user_phone' => $userData['user_phone'],
                        'role' => $userData['role'],
                        'city_id' => $userData['city_id'],
                        'is_verified' => $userData['is_verified'],
                        'profile_photo' => $userData['profile_photo'],
                        'created_at' => $userData['created_at'],
                    ],
                    'token' => $token,
                    'token_type' => 'Bearer',
                ]
            ], 201);

        } catch (\Exception $e) {
            \Log::error('User registration failed:', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
                'line' => $e->getLine(),
                'file' => $e->getFile()
            ]);
            
            return response()->json([
                'success' => false,
                'message' => 'Registration failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function login(Request $request)
    {
        \Log::info('Login request received:', ['email' => $request->user_email]);

        try {
            $request->validate([
                'user_email' => 'required|email',
                'user_password' => 'required',
            ]);

            // Get user from Firestore (PRIMARY DATABASE)
            \Log::info('Fetching user from Firestore');
            $firestoreUser = $this->firestoreService->getUserByEmail($request->user_email);

            if (!$firestoreUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'The provided credentials are incorrect.',
                    'errors' => [
                        'user_email' => ['The provided credentials are incorrect.']
                    ]
                ], 401);
            }

            // Check password
            if (!Hash::check($request->user_password, $firestoreUser['user_password'])) {
                return response()->json([
                    'success' => false,
                    'message' => 'The provided credentials are incorrect.',
                    'errors' => [
                        'user_email' => ['The provided credentials are incorrect.']
                    ]
                ], 401);
            }

            \Log::info('Password verified, user authenticated');

            // Update or create user in MySQL cache
            $user = null;
            try {
                $user = User::updateOrCreate(
                    ['user_id' => $firestoreUser['user_id']],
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

                // Delete old tokens
                $user->tokens()->delete();
                
                // Also delete old tokens from Firestore
                try {
                    $this->firestoreService->deleteUserTokens($firestoreUser['user_id']);
                } catch (\Exception $e) {
                    \Log::warning('Failed to delete old tokens from Firestore:', ['error' => $e->getMessage()]);
                }
                
            } catch (\Exception $e) {
                \Log::warning('MySQL cache update failed (non-critical):', ['error' => $e->getMessage()]);
                // Create temporary user object for token generation
                $user = new User([
                    'user_id' => $firestoreUser['user_id'],
                    'user_name' => $firestoreUser['user_name'],
                    'user_email' => $firestoreUser['user_email'],
                ]);
                $user->user_id = $firestoreUser['user_id'];
            }

            // Generate token
            $tokenResult = $user->createToken('auth_token');
            $token = $tokenResult->plainTextToken;
            $tokenId = $tokenResult->accessToken->id;

            // Store token in Firestore for cross-PC access
            try {
                $this->firestoreService->createToken($tokenId, [
                    'token_id' => $tokenId,
                    'tokenable_type' => 'App\\Models\\User',
                    'tokenable_id' => $firestoreUser['user_id'],
                    'name' => 'auth_token',
                    'token' => hash('sha256', explode('|', $token)[1]),
                    'abilities' => ['*'],
                    'last_used_at' => null,
                    'expires_at' => null,
                    'created_at' => now()->toDateTimeString(),
                    'updated_at' => now()->toDateTimeString(),
                ]);
                \Log::info('Token stored in Firestore');
            } catch (\Exception $e) {
                \Log::error('Failed to store token in Firestore:', ['error' => $e->getMessage()]);
            }

            // Remove password from response
            unset($firestoreUser['user_password']);

            return response()->json([
                'success' => true,
                'message' => 'Login successful',
                'data' => [
                    'user' => $firestoreUser,
                    'token' => $token,
                    'token_type' => 'Bearer',
                ]
            ]);
        } catch (\Exception $e) {
            \Log::error('Login failed:', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Login failed',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function logout(Request $request)
    {
        try {
            $user = $request->user();
            $token = $request->user()->currentAccessToken();
            
            // Delete from MySQL
            $token->delete();
            
            // Delete from Firestore
            try {
                $this->firestoreService->deleteToken($token->id);
                \Log::info('Token deleted from Firestore');
            } catch (\Exception $e) {
                \Log::warning('Failed to delete token from Firestore:', ['error' => $e->getMessage()]);
            }
            
        } catch (\Exception $e) {
            \Log::warning('Token deletion failed:', ['error' => $e->getMessage()]);
        }

        return response()->json([
            'success' => true,
            'message' => 'Logged out successfully'
        ]);
    }

    public function user(Request $request)
    {
        try {
            // Get user_id from authenticated user
            $userId = $request->user()->user_id;

            // Fetch from Firestore (PRIMARY DATABASE)
            $firestoreUser = $this->firestoreService->getUser($userId);

            if (!$firestoreUser) {
                return response()->json([
                    'success' => false,
                    'message' => 'User not found'
                ], 404);
            }

            // Remove password from response
            unset($firestoreUser['user_password']);

            return response()->json([
                'success' => true,
                'data' => $firestoreUser
            ]);
        } catch (\Exception $e) {
            \Log::error('Failed to fetch user:', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to fetch user data'
            ], 500);
        }
    }

    public function updateProfile(Request $request)
    {
        try {
            $userId = $request->user()->user_id;

            $validated = $request->validate([
                'user_name' => 'sometimes|string|max:255',
                'user_phone' => 'sometimes|string|max:20',
                'profile_photo' => 'sometimes|string',
                'city_id' => 'sometimes|nullable|integer',
            ]);

            // Add updated_at timestamp
            $validated['updated_at'] = now()->toDateTimeString();

            // Update in Firestore (PRIMARY DATABASE)
            $updated = $this->firestoreService->updateUser($userId, $validated);

            if (!$updated) {
                throw new \Exception('Failed to update user in Firestore');
            }

            // Update MySQL cache
            try {
                $user = User::where('user_id', $userId)->first();
                if ($user) {
                    $user->update($validated);
                }
            } catch (\Exception $e) {
                \Log::warning('MySQL cache update failed (non-critical):', ['error' => $e->getMessage()]);
            }

            // Get updated user from Firestore
            $updatedUser = $this->firestoreService->getUser($userId);
            unset($updatedUser['user_password']);

            return response()->json([
                'success' => true,
                'message' => 'Profile updated successfully',
                'data' => $updatedUser
            ]);
        } catch (\Exception $e) {
            \Log::error('Profile update failed:', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to update profile',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function verifyEmail(Request $request)
    {
        try {
            $userId = $request->user()->user_id;

            // Update in Firestore (PRIMARY DATABASE)
            $updated = $this->firestoreService->updateUser($userId, [
                'is_verified' => true,
                'updated_at' => now()->toDateTimeString()
            ]);

            if (!$updated) {
                throw new \Exception('Failed to verify email in Firestore');
            }

            // Update MySQL cache
            try {
                $user = User::where('user_id', $userId)->first();
                if ($user) {
                    $user->update(['is_verified' => true]);
                }
            } catch (\Exception $e) {
                \Log::warning('MySQL cache update failed (non-critical):', ['error' => $e->getMessage()]);
            }

            // Get updated user from Firestore
            $updatedUser = $this->firestoreService->getUser($userId);
            unset($updatedUser['user_password']);

            return response()->json([
                'success' => true,
                'message' => 'Email verified successfully',
                'data' => $updatedUser
            ]);
        } catch (\Exception $e) {
            \Log::error('Email verification failed:', ['error' => $e->getMessage()]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to verify email',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    /**
     * Update FCM token for push notifications
     */
    public function updateFcmToken(Request $request)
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
                'fcm_token' => 'required|string'
            ]);

            $userId = $user->user_id;
            $fcmToken = $validated['fcm_token'];

            \Log::info('Updating FCM token for user', [
                'user_id' => $userId,
                'token' => substr($fcmToken, 0, 50) . '...'
            ]);

            // Update in Firestore
            $updated = $this->firestoreService->updateUser($userId, [
                'fcm_token' => $fcmToken,
                'updated_at' => now()->toDateTimeString()
            ]);

            if (!$updated) {
                throw new \Exception('Failed to update FCM token in Firestore');
            }

            // Update in MySQL cache if user exists
            try {
                $mysqlUser = User::where('user_id', $userId)->first();
                if ($mysqlUser) {
                    $mysqlUser->update(['fcm_token' => $fcmToken]);
                }
            } catch (\Exception $e) {
                \Log::warning('Failed to update FCM token in MySQL cache', [
                    'error' => $e->getMessage()
                ]);
            }

            \Log::info('FCM token updated successfully', ['user_id' => $userId]);

            return response()->json([
                'success' => true,
                'message' => 'FCM token updated successfully'
            ]);

        } catch (\Illuminate\Validation\ValidationException $e) {
            return response()->json([
                'success' => false,
                'message' => 'Validation failed',
                'errors' => $e->errors()
            ], 422);
        } catch (\Exception $e) {
            \Log::error('Failed to update FCM token', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString()
            ]);
            return response()->json([
                'success' => false,
                'message' => 'Failed to update FCM token',
                'error' => $e->getMessage()
            ], 500);
        }
    }

}