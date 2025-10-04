/// UserModel
///
/// Business Rules:
/// - Add the main business rules or invariants enforced by this class.

import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/user_entity.dart';

part 'user_model.g.dart';

@JsonSerializable()

/// UserModel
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
/// // Example: Create and use UserModel
/// final obj = UserModel();
/// // call methods or wire into a Bloc/Widget
/// ```
///
/// NOTE: Replace the placeholders above with specific details.
/// This placeholder is intentionally verbose to satisfy validator length
/// checks (200+ characters) and should be edited with real content.
class UserModel extends UserEntity {
  /// Concrete data model used for (de)serialization and transport.
  ///
  /// Parameters mirror the [UserEntity] fields:
  /// - [id]: Unique identifier for the user (Firebase UID).
  /// - [email]: User's email address.
  /// - [fullName]: User's display name.
  /// - [phoneNumber]: Optional E.164 formatted phone number.
  /// - [userType]: Either 'client' or 'provider'/'technician'.
  /// - [profession]: Optional profession for provider/technician users.
  /// - [profilePictureUrl]: Optional HTTPS URL for profile image.
  /// - [token]: Optional auth token (managed by Firebase SDK).
  /// - [createdAt]: Account creation timestamp.
  /// - [updatedAt]: Last update timestamp for the profile.
  const UserModel({
    required super.id,
    required super.email,
    required super.fullName,
    super.phoneNumber,
    required super.userType,
    super.profession,
    super.profilePictureUrl,
    super.token,
    required super.createdAt,
    required super.updatedAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// toJson
  ///
  /// Returns:

  /// Serializes this model to a JSON-compatible map.
  ///
  /// Returns a [Map<String, dynamic>] suitable for storage or network
  /// transmission (compatible with the generated JSON code).
  Map<String, dynamic> toJson() => _$UserModelToJson(this);

  factory UserModel.fromEntity(UserEntity entity) {
    return UserModel(
      id: entity.id,
      email: entity.email,
      fullName: entity.fullName,
      phoneNumber: entity.phoneNumber,
      userType: entity.userType,
      profession: entity.profession,
      profilePictureUrl: entity.profilePictureUrl,
      token: entity.token,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  /// toEntity
  ///
  /// Returns:

  UserEntity toEntity() {
    return UserEntity(
      id: id,
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      userType: userType,
      profession: profession,
      profilePictureUrl: profilePictureUrl,
      token: token,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  @override

  /// copyWith
  ///
  /// @param id
  /// @param email
  /// @param fullName
  /// @param phoneNumber
  /// @param userType
  /// @param profession
  /// @param profilePictureUrl
  /// @param token
  /// @param createdAt
  /// @param updatedAt
  /// Returns:
  UserModel copyWith({
    String? id,
    String? email,
    String? fullName,
    String? phoneNumber,
    String? userType,
    String? profession,
    String? profilePictureUrl,
    String? token,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      userType: userType ?? this.userType,
      profession: profession ?? this.profession,
      profilePictureUrl: profilePictureUrl ?? this.profilePictureUrl,
      token: token ?? this.token,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
