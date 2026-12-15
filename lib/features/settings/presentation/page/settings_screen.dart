import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:medical_app/core/constants/app_assets.dart';
import 'package:medical_app/core/functions/custom_snake_bar.dart';
import 'package:medical_app/core/functions/navigations.dart';
import 'package:medical_app/core/routes/routes.dart';
import 'package:medical_app/core/services/local/shared_pref.dart';
import 'package:medical_app/core/styles/app_colors.dart';
import 'package:medical_app/core/styles/text_styles.dart';
import 'package:medical_app/core/widgets/mybodyview.dart';
import 'package:medical_app/features/auth/data/repo/repo.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isLoggingOut = false;

  void _handleLogout() async {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out of your account?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.redcolor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.pop(dialogCtx);
              setState(() => isLoggingOut = true);

              final result = await AuthRepo.logout();
              setState(() => isLoggingOut = false);

              if (mounted) {
                if (result.success) {
                  mydiag(context, result.message ?? "Logged out successfully", AppColors.primaryColor);
                  pushReplacement(context, Routes.login);
                } else {
                  mydiag(context, result.message ?? "Failed to logout", AppColors.redcolor);
                }
              }
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = SharedPref.getuserinfo();
    final patientImage = SharedPref.getPatientImage();

    return Scaffold(
      backgroundColor: AppColors.darkwhite,
      appBar: AppBar(
        title: Text(
          "Settings & Menu",
          style: TextStyles.title.copyWith(fontSize: 20),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: MyBodyView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            children: [
              // User Profile Top Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.lightgrey1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Avatar
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: AppColors.primaryColor, width: 2.5),
                      ),
                      child: ClipOval(
                        child: patientImage.isNotEmpty
                            ? CachedNetworkImage(
                                imageUrl: patientImage,
                                fit: BoxFit.cover,
                                errorWidget: (context, url, error) => Image.asset(AppAssets.profile, fit: BoxFit.cover),
                              )
                            : Image.asset(AppAssets.profile, fit: BoxFit.cover),
                      ),
                    ),
                    const Gap(14),
                    Text(
                      user?.username != null && user!.username!.isNotEmpty
                          ? user.username!
                          : "Patient User",
                      style: TextStyles.title.copyWith(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (user?.email != null && user!.email!.isNotEmpty) ...[
                      const Gap(4),
                      Text(
                        user.email!,
                        style: TextStyles.caption2.copyWith(color: AppColors.greycolor),
                      ),
                    ],
                  ],
                ),
              ),
              const Gap(24),

              // Menu Items Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.backgroundColor,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.lightgrey1),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Item 1: Profile Info
                    _buildMenuItem(
                      icon: Icons.person_outline_rounded,
                      iconColor: AppColors.primaryColor,
                      title: "Profile Info",
                      subtitle: "View and edit your personal information",
                      onTap: () {
                        pushTo(context, Routes.patientProfile);
                      },
                    ),
                    const Divider(color: AppColors.lightgrey1, height: 1, indent: 64),

                    // Item 2: Medical Records
                    _buildMenuItem(
                      icon: Icons.folder_shared_outlined,
                      iconColor: AppColors.purple,
                      title: "Medical Records",
                      subtitle: "Prescriptions, lab reports, and scans",
                      onTap: () {
                        pushTo(context, Routes.medicalRecords);
                      },
                    ),
                    const Divider(color: AppColors.lightgrey1, height: 1, indent: 64),

                    // Item 3: Logout
                    _buildMenuItem(
                      icon: Icons.logout_rounded,
                      iconColor: AppColors.redcolor,
                      title: "Logout",
                      subtitle: "Sign out of your account",
                      isDestructive: true,
                      onTap: isLoggingOut ? null : _handleLogout,
                    ),
                  ],
                ),
              ),
              if (isLoggingOut) ...[
                const Gap(24),
                const Center(
                  child: CircularProgressIndicator(color: AppColors.primaryColor),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback? onTap,
    bool isDestructive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const Gap(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyles.title.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDestructive ? AppColors.redcolor : AppColors.blackColor,
                    ),
                  ),
                  const Gap(2),
                  Text(
                    subtitle,
                    style: TextStyles.caption2.copyWith(color: AppColors.bodycolor),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: AppColors.greycolor,
            ),
          ],
        ),
      ),
    );
  }
}
