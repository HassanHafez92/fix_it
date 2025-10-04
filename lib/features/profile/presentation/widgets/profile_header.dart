import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fix_it/l10n/app_localizations.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/user_profile_bloc.dart';
import '../bloc/user_profile_event.dart';
import '../bloc/user_profile_state.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:fix_it/core/utils/bloc_utils.dart';

import '../../domain/entities/user_profile_entity.dart';

/// ProfileHeader
///
/// Business rules:
/// - Describe the business rules that this class enforces.
///
/// Dependencies:
/// - List important dependencies or preconditions.
///
/// Error scenarios:
/// - Describe common error conditions and how they are handled.
/// ProfileHeader
///
/// Business rules:
/// - Describe the business rules that this class enforces.
///
/// Dependencies:
/// - List important dependencies or preconditions.
///
/// Error scenarios:
/// - Describe common error conditions and how they are handled.

class ProfileHeader extends StatelessWidget {
  final UserProfileEntity profile;

  const ProfileHeader({
    super.key,
    required this.profile,
  });

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    // Prefer authenticated user information when available. Some screens
    // still pass a profile entity from the backend; however the app-level
    // authenticated user (AuthBloc) is the source of truth for the
    // currently signed-in user's display fields (name, email, photo).
    // We'll read the AuthBloc state here and use its values when present,
    // falling back to the provided `profile` entity.
    AuthState? authState;
    try {
      // Use context.read to avoid creating an extra subscription in this
      // stateless widget. We only want the current snapshot.
      authState = context.read<AuthBloc>().state;
    } catch (_) {
      authState = null;
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            theme.primaryColor,
            theme.primaryColor.withAlpha((0.8 * 255).round()),
          ],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Profile Picture
            Stack(
              children: [
                BlocConsumer<UserProfileBloc, UserProfileState>(
                  listener: (context, state) {
                    if (state is UserProfileError) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(state.message)),
                      );
                    }
                  },
                  builder: (context, state) {
                    final uploading = state is ProfilePictureUploading &&
                        state.profile.id == profile.id;
                    return GestureDetector(
                      onTap: uploading ? null : () => _showPickOptions(context),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Container(
                            height: 100,
                            width: 100,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 3,
                              ),
                            ),
                            child: ClipOval(
                              child: (() {
                                // prefer auth user's photo if available
                                String? photoUrl;
                                if (authState is AuthAuthenticated) {
                                  photoUrl = authState.user.profilePictureUrl;
                                }
                                photoUrl ??= profile.profilePictureUrl;

                                if (photoUrl != null && photoUrl.isNotEmpty) {
                                  return CachedNetworkImage(
                                    imageUrl: Uri.encodeFull(photoUrl),
                                    fit: BoxFit.cover,
                                    placeholder: (context, url) => Container(
                                      color: Colors.grey[300],
                                      child: const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                    ),
                                    errorWidget: (context, url, error) =>
                                        Container(
                                      color: Colors.grey[300],
                                      child: Icon(
                                        Icons.person,
                                        size: 50,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  );
                                }

                                return Container(
                                  color: Colors.grey[300],
                                  child: Icon(
                                    Icons.person,
                                    size: 50,
                                    color: Colors.grey[600],
                                  ),
                                );
                              }()),
                            ),
                          ),
                          if (uploading)
                            Container(
                              width: 72,
                              height: 72,
                              decoration: BoxDecoration(
                                color: Colors.black45,
                                shape: BoxShape.circle,
                              ),
                              child: const Padding(
                                padding: EdgeInsets.all(12.0),
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white),
                                  strokeWidth: 3,
                                ),
                              ),
                            ),
                        ],
                      ),
                    );
                  },
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.vertical(top: Radius.circular(12)),
                        ),
                        builder: (context) => Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ListTile(
                                leading: const Icon(Icons.camera_alt),
                                title: Text(l10n.takePhoto),
                                onTap: () {
                                  Navigator.pop(context);
                                  // Use safeAddEvent so the event is dispatched
                                  // even if the modal context doesn't have the
                                  // provider in scope.
                                  safeAddEvent<UserProfileBloc>(
                                      context, UploadProfilePicture('camera'));
                                },
                              ),
                              ListTile(
                                leading: const Icon(Icons.photo_library),
                                title: Text(l10n.chooseFromGallery),
                                onTap: () {
                                  Navigator.pop(context);
                                  safeAddEvent<UserProfileBloc>(
                                      context, UploadProfilePicture('gallery'));
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                    child: Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withAlpha((0.1 * 255).round()),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        size: 16,
                        color: theme.primaryColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            // Name
            Text(
              profile.fullName,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 8),

            // Email
            Text(
              profile.email,
              style: GoogleFonts.cairo(
                fontSize: 16,
                color: Colors.white.withAlpha((0.9 * 255).round()),
              ),
              textAlign: TextAlign.center,
            ),

            if (profile.phoneNumber != null) ...[
              const SizedBox(height: 4),
              Text(
                profile.phoneNumber!,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.white.withAlpha((0.8 * 255).round()),
                ),
                textAlign: TextAlign.center,
              ),
            ],

            if (profile.bio != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  profile.bio!,
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.white.withAlpha((0.9 * 255).round()),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],

            const SizedBox(height: 16),

            // Stats Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _StatItem(
                  icon: Icons.payment,
                  label: l10n.paymentMethods,
                  value: profile.paymentMethods.length.toString(),
                ),
                _StatItem(
                  icon: Icons.calendar_today,
                  label: l10n.memberSince,
                  value: _getJoinedDate(context, profile.createdAt),
                ),
                _StatItem(
                  icon: Icons.verified_user,
                  label: l10n.status,
                  value: l10n.active,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showPickOptions(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: Text(l10n.takePhoto),
              onTap: () {
                Navigator.pop(context);
                safeAddEvent<UserProfileBloc>(
                    context, UploadProfilePicture('camera'));
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: Text(l10n.chooseFromGallery),
              onTap: () {
                Navigator.pop(context);
                safeAddEvent<UserProfileBloc>(
                    context, UploadProfilePicture('gallery'));
              },
            ),
          ],
        ),
      ),
    );
  }

  String _getJoinedDate(BuildContext context, DateTime createdAt) {
    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 365) {
      return l10n.years((difference.inDays / 365).floor().toString());
    } else if (difference.inDays > 30) {
      return l10n.months((difference.inDays / 30).floor().toString());
    } else {
      return l10n.days(difference.inDays.toString());
    }
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)

  @override

  /// build
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 20,
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: GoogleFonts.cairo(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.cairo(
            fontSize: 12,
            color: Colors.white.withAlpha((0.8 * 255).round()),
          ),
        ),
      ],
    );
  }
}
