<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Password;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;

class PasswordResetController extends Controller
{
    /**
     * Send password reset link via email
     */
    public function sendResetLink(Request $request)
    {
        $request->validate([
            'user_email' => 'required|email|exists:users,user_email'
        ]);

        $user = User::where('user_email', $request->user_email)->first();

        if (!$user) {
            return response()->json([
                'success' => false,
                'message' => 'User not found'
            ], 404);
        }

        // Generate reset token
        $token = Str::random(64);

        // Store token in database
        DB::table('password_reset_tokens')->updateOrInsert(
            ['email' => $request->user_email],
            [
                'email' => $request->user_email,
                'token' => Hash::make($token),
                'created_at' => now()
            ]
        );

        // TODO: Send email with reset link
        // Mail::to($user->user_email)->send(new PasswordResetMail($token));

        return response()->json([
            'success' => true,
            'message' => 'Password reset link sent to your email',
            'reset_token' => $token, // Remove this in production! Only for testing
        ]);
    }

    /**
     * Verify reset token
     */
    public function verifyToken(Request $request)
    {
        $request->validate([
            'user_email' => 'required|email',
            'token' => 'required|string'
        ]);

        $resetRecord = DB::table('password_reset_tokens')
            ->where('email', $request->user_email)
            ->first();

        if (!$resetRecord) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid reset token'
            ], 400);
        }

        // Check if token is valid (within 60 minutes)
        if (now()->diffInMinutes($resetRecord->created_at) > 60) {
            return response()->json([
                'success' => false,
                'message' => 'Reset token has expired'
            ], 400);
        }

        // Verify token hash
        if (!Hash::check($request->token, $resetRecord->token)) {
            return response()->json([
                'success' => false,
                'message' => 'Invalid reset token'
            ], 400);
        }

        return response()->json([
            'success' => true,
            'message' => 'Token is valid'
        ]);
    }

    /**
     * Reset password
     */
    public function resetPassword(Request $request)
    {
        $request->validate([
            'user_email' => 'required|email|exists:users,user_email',
            'token' => 'required|string',
            'user_password' => 'required|string|min:8|confirmed',
        ]);

        // Verify token
        $resetRecord = DB::table('password_reset_tokens')
            ->where('email', $request->user_email)
            ->first();

        if (!$resetRecord) {
            throw ValidationException::withMessages([
                'user_email' => ['Invalid reset token'],
            ]);
        }

        // Check if token expired (60 minutes)
        if (now()->diffInMinutes($resetRecord->created_at) > 60) {
            DB::table('password_reset_tokens')
                ->where('email', $request->user_email)
                ->delete();

            throw ValidationException::withMessages([
                'token' => ['Reset token has expired'],
            ]);
        }

        // Verify token hash
        if (!Hash::check($request->token, $resetRecord->token)) {
            throw ValidationException::withMessages([
                'token' => ['Invalid reset token'],
            ]);
        }

        // Update user password
        $user = User::where('user_email', $request->user_email)->first();
        $user->update([
            'user_password' => Hash::make($request->user_password)
        ]);

        // Delete reset token
        DB::table('password_reset_tokens')
            ->where('email', $request->user_email)
            ->delete();

        // Delete all user tokens (force re-login)
        $user->tokens()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Password reset successfully'
        ]);
    }

    /**
     * Change password (for authenticated users)
     */
    public function changePassword(Request $request)
    {
        $request->validate([
            'current_password' => 'required|string',
            'new_password' => 'required|string|min:8|confirmed',
        ]);

        $user = $request->user();

        // Verify current password
        if (!Hash::check($request->current_password, $user->user_password)) {
            throw ValidationException::withMessages([
                'current_password' => ['Current password is incorrect'],
            ]);
        }

        // Update password
        $user->update([
            'user_password' => Hash::make($request->new_password)
        ]);

        // Delete all tokens except current
        $user->tokens()->where('id', '!=', $request->user()->currentAccessToken()->id)->delete();

        return response()->json([
            'success' => true,
            'message' => 'Password changed successfully'
        ]);
    }
}