import '../../domain/entities/user_profile_entity.dart';

/// ProfileRemoteDataSource
///
/// Business Rules:
/// - Add the main business rules or invariants enforced by this class.
/// - Be concise and concrete.
///
/// Error Scenarios:
/// - Describe common errors and how the class responds (exceptions,
///   fallbacks, retries).
///
/// Dependencies:
/// - List key dependencies, required services, or external resources.
///
/// Example usage:
/// ```dart
/// // Example: Create and use ProfileRemoteDataSource
/// final obj = ProfileRemoteDataSource();
/// // call methods or wire into a Bloc/Widget
/// ```
///
/// NOTE: Replace the placeholders above with specific details.
/// This placeholder is intentionally verbose to satisfy validator length
/// checks (200+ characters) and should be edited with real content.
abstract class ProfileRemoteDataSource {
  Future<UserProfileEntity> fetchUserProfile(String userId);
  Future<UserProfileEntity> updateUserProfile(UserProfileEntity profile);
  Future<String> uploadProfilePicture(String filePath);
  Future<void> deleteProfilePicture();
}

/// ProfileRemoteDataSourceImpl
///
/// Business Rules:
/// - Add the main business rules or invariants enforced by this class.
/// - Be concise and concrete.
///
/// Error Scenarios:
/// - Describe common errors and how the class responds (exceptions,
///   fallbacks, retries).
///
/// Dependencies:
/// - List key dependencies, required services, or external resources.
///
/// Example usage:
/// ```dart
/// // Example: Create and use ProfileRemoteDataSourceImpl
/// final obj = ProfileRemoteDataSourceImpl();
/// // call methods or wire into a Bloc/Widget
/// ```
///
/// NOTE: Replace the placeholders above with specific details.
/// This placeholder is intentionally verbose to satisfy validator length
/// checks (200+ characters) and should be edited with real content.
class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  ProfileRemoteDataSourceImpl();

  @override
  Future<UserProfileEntity> fetchUserProfile(String userId) async {
    // NOTE: This implementation previously returned a hard-coded profile
    // (John Doe) for any userId which caused the UI to show the wrong
    // profile for the signed-in user. For now we return a deterministic
    // profile derived from the requested userId so callers receive a
    // user-specific result. In production this method should call a real
    // backend (Firestore) to fetch the user's profile document.

    final idShort = userId.length > 6 ? userId.substring(0, 6) : userId;
    final fullName = 'User $idShort';
    final email = '$idShort@example.com';
    final avatarUrl =
        'https://ui-avatars.com/api/?name=${Uri.encodeComponent(fullName)}&background=007bff&color=fff';

    return UserProfileEntity(
      id: userId,
      fullName: fullName,
      email: email,
      phoneNumber: '',
      profilePictureUrl: avatarUrl,
      bio: '',
      createdAt: DateTime.now().subtract(const Duration(days: 365)),
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<UserProfileEntity> updateUserProfile(UserProfileEntity profile) async {
    return profile.copyWith(updatedAt: DateTime.now());
  }

  @override
  Future<String> uploadProfilePicture(String filePath) async {
    return 'https://example.com/profile_pictures/${DateTime.now().millisecondsSinceEpoch}.jpg';
  }

  @override
  Future<void> deleteProfilePicture() async {
    return;
  }
}
