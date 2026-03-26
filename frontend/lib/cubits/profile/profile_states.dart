import 'package:equatable/equatable.dart';
import '../../data/models/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object> get props => [];
}

class ProfileInitial extends ProfileState {}

class ProfileLoading extends ProfileState {}

class ProfileLoaded extends ProfileState {
  final User user;
  final bool isCurrentUser; 
  final bool isFollowing; 
  final int followersCount;
  final int followingCount;

  const ProfileLoaded({
    required this.user,
    this.isCurrentUser = false,
    this.isFollowing = false,
    this.followersCount = 0,
    this.followingCount = 0,
  });

  @override
  List<Object> get props => [
    user,
    isCurrentUser,
    isFollowing,
    followersCount,
    followingCount,
  ];

  ProfileLoaded copyWith({
    User? user,
    bool? isCurrentUser,
    bool? isFollowing,
    int? followersCount,
    int? followingCount,
  }) {
    return ProfileLoaded(
      user: user ?? this.user,
      isCurrentUser: isCurrentUser ?? this.isCurrentUser,
      isFollowing: isFollowing ?? this.isFollowing,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}
class ProfileError extends ProfileState {
  final String message;
  const ProfileError(this.message);

  @override
  List<Object> get props => [message];
}
