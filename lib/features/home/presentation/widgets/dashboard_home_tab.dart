import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fix_it/core/utils/bloc_utils.dart';
import 'package:fix_it/l10n/app_localizations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/constants/app_constants.dart';
import 'package:fix_it/core/utils/app_routes.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../booking/presentation/bloc/bookings_bloc.dart';
import '../../../booking/domain/entities/booking_entity.dart';
import '../../../notifications/presentation/bloc/notifications_bloc.dart';
import 'package:fix_it/core/di/injection_container.dart' as di;
import '../../../notifications/presentation/bloc/notifications_state.dart';
import '../../../notifications/presentation/bloc/notifications_event.dart';

/// Home tab of the main dashboard
///
/// Provides quick access to:
/// - Welcome message with user info
/// - Featured services grid
/// - Quick action buttons
/// - Recent bookings summary
/// - Emergency service access
class DashboardHomeTab extends StatefulWidget {
  const DashboardHomeTab({super.key});

  @override
  State<DashboardHomeTab> createState() => _DashboardHomeTabState();
}

class _DashboardHomeTabState extends State<DashboardHomeTab> {
  @override

  /// initState
  ///
  /// Description: Briefly explain what this method does.
  ///
  /// Parameters:
  /// - (describe parameters)
  ///
  /// Returns:
  /// - (describe return value)
  void initState() {
    super.initState();
    // Load recent bookings and notifications after first frame to ensure providers are available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      safeAddEvent<BookingsBloc>(context, GetUserBookingsEvent());
      safeAddEvent<NotificationsBloc>(context, LoadNotifications());
    });
  }

  // DI fallback helpers
  NotificationsBloc _getNotificationsBloc(BuildContext ctx) {
    try {
      return ctx.read<NotificationsBloc>();
    } catch (_) {
      return di.sl<NotificationsBloc>();
    }
  }

  BookingsBloc _getBookingsBloc(BuildContext ctx) {
    try {
      return ctx.read<BookingsBloc>();
    } catch (_) {
      return di.sl<BookingsBloc>();
    }
  }

  // AuthBloc DI fallback helper: prefer context-provided AuthBloc, else use global DI
  AuthBloc _getAuthBloc(BuildContext ctx) {
    try {
      return ctx.read<AuthBloc>();
    } catch (_) {
      return di.sl<AuthBloc>();
    }
  }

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

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: _buildAppBar(context, theme),
      body: RefreshIndicator(
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(context, theme),
              const SizedBox(height: 24),
              _buildQuickStats(context, theme),
              const SizedBox(height: 24),
              _buildServicesSection(context, theme),
              const SizedBox(height: 24),
              _buildFeaturedServices(context, theme),
              const SizedBox(height: 24),
              _buildQuickActions(context, theme),
              const SizedBox(height: 24),
              _buildRecentActivity(context, theme),
              const SizedBox(height: 80), // Space for bottom navigation
            ],
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, ThemeData theme) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      title: Text(
        AppConstants.appName,
        style: GoogleFonts.cairo(
          color: theme.primaryColor,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      actions: [
        BlocBuilder<NotificationsBloc, NotificationsState>(
          bloc: _getNotificationsBloc(context),
          builder: (context, state) {
            int unreadCount = 0;
            if (state is NotificationsLoaded) {
              unreadCount = state.notifications.where((n) => !n.isRead).length;
            }

            return Stack(
              children: [
                IconButton(
                  icon: Icon(Icons.notifications_outlined,
                      color: theme.primaryColor),
                  onPressed: () {
                    Navigator.pushNamed(context, AppRoutes.notifications);
                  },
                ),
                if (unreadCount > 0)
                  Positioned(
                    right: 8,
                    top: 8,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        unreadCount > 9 ? '9+' : unreadCount.toString(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
        PopupMenuButton<String>(
          onSelected: (value) {
            switch (value) {
              case 'profile':
                Navigator.pushNamed(context, AppRoutes.profile);
                break;
              case 'settings':
                Navigator.pushNamed(context, AppRoutes.settings);
                break;
              case 'help':
                Navigator.pushNamed(context, AppRoutes.help);
                break;
              case 'logout':
                safeAddEvent<AuthBloc>(context, SignOutEvent());
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'profile',
              child: Row(
                children: [
                  Icon(Icons.person_outline),
                  SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.profileTitle),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'settings',
              child: Row(
                children: [
                  Icon(Icons.settings_outlined),
                  SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.settings),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'help',
              child: Row(
                children: [
                  Icon(Icons.help_outline),
                  SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.helpSupport),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'logout',
              child: Row(
                children: [
                  Icon(Icons.logout, color: Colors.red),
                  SizedBox(width: 8),
                  Text(AppLocalizations.of(context)!.logoutTitle,
                      style: TextStyle(color: Colors.red)),
                ],
              ),
            ),
          ],
          icon: Icon(Icons.more_vert, color: theme.primaryColor),
        ),
      ],
    );
  }

  Widget _buildWelcomeSection(BuildContext context, ThemeData theme) {
    return BlocBuilder<AuthBloc, AuthState>(
      bloc: _getAuthBloc(context),
      builder: (context, state) {
        // Temporary debug: log auth state to help diagnose startup behavior.
        // Remove this once we've confirmed the welcome section receives
        // the expected AuthAuthenticated state.
        // ignore: avoid_print
        debugPrint('DashboardHomeTab: Auth state -> $state');
        // Loading states: show an inline progress indicator to avoid a
        // completely blank welcome area while auth status initializes.
        if (state is AuthInitial || state is AuthLoading) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor,
                  theme.primaryColor.withAlpha((0.8 * 255).round())
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        // Unauthenticated: show a friendly CTA prompting the user to sign in
        if (state is AuthUnauthenticated) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.primaryColor,
                  theme.primaryColor.withAlpha((0.8 * 255).round())
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: theme.primaryColor.withAlpha((0.3 * 255).round()),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome',
                  style: GoogleFonts.cairo(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Sign in to see personalized recommendations and bookings.',
                  style: GoogleFonts.cairo(
                    fontSize: 14,
                    color: Colors.white.withAlpha((0.9 * 255).round()),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () =>
                          Navigator.pushNamed(context, AppRoutes.signIn),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: theme.primaryColor,
                      ),
                      child: Text('Sign In', style: GoogleFonts.cairo()),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pushNamed(
                          context, AppRoutes.userTypeSelection),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: BorderSide(
                            color: Colors.white.withAlpha((0.2 * 255).round())),
                      ),
                      child: Text('Create Account', style: GoogleFonts.cairo()),
                    ),
                  ],
                ),
              ],
            ),
          );
        }

        // Authenticated: show personalized welcome info.
        String userName = '';
        String userType = '';
        String? userPhotoUrl;
        if (state is AuthAuthenticated) {
          // Prefer first name from fullName; fall back to email, then a generic label.
          final full = state.user.fullName.trim();
          if (full.isNotEmpty) {
            userName = full.split(' ').first;
          } else if (state.user.email.isNotEmpty) {
            userName = state.user.email.split('@').first;
          } else {
            userName = 'User';
          }

          final ut = state.user.userType.trim().toLowerCase();
          // Profile picture (may be null). Prefer an explicit profilePictureUrl
          // field if available on the user model.
          userPhotoUrl = (state.user.profilePictureUrl ?? '').trim();
          if (ut == 'client') {
            userType = 'Client';
          } else if (ut.isNotEmpty) {
            userType = 'Service Provider';
          } else {
            userType = '';
          }
        }

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.primaryColor,
                theme.primaryColor.withAlpha((0.8 * 255).round())
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: theme.primaryColor.withAlpha((0.3 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Welcome back,',
                          style: GoogleFonts.cairo(
                            fontSize: 16,
                            color: Colors.white.withAlpha((0.9 * 255).round()),
                          ),
                        ),
                        Text(
                          userName,
                          style: GoogleFonts.cairo(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        if (userType.isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color:
                                  Colors.white.withAlpha((0.2 * 255).round()),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              userType,
                              style: GoogleFonts.cairo(
                                fontSize: 12,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Avatar: use CachedNetworkImage inside a ClipOval to provide
                  // explicit loading and error builders. This gives us control
                  // over placeholders (shimmer, asset) and error UI.
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withAlpha((0.2 * 255).round()),
                    ),
                    child: ClipOval(
                      child: (userPhotoUrl != null && userPhotoUrl.isNotEmpty)
                          ? CachedNetworkImage(
                              imageUrl: userPhotoUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color:
                                    Colors.white.withAlpha((0.2 * 255).round()),
                                child: const Center(
                                  child: SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Image.asset(
                                'assets/images/placeholder_profile.png',
                                fit: BoxFit.cover,
                              ),
                            )
                          : Image.asset(
                              'assets/images/placeholder_profile.png',
                              fit: BoxFit.cover,
                            ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'How can we help you today?',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.white.withAlpha((0.9 * 255).round()),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuickStats(BuildContext context, ThemeData theme) {
    return BlocBuilder<BookingsBloc, BookingsState>(
      bloc: _getBookingsBloc(context),
      builder: (context, state) {
        int activeBookings = 0;
        int completedBookings = 0;

        if (state is BookingsLoaded) {
          activeBookings = state.bookings
              .where((b) =>
                  b.status == BookingStatus.pending ||
                  b.status == BookingStatus.confirmed ||
                  b.status == BookingStatus.inProgress)
              .length;
          completedBookings = state.bookings
              .where((b) => b.status == BookingStatus.completed)
              .length;
        }

        return Row(
          children: [
            Expanded(
              child: _buildStatCard(
                title: 'Active Bookings',
                value: activeBookings.toString(),
                icon: Icons.schedule,
                color: Colors.orange,
                onTap: () {
                  // Navigate to bookings tab and filter by active
                },
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                title: 'Completed',
                value: completedBookings.toString(),
                icon: Icons.check_circle,
                color: Colors.green,
                onTap: () {
                  // Navigate to bookings tab and filter by completed
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.1 * 255).round()),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withAlpha((0.1 * 255).round()),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 20),
                  ),
                  const Spacer(),
                  Text(
                    value,
                    style: GoogleFonts.cairo(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeaturedServices(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Popular Services',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            const Spacer(),
            TextButton(
              onPressed: () {
                // Navigate to services tab
              },
              child: Text(
                'View All',
                style: GoogleFonts.cairo(
                  color: theme.primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 120,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildServiceCard(
                context,
                'Plumbing',
                'assets/images/plumbing.png',
                Colors.blue,
                () => Navigator.pushNamed(context, AppRoutes.services),
              ),
              _buildServiceCard(
                context,
                'Electrical',
                'assets/images/electrical.png',
                Colors.orange,
                () => Navigator.pushNamed(context, AppRoutes.services),
              ),
              _buildServiceCard(
                context,
                'Cleaning',
                'assets/images/cleaning.png',
                Colors.green,
                () => Navigator.pushNamed(context, AppRoutes.services),
              ),
              _buildServiceCard(
                context,
                'Painting',
                'assets/images/painting.png',
                Colors.purple,
                () => Navigator.pushNamed(context, AppRoutes.services),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildServiceCard(
    BuildContext context,
    String title,
    String imagePath,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      width: 100,
      margin: const EdgeInsets.only(right: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.1 * 255).round()),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color.withAlpha((0.1 * 255).round()),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    imagePath,
                    width: 24,
                    height: 24,
                    errorBuilder: (context, error, stackTrace) {
                      return Icon(Icons.build, color: color, size: 24);
                    },
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[800],
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Actions',
          style: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 2.5,
          children: [
            _buildQuickActionCard(
              context,
              'Book Service',
              Icons.add_circle_outline,
              theme.primaryColor,
              () => Navigator.pushNamed(context, AppRoutes.services),
            ),
            _buildQuickActionCard(
              context,
              'Emergency',
              Icons.warning_outlined,
              Colors.red,
              () => _showEmergencyDialog(context),
            ),
            _buildQuickActionCard(
              context,
              'Find Providers',
              Icons.search,
              Colors.green,
              () => Navigator.pushNamed(context, AppRoutes.providers),
            ),
            _buildQuickActionCard(
              context,
              'My Bookings',
              Icons.list_alt,
              Colors.blue,
              () {
                // Navigate to bookings tab
              },
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha((0.1 * 255).round()),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withAlpha((0.1 * 255).round()),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.cairo(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[800],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRecentActivity(BuildContext context, ThemeData theme) {
    return BlocBuilder<BookingsBloc, BookingsState>(
      builder: (context, state) {
        if (state is BookingsLoaded && state.bookings.isNotEmpty) {
          final recentBookings = state.bookings.take(3).toList();

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Recent Activity',
                    style: GoogleFonts.cairo(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      // Navigate to bookings tab
                    },
                    child: Text(
                      'View All',
                      style: GoogleFonts.cairo(
                        color: theme.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...recentBookings.map((booking) => Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withAlpha((0.1 * 255).round()),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: theme.primaryColor
                                .withAlpha((0.1 * 255).round()),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.build,
                            color: theme.primaryColor,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                booking
                                    .serviceId, // This should be service name
                                style: GoogleFonts.cairo(
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                ),
                              ),
                              Text(
                                'Status: ${booking.status}',
                                style: GoogleFonts.cairo(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  )),
            ],
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _showEmergencyDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Emergency Service',
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
        content: Text(
          'Do you need urgent assistance? Our emergency services are available 24/7.',
          style: GoogleFonts.cairo(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text('Cancel', style: GoogleFonts.cairo()),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              // Handle emergency booking
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text('Call Emergency', style: GoogleFonts.cairo()),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection(BuildContext context, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Our Services',
              style: GoogleFonts.cairo(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[800],
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.services);
              },
              child: Text(
                'View All',
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: theme.primaryColor,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Services Grid
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
          children: [
            _buildServiceCard(
              context,
              'Plumbing',
              'assets/images/plumbing.png',
              Colors.blue,
              () => Navigator.pushNamed(context, AppRoutes.services,
                  arguments: {'category': 'Plumbing'}),
            ),
            _buildServiceCard(
              context,
              'Electrical',
              'assets/images/electrical.png',
              Colors.orange,
              () => Navigator.pushNamed(context, AppRoutes.services,
                  arguments: {'category': 'Electrical'}),
            ),
            _buildServiceCard(
              context,
              'Cleaning',
              'assets/images/cleaning.png',
              Colors.green,
              () => Navigator.pushNamed(context, AppRoutes.services,
                  arguments: {'category': 'Cleaning'}),
            ),
            _buildServiceCard(
              context,
              'Painting',
              'assets/images/painting.png',
              Colors.purple,
              () => Navigator.pushNamed(context, AppRoutes.services,
                  arguments: {'category': 'Painting'}),
            ),
          ],
        ),
        const SizedBox(height: 16),
        // Search Services Bar
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withAlpha((0.1 * 255).round()),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.search);
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(Icons.search, color: theme.primaryColor, size: 24),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Search for services near you...',
                        style: GoogleFonts.cairo(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ),
                    Icon(Icons.arrow_forward_ios,
                        color: Colors.grey[400], size: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _onRefresh() async {
    safeAddEvent<BookingsBloc>(context, GetUserBookingsEvent());
    safeAddEvent<NotificationsBloc>(context, LoadNotifications());
  }
}
