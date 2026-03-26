import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:project/data/repositories/product_repository.dart';

import '../../data/models/user_model.dart';
import '../../data/repositories/user_repository.dart';
import '../home_cubit.dart';
import 'profile_states.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final HomeCubit homeCubit;
  final UserRepository userRepository;
  final ProductRepository productRepository;

  ProfileCubit({
    required this.userRepository,
    required this.homeCubit,
    required this.productRepository,
  }) : super(ProfileInitial());

  Future<void> loadProfile(int targetUserId, [int? currentUserId]) async {
    emit(ProfileLoading());
    try {
      debugPrint(
        'Loading profile: targetUserId=$targetUserId, currentUserId=$currentUserId',
      );

      final result = await userRepository.getUserById(targetUserId);

      if (result == null || result['user'] == null) {
        emit(const ProfileError('User not found'));
        return;
      }

      debugPrint('--- CUBIT ID CHECK ---');
      debugPrint('currentUserId = $currentUserId');
      debugPrint('targetUserId  = $targetUserId');
      debugPrint('IDs equal?    = ${currentUserId == targetUserId}');
      debugPrint('----------------------');

      final User user = result['user'];
      final bool isMe =
          result['is_current_user'] ?? (currentUserId == targetUserId);
      final bool amIFollowing = result['is_following'] ?? false;
      final int followers = result['followers_count'] ?? 0;
      final int following = result['following_count'] ?? 0;

      debugPrint(
        'Profile loaded: user.userId=${user.userId}, isMe=$isMe, currentUserId=$currentUserId',
      );
      debugPrint('API returned is_current_user: ${result['is_current_user']}');

      emit(
        ProfileLoaded(
          user: user,
          isCurrentUser: isMe,
          isFollowing: amIFollowing,
          followersCount: followers,
          followingCount: following,
        ),
      );
    } catch (e) {
      debugPrint('Profile load error: $e');
      emit(ProfileError(e.toString()));
    }
  }

  Future<void> toggleFollow(int currentUserId, int targetUserId) async {
    if (state is! ProfileLoaded) return;
    final currentState = state as ProfileLoaded;

    final bool willFollow = !currentState.isFollowing;

    // Optimistic update
    emit(
      currentState.copyWith(
        isFollowing: willFollow,
        followersCount: willFollow
            ? currentState.followersCount + 1
            : currentState.followersCount - 1,
      ),
    );

    try {
      final Map<String, dynamic>? result;

      if (willFollow) {
        result = await userRepository.followUser(targetUserId);
      } else {
        result = await userRepository.unfollowUser(targetUserId);
      }

      // Update with actual counts from server if available
      if (result != null && state is ProfileLoaded) {
        final updatedState = state as ProfileLoaded;
        emit(
          updatedState.copyWith(
            isFollowing: result['is_following'] ?? willFollow,
            followersCount:
                result['followers_count'] ?? updatedState.followersCount,
          ),
        );
      }
    } catch (e) {
      debugPrint('Toggle follow error: $e');
      // Revert on error
      emit(currentState);
      rethrow;
    }
  }

  // Updated: Returns the updated user directly without auto-reload
  Future<User?> updateProfile(Map<String, dynamic> userData) async {
    try {
      debugPrint('🔄 ProfileCubit: Updating profile with data: $userData');
      
      final updatedUser = await userRepository.updateUser(userData);

      if (updatedUser != null) {
        debugPrint('ProfileCubit: Profile updated successfully');
        return updatedUser;
      } else {
        debugPrint('ProfileCubit: Failed to update profile - API returned null');
        return null;
      }
    } catch (e) {
      debugPrint('ProfileCubit: Update profile error: $e');
      return null;
    }
  }

  // Updated: Returns the photo URL directly without auto-reload
  Future<String?> updateProfilePhoto(String filePath) async {
    try {
      debugPrint('ProfileCubit: Updating profile photo: $filePath');
      
      final photoUrl = await userRepository.updateProfilePhoto(filePath);

      if (photoUrl != null) {
        debugPrint('ProfileCubit: Profile photo updated successfully');
        return photoUrl;
      } else {
        debugPrint('ProfileCubit: Failed to update profile photo - API returned null');
        return null;
      }
    } catch (e) {
      debugPrint('ProfileCubit: Update profile photo error: $e');
      return null;
    }
  }

  Future<bool> deleteProduct(String productId) async {
    final int? userIdToReload = state is ProfileLoaded
        ? (state as ProfileLoaded).user.userId
        : null;

    emit(ProfileLoading());
    try {
      final ok = await productRepository.deleteProduct(productId);
      if (!ok) {
        throw Exception('Delete product failed');
      }
      await homeCubit.load(null, null);

      if (userIdToReload != null) {
        await loadProfile(userIdToReload, userIdToReload);
      } else {
        emit(ProfileInitial());
      }
      return true;
    } catch (e) {
      debugPrint('Delete product error: $e');
      emit(ProfileError(e.toString()));
      return false;
    }
  }

  Future<List<User>> getFollowers(int userId) async {
    try {
      return await userRepository.getFollowers(userId);
    } catch (e) {
      debugPrint('Error getting followers: $e');
      return [];
    }
  }

  Future<List<User>> getFollowing(int userId) async {
    try {
      return await userRepository.getFollowing(userId);
    } catch (e) {
      debugPrint('Error getting following: $e');
      return [];
    }
  }

  Future<List<dynamic>> getUserProducts(int userId) async {
    try {
      return await userRepository.getUserProducts(userId);
    } catch (e) {
      debugPrint('Error getting user products: $e');
      return [];
    }
  }
}
