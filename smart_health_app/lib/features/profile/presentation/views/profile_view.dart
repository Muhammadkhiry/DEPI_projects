import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_health_app/core/config/app_config.dart';
import 'package:smart_health_app/core/routing/routes.dart';
import 'package:smart_health_app/core/services/auth_session.dart';
import 'package:smart_health_app/core/services/service_locator.dart';
import 'package:smart_health_app/features/auth/presentation/domain/repos/auth_repo.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key});

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  bool isDonorActive = true;

  final AuthSession _session = getIt<AuthSession>();

  @override
  void initState() {
    super.initState();
    // The profile document is live: rebuild whenever it changes.
    _session.addListener(_onSessionChanged);
  }

  @override
  void dispose() {
    _session.removeListener(_onSessionChanged);
    super.dispose();
  }

  void _onSessionChanged() {
    if (mounted) setState(() {});
  }

  String _initials(String name) {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String _bloodTypeLabel(String? type) {
    if (type == null || type.isEmpty) return 'Blood type not set';
    if (type == 'O-') return 'O- Universal Donor';
    return '$type Blood Type';
  }

  Future<void> _logout() async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final result = await getIt<AuthRepo>().logout();
    result.fold(
      (failure) =>
          messenger.showSnackBar(SnackBar(content: Text(failure.errMessage))),
      (_) {
        // Normally the router sends the user to the login screen by itself
        // as soon as FirebaseAuth reports the sign-out. With BYPASS_AUTH the
        // guards are off, so navigate manually.
        if (AppConfig.bypassAuth) router.go(Routes.login);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = _session.profile;
    final String name = profile?.name?.trim() ?? '';
    final String displayName = name.isEmpty ? 'Your name' : name;
    final String email = (profile?.email.isNotEmpty ?? false)
        ? profile!.email
        : (_session.email ?? '');
    final String bloodType = profile?.bloodType ?? '';
    final String photoUrl = profile?.profilePicUrl ?? '';
    final bool hasPhoto = photoUrl.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.neutralBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Header Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Profile',
                    style: AppTextStyles.headlineLarge.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      // Notification Icon with red dot
                      Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: const BoxDecoration(
                              color: AppColors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.notifications_none_outlined,
                              color: AppColors.primary,
                              size: 22,
                            ),
                          ),
                          Positioned(
                            right: 8,
                            top: 8,
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 8),
                      // Avatar Badges
                      CircleAvatar(
                        radius: 16,
                        backgroundColor: AppColors.primary,
                        child: Text(
                          _initials(displayName),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // 2. User Info Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.02),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Avatar Image with Camera Badge
                    Stack(
                      children: [
                        CircleAvatar(
                          radius: 36,
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.12,
                          ),
                          backgroundImage: hasPhoto
                              ? NetworkImage(photoUrl)
                              : null,
                          child: hasPhoto
                              ? null
                              : Text(
                                  _initials(displayName),
                                  style: AppTextStyles.headlineLarge.copyWith(
                                    color: AppColors.primary,
                                    fontSize: 22,
                                  ),
                                ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 12,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    // Name & Details
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                displayName,
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 17,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(
                                Icons.verified,
                                color: Colors.teal,
                                size: 18,
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: AppTextStyles.bodyMedium.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Blood Type Badge
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.water_drop,
                                  size: 12,
                                  color: AppColors.secondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  _bloodTypeLabel(bloodType),
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    color: AppColors.secondary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Quick Stats Grid
              Row(
                children: [
                  _buildStatCard(
                    icon: Icons.bloodtype_outlined,
                    value: '3',
                    label: 'Donations',
                    iconColor: AppColors.secondary,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.calendar_today_outlined,
                    value: '2',
                    label: 'Visits soon',
                    iconColor: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  _buildStatCard(
                    icon: Icons.folder_outlined,
                    value: '12',
                    label: 'Records',
                    iconColor: Colors.teal,
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // 4. Blood Donor Status Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.1),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.water_drop,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Blood Donor Status',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              Text(
                                'Active in emergency donor registry',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: isDonorActive,
                          activeThumbColor: AppColors.primary,
                          onChanged: (val) =>
                              setState(() => isDonorActive = val),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.05),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 6),
                              RichText(
                                text: TextSpan(
                                  style: AppTextStyles.bodyMedium.copyWith(
                                    fontSize: 12,
                                  ),
                                  children: const [
                                    TextSpan(text: 'Next eligible date: '),
                                    TextSpan(
                                      text: 'Nov 12',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '34 days window',
                              style: AppTextStyles.bodyMedium.copyWith(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 5. ACCOUNT Section
              Padding(
                padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                child: Text(
                  'ACCOUNT',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.1,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _buildTileItem(
                      icon: Icons.person_outline,
                      title: 'Personal info',
                      subtitle: displayName,
                      onTap: () => context.push(
                        "${Routes.profile}/${Routes.personalInfo}",
                      ),
                    ),
                    const Divider(
                      height: 1,
                      indent: 50,
                      color: AppColors.border,
                    ),
                    _buildTileItem(
                      icon: Icons.medical_information_outlined,
                      title: 'Medical info',
                      subtitle: bloodType.isEmpty
                          ? 'Add your medical info'
                          : 'Blood type $bloodType',
                      onTap: () => context.push(
                        "${Routes.profile}/${Routes.medicalInfo}",
                      ),
                    ),
                    const Divider(
                      height: 1,
                      indent: 50,
                      color: AppColors.border,
                    ),
                    _buildTileItem(
                      icon: Icons.water_drop_outlined,
                      title: 'Donation history',
                      subtitle: '3 donations logged',
                      onTap: () => context.go(
                        '${Routes.bloodDonation}/${Routes.donationHistory}',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 6. PREFERENCES Section
              Padding(
                padding: const EdgeInsets.only(left: 4.0, bottom: 8.0),
                child: Text(
                  'PREFERENCES',
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 1.1,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: [
                    _buildTileItem(
                      icon: Icons.notifications_none_outlined,
                      title: 'Notification settings',
                      subtitle: 'Urgent SMS, push alerts',
                      onTap: () => context.push(
                        "${Routes.profile}/${Routes.notificationSettings}",
                      ),
                    ),
                    const Divider(
                      height: 1,
                      indent: 50,
                      color: AppColors.border,
                    ),
                    _buildTileItem(
                      icon: Icons.language,
                      title: 'Language',
                      trailingText: 'English (US)',
                      onTap: () {},
                    ),
                    const Divider(
                      height: 1,
                      indent: 50,
                      color: AppColors.border,
                    ),
                    _buildTileItem(
                      icon: Icons.security_outlined,
                      title: 'Account and privacy',
                      subtitle: 'Biometrics & HIPAA consent',
                      onTap: () => context.push(
                        "${Routes.profile}/${Routes.accountPrivacy}",
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // 7. Log Out Button
              Material(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: ListTile(
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.logout,
                      color: AppColors.secondary,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Log out',
                    style: AppTextStyles.bodyLarge.copyWith(
                      color: AppColors.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_forward_ios,
                    size: 14,
                    color: AppColors.secondary,
                  ),
                  onTap: _logout,
                ),
              ),
              const SizedBox(height: 28),

              // 8. Footer Info
              Center(
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: Colors.teal,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Smart Health v1.0 (Build 412)',
                          style: AppTextStyles.bodyMedium.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '© 2026 Smart Health System. Encrypted HIPAA Compliant.',
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 11,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // Quick Stat Helper
  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color iconColor,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.headlineMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.bodyMedium.copyWith(fontSize: 11)),
          ],
        ),
      ),
    );
  }

  // ListTile Helper Item
  Widget _buildTileItem({
    required IconData icon,
    required String title,
    String? subtitle,
    String? trailingText,
    required VoidCallback onTap,
  }) {
    // The tiles sit inside white rounded cards (a DecoratedBox). ListTile paints
    // its ink on the nearest Material, so give it its own transparent one, or
    // Flutter throws "ListTile background color or ink splashes may be invisible".
    return Material(
      color: Colors.transparent,
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        title: Text(
          title,
          style: AppTextStyles.bodyLarge.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: AppTextStyles.bodyMedium.copyWith(fontSize: 12),
              )
            : null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (trailingText != null)
              Text(
                trailingText,
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 13,
                  color: AppColors.textDark,
                ),
              ),
            const SizedBox(width: 4),
            const Icon(
              Icons.arrow_forward_ios,
              size: 14,
              color: AppColors.textMuted,
            ),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
