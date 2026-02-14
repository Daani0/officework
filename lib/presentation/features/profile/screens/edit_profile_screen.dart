import 'package:doctor_app/core/theme/app_theme.dart';
import 'package:doctor_app/core/widgets/skeleton_loader.dart';
import 'package:doctor_app/presentation/features/auth/screens/forgot_password_screen.dart';
import 'package:doctor_app/presentation/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:doctor_app/presentation/features/profile/widgets/profile_screen_widgets/update_profile_button.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../auth/service/auth_provider.dart';
import '../provider/profile_notifier.dart';
import '../widgets/profile_screen_widgets/profile_header.dart';
import '../models/user_profile_model.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ===== Personal Info Controllers =====
  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController genderController;
  late TextEditingController mobileController;
  late TextEditingController addressController;
  late TextEditingController ageController;
  late TextEditingController dobController;

  // ===== Healthcare Professional Controllers =====
  late TextEditingController experienceController;
  late TextEditingController qualificationController;
  late TextEditingController registrationNumberController;
  late TextEditingController registrationCouncilController;
  late TextEditingController consultationFeeController;
  late TextEditingController aboutController;

  bool _isUpdatingPersonal = false;
  bool _isUpdatingHealthcare = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _initializeControllers();
  }

  void _initializeControllers() {
    final profileAsync = ref.read(profileProvider);
    final user = profileAsync.maybeWhen(
      data: (profile) => profile,
      orElse: () => UserProfileModel.empty(),
    );

    final doctorUser = user.user;

    // Personal Info
    firstNameController =
        TextEditingController(text: doctorUser?.firstName ?? '');
    lastNameController =
        TextEditingController(text: doctorUser?.lastName ?? '');
    genderController = TextEditingController(text: doctorUser?.gender ?? '');
    mobileController = TextEditingController(text: doctorUser?.mobile ?? '');
    addressController = TextEditingController(text: doctorUser?.address ?? '');
    ageController = TextEditingController(text: doctorUser?.age ?? '');
    dobController = TextEditingController(text: doctorUser?.dob ?? '');

    // Healthcare Professional Info
    experienceController =
        TextEditingController(text: user.experienceYears?.toString() ?? '');
    qualificationController =
        TextEditingController(text: user.qualification ?? '');
    registrationNumberController =
        TextEditingController(text: user.registrationNumber ?? '');
    registrationCouncilController =
        TextEditingController(text: user.registrationCouncil ?? '');
    consultationFeeController =
        TextEditingController(text: user.consultationFee?.toString() ?? '');
    aboutController = TextEditingController(text: user.about ?? '');
  }

  @override
  void dispose() {
    _tabController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    genderController.dispose();
    mobileController.dispose();
    addressController.dispose();
    ageController.dispose();
    dobController.dispose();
    experienceController.dispose();
    qualificationController.dispose();
    registrationNumberController.dispose();
    registrationCouncilController.dispose();
    consultationFeeController.dispose();
    aboutController.dispose();
    super.dispose();
  }

  String? _formatDob(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      if (raw.contains('T')) return raw;
      final parts = raw.contains('-') ? raw.split('-') : raw.split('/');
      final day = parts[0].padLeft(2, '0');
      final month = parts[1].padLeft(2, '0');
      final year = parts[2];
      return "$year-$month-${day}T00:00:00";
    } catch (_) {
      return null;
    }
  }

  // ✅ UPDATE PERSONAL INFO ONLY
  Future<void> _updatePersonalInfo(UserProfileModel user) async {
    FocusScope.of(context).unfocus();
    if (_isUpdatingPersonal) return;

    setState(() => _isUpdatingPersonal = true);

    try {
      final notifier = ref.read(profileProvider.notifier);

      final updatedUser = user.copyWith(
        user: user.user?.copyWith(
          firstName: firstNameController.text.trim(),
          lastName: lastNameController.text.trim(),
          gender: genderController.text.trim().isNotEmpty
              ? genderController.text.trim()
              : user.user?.gender,
          mobile: mobileController.text.trim().isNotEmpty
              ? mobileController.text.trim()
              : user.user?.mobile,
          address: addressController.text.trim().isNotEmpty
              ? addressController.text.trim()
              : user.user?.address,
          age: ageController.text.trim().isNotEmpty
              ? ageController.text.trim()
              : user.user?.age,
          dob: dobController.text.trim().isNotEmpty
              ? _formatDob(dobController.text.trim())
              : user.user?.dob,
        ),
      );

      debugPrint("🔵 PERSONAL INFO UPDATE => ${updatedUser.user?.toJson()}");

      // ✅ Call ONLY user profile update API
      await notifier.updateUserInfo(updatedUser);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Personal information updated successfully"),
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 800),
        ),
      );

// Small delay so snackbar shows before navigation
      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        context.go(AppRoutes.home, extra: 2);
      }
    } catch (e) {
      debugPrint("❌ Personal info update failed: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to update personal info: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingPersonal = false);
    }
  }

  // ✅ UPDATE HEALTHCARE INFO ONLY
  Future<void> _updateHealthcareInfo(UserProfileModel user) async {
    FocusScope.of(context).unfocus();
    if (_isUpdatingHealthcare) return;

    setState(() => _isUpdatingHealthcare = true);

    try {
      final notifier = ref.read(profileProvider.notifier);

      final updatedUser = user.copyWith(
        qualification: qualificationController.text.trim(),
        experienceYears: int.tryParse(experienceController.text.trim()) ??
            user.experienceYears,
        registrationNumber: registrationNumberController.text.trim(),
        registrationCouncil: registrationCouncilController.text.trim(),
        consultationFee:
            double.tryParse(consultationFeeController.text.trim()) ??
                user.consultationFee,
        about: aboutController.text.trim(),
      );

      debugPrint(
          "🏥 HEALTHCARE INFO UPDATE => Qualification: ${updatedUser.qualification}, Experience: ${updatedUser.experienceYears}");

      // ✅ Call ONLY healthcare profile update API
      await notifier.updateHealthcareInfo(updatedUser);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Healthcare information updated successfully"),
          backgroundColor: Colors.green,
          duration: Duration(milliseconds: 800),
        ),
      );

      await Future.delayed(const Duration(milliseconds: 800));

      if (mounted) {
        context.go(AppRoutes.home, extra: 2);
      }
    } catch (e) {
      debugPrint("❌ Healthcare info update failed: $e");

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Failed to update healthcare info: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isUpdatingHealthcare = false);
    }
  }

  OutlineInputBorder _border({Color color = const Color(0xff199A8E)}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: 1.4),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        inputFormatters: inputFormatters,
        controller: controller,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          filled: true,
          fillColor: Colors.white,
          enabledBorder: _border(),
          focusedBorder: _border(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => const Scaffold(
        body: EditProfileSkeletonLoader(),
      ),
      error: (_, __) => const Scaffold(
        body: SizedBox.shrink(),
      ),
      data: (user) {
        final size = ResponsiveUtils.size(context);
        final topGreenHeight = size.height * 0.18;
        final avatarRadius = size.width * 0.15;

        return Scaffold(
          body: Stack(
            children: [
              // ── Full-screen green gradient ──────────────────
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFE9F8F3), Color(0xFF9FE3C8)],
                  ),
                ),
              ),

              // ── Back button ─────────────────────────────────
              SafeArea(
                child: Padding(
                  padding: ResponsiveUtils.only(context, left: 2),
                  child: IconButton(
                    icon: Icon(
                      Icons.arrow_back_ios_new,
                      size: ResponsiveUtils.iconSize(context),
                    ),
                    onPressed: () => context.go(AppRoutes.home, extra: 2),
                  ),
                ),
              ),

              // ── White body with tabs ────────────────────────
              Positioned(
                top: topGreenHeight,
                left: 0,
                right: 0,
                bottom: 0,
                child: Container(
                  padding: EdgeInsets.fromLTRB(
                    0,
                    avatarRadius + ResponsiveUtils.hp(context, 2),
                    0,
                    0,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(28)),
                  ),
                  child: Column(
                    children: [
                      // ── Tab Bar ─────────────────────────────
                      Container(
                        margin: EdgeInsets.symmetric(
                          horizontal: ResponsiveUtils.wp(context, 4),
                        ),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TabBar(
                          controller: _tabController,
                          indicator: BoxDecoration(
                            color: const Color(0xff199A8E),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          labelColor: Colors.white,
                          unselectedLabelColor: Colors.black54,
                          labelStyle: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                          ),
                          tabs: const [
                            Tab(text: '        Personal        '),
                            Tab(text: '        Healthcare        '),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // ── Tab Views ───────────────────────────
                      Expanded(
                        child: TabBarView(
                          controller: _tabController,
                          children: [
                            // ═══════════════════════════════════════
                            // TAB 1: PERSONAL INFO
                            // ═══════════════════════════════════════
                            _buildPersonalInfoTab(user),

                            // ═══════════════════════════════════════
                            // TAB 2: HEALTHCARE INFO
                            // ═══════════════════════════════════════
                            _buildHealthcareInfoTab(user),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // ── Floating avatar ─────────────────────────────
              Positioned(
                top: topGreenHeight - avatarRadius,
                left: 0,
                right: 0,
                child: ProfileHeader(avatarRadius: avatarRadius),
              ),
            ],
          ),
        );
      },
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // PERSONAL INFO TAB
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildPersonalInfoTab(UserProfileModel user) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveUtils.wp(context, 4),
            16,
            ResponsiveUtils.wp(context, 4),
            100, // Space for button
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: firstNameController,
                label: 'First Name',
                hint: 'Enter your first name',
              ),
              _buildTextField(
                controller: lastNameController,
                label: 'Last Name',
                hint: 'Enter your last name',
              ),
              _buildTextField(
                controller: genderController,
                label: 'Gender',
                hint: 'Enter gender',
              ),
              _buildTextField(
                controller: mobileController,
                label: 'Mobile',
                hint: 'Enter mobile number',
                keyboardType: TextInputType.phone,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(10),
                ],
              ),
              _buildTextField(
                controller: addressController,
                label: 'Address',
                hint: 'Enter your address',
              ),
              _buildTextField(
                controller: ageController,
                label: 'Age',
                hint: 'Enter your age',
              ),
              _buildTextField(
                controller: dobController,
                label: 'Date of Birth',
                hint: 'DD-MM-YYYY',
              ),
            ],
          ),
        ),

        // ── Update Personal Info Button ─────────────────
        Positioned(
          left: ResponsiveUtils.wp(context, 4),
          right: ResponsiveUtils.wp(context, 4),
          bottom: ResponsiveUtils.hp(context, 2),
          child: SafeArea(
            child: _isUpdatingPersonal
                ? const Center(child: CircularProgressIndicator())
                : UpdateProfileButton(
                    color: const Color(0xff199A8E),
                    title: 'Update Personal Info',
                    onPressed: () => _updatePersonalInfo(user),
                  ),
          ),
        ),
      ],
    );
  }

  // ═══════════════════════════════════════════════════════════════════
  // HEALTHCARE INFO TAB
  // ═══════════════════════════════════════════════════════════════════
  Widget _buildHealthcareInfoTab(UserProfileModel user) {
    return Stack(
      children: [
        SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            ResponsiveUtils.wp(context, 4),
            16,
            ResponsiveUtils.wp(context, 4),
            100, // Space for button
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildTextField(
                controller: qualificationController,
                label: 'Qualification',
                hint: 'Enter your qualification',
              ),
              _buildTextField(
                controller: experienceController,
                label: 'Experience Years',
                hint: 'Enter your experience',
                maxLines: 1,
              ),
              _buildTextField(
                controller: registrationNumberController,
                label: 'Registration Number',
                hint: 'Enter registration number',
              ),
              _buildTextField(
                controller: registrationCouncilController,
                label: 'Registration Council',
                hint: 'Enter registration council',
              ),
              _buildTextField(
                controller: consultationFeeController,
                label: 'Consultation Fee',
                hint: 'Enter consultation fee',
                maxLines: 1,
              ),
              _buildTextField(
                controller: aboutController,
                label: 'About',
                hint: 'Write something about yourself',
                maxLines: 3,
              ),
            ],
          ),
        ),

        // ── Update Healthcare Info Button ───────────────
        Positioned(
          left: ResponsiveUtils.wp(context, 4),
          right: ResponsiveUtils.wp(context, 4),
          bottom: ResponsiveUtils.hp(context, 2),
          child: SafeArea(
            child: _isUpdatingHealthcare
                ? const Center(child: CircularProgressIndicator())
                : UpdateProfileButton(
                    color: const Color(0xff199A8E),
                    title: 'Update Healthcare Info',
                    onPressed: () => _updateHealthcareInfo(user),
                  ),
          ),
        ),
      ],
    );
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _showLogoutDialog(BuildContext context, WidgetRef ref) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Logout', textAlign: TextAlign.center),
        content: const Text(
          'Are you sure you want to logout?',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w200),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        actions: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 100,
                height: 40,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.inputfieldbordercolor),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: TextButton(
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  onPressed: () => context.pop(),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(
                      color: AppColors.inputfieldbordercolor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              SizedBox(
                width: 100,
                height: 40,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () async => _handleLogout(context, ref),
                  child: const Text(
                    'Logout',
                    style: TextStyle(color: AppColors.background),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    try {
      final authNotifier = ref.read(authProvider.notifier);
      await authNotifier.logout();
      if (context.mounted) context.go(AppRoutes.login);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Logout failed. Please try again.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);

    return profileAsync.when(
      loading: () => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text("Profile", style: AppTextStyles.heading2),
          centerTitle: true,
          backgroundColor: AppColors.loginGreen,
          elevation: 0,
          toolbarHeight: ResponsiveUtils.appBarHeight(context),
        ),
        body: const ProfileScreenSkeletonLoader(),
      ),
      error: (_, __) => const Scaffold(
        body: SizedBox.shrink(),
      ),
      data: (user) {
        final doctorUser = user.user; // ✅ NOW it's valid

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            title: Text("Profile", style: AppTextStyles.heading2),
            centerTitle: true,
            backgroundColor: AppColors.loginGreen,
            elevation: 0,
            toolbarHeight: ResponsiveUtils.appBarHeight(context),
          ),
          body: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.all(ResponsiveUtils.wp(context, 5)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _profileHeader(context, user),
                  SizedBox(height: ResponsiveUtils.hp(context, 3)),
                  _infoCard(context, ResponsiveUtils.radius(context), user),
                  SizedBox(height: ResponsiveUtils.hp(context, 4)),
                  _actionTile(
                    context,
                    icon: Icons.edit,
                    title: "Edit Profile",
                    onTap: () => context.go(AppRoutes.editProfile),
                  ),
                  _actionTile(
                    context,
                    icon: Icons.lock_outline,
                    title: "Change Password",
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ForgotPasswordScreen(
                          email: doctorUser?.email ?? '',
                        ),
                      ),
                    ),
                  ),
                  _actionTile(
                    context,
                    icon: Icons.settings_outlined,
                    title: "Help & Support",
                    onTap: () => context.go(AppRoutes.support),
                  ),
                  _actionTile(
                    context,
                    icon: Icons.logout,
                    title: "Logout",
                    isDestructive: true,
                    onTap: () => _showLogoutDialog(context, ref),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _profileHeader(BuildContext context, UserProfileModel user) {
    final avatarSize = ResponsiveUtils.wp(context, 28);
    final doctorUser = user.user;

    final imageProvider = ProfilePictureHelper.getImageProvider(
      doctorUser?.profilePictureBase64,
    );

    return Column(
      children: [
        Container(
          width: avatarSize,
          height: avatarSize,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [AppColors.greenbg, AppColors.loginGreen],
            ),
          ),
          child: Center(
            child: CircleAvatar(
              radius: avatarSize / 2.2,
              backgroundColor: Colors.white,
              backgroundImage: imageProvider,
              child: imageProvider == null
                  ? Text(
                      ProfilePictureHelper.getInitials(
                        "${doctorUser?.firstName ?? ''} ${doctorUser?.lastName ?? ''}",
                      ),
                      style: TextStyle(
                        fontSize: avatarSize / 3,
                        fontWeight: FontWeight.bold,
                        color: AppColors.loginGreen,
                      ),
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(height: ResponsiveUtils.hp(context, 2)),
        Text(
          "${doctorUser?.firstName ?? ''} ${doctorUser?.lastName ?? ''}",
          style: AppTextStyles.heading1
              .copyWith(fontSize: ResponsiveUtils.sp(context, 22, max: 28)),
        ),
        SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
        Text(
          doctorUser?.email ?? "",
          style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textLight),
        ),
      ],
    );
  }

  Widget _infoCard(BuildContext context, double radius, UserProfileModel user) {
    final doctorUser = user.user;

    return Container(
      width: double.infinity,
      padding: ResponsiveUtils.symmetric(context, h: 4, v: 2),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _infoRow(context, "Full Name",
              "${doctorUser?.firstName ?? ''} ${doctorUser?.lastName ?? ''}"),
          _divider(),
          _infoRow(context, "Phone", doctorUser?.mobile ?? ''),
          _divider(),
          _infoRow(context, "Gender", doctorUser?.gender ?? ''),
          _divider(),
          _infoRow(context, "Date of Birth", doctorUser?.dob ?? ''),
          _divider(),
          _infoRow(context, "Location", doctorUser?.address ?? ''),
          _divider(),
          _infoRow(context, "Qualification", user.qualification ?? ''),
          _divider(),
          _infoRow(context, "Experience", "${user.experienceYears ?? 0} yrs"),
          _divider(),
          _infoRow(
              context, "Registration Number", user.registrationNumber ?? ''),
          _divider(),
          _infoRow(
              context, "Registration Council", user.registrationCouncil ?? ''),
          _divider(),
          _infoRow(
            context,
            "Consultation Fee",
            user.consultationFee != null ? "₹ ${user.consultationFee}" : '',
          ),
          _divider(),
          _infoRow(context, "About", user.about ?? ''),
          _divider(),
          _infoRow(context, "Age", doctorUser?.age ?? ''),
        ],
      ),
    );
  }

  Widget _infoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: ResponsiveUtils.symmetric(context, v: 1.2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: AppTextStyles.bodyMedium
                  .copyWith(color: AppColors.textLight)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodyMedium.copyWith(
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionTile(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    final radius = ResponsiveUtils.radius(context);

    return Padding(
      padding: ResponsiveUtils.symmetric(context, v: 1.2),
      child: Material(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(radius),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(radius),
          onTap: onTap,
          child: Padding(
            padding: ResponsiveUtils.symmetric(context, h: 4, v: 2),
            child: Row(
              children: [
                Icon(
                  icon,
                  size: ResponsiveUtils.iconSize(context),
                  color: isDestructive ? AppColors.error : AppColors.textDark,
                ),
                SizedBox(width: ResponsiveUtils.wp(context, 4)),
                Expanded(
                  child: Text(
                    title,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color:
                          isDestructive ? AppColors.error : AppColors.textDark,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.arrow_forward_ios,
                    size: 16, color: AppColors.textLight),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Divider(
      height: 1,
      thickness: 0.7,
      color: AppColors.dividerColor,
    );
  }
}
