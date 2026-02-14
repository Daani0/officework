import 'package:doctor_app/core/constants/bottom_nav_bar.dart';
import 'package:doctor_app/presentation/features/patient_details/screens/patient_details_screen.dart';
import 'package:doctor_app/presentation/routes/app_router.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/constants/Responsive_utils.dart';
import '../../patient_details/widgets/patient_avatar.dart';
import '../../patients/models/patient_model.dart';

class PatientDashboardlist extends StatelessWidget {
  final int healthcareId;
  final List<UserHealthcareMappingModel> recentPatients;

  const PatientDashboardlist({
    super.key,
    required this.recentPatients,
    required this.healthcareId,
  });

  static const primaryGreen = Color(0xff10B981);

  @override
  Widget build(BuildContext context) {
    final uniquePatients = _uniquePatients(recentPatients);

    if (uniquePatients.isEmpty) {
      return _emptyState(context);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionHeader(
          context,
          title: "Recent Patients",
          icon: Icons.people,
          onViewAll: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BottomNavBar(
                  healthcareId: healthcareId,
                  initialIndex: 1,
                ),
              ),
            );
          },
        ),
        SizedBox(height: ResponsiveUtils.hp(context, 1.5)),
        Column(
          children: uniquePatients
              .take(3)
              .map((patient) => _patientCard(context, patient))
              .toList(),
        ),
      ],
    );
  }

  Widget _emptyState(BuildContext context) {
    return Container(
      padding: ResponsiveUtils.all(context, 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(ResponsiveUtils.radius(context)),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(
            Icons.people_outline,
            size: 64,
            color: Colors.grey.shade400,
          ),
          SizedBox(height: ResponsiveUtils.hp(context, 2)),
          Text(
            'No Patients Yet',
            style: TextStyle(
              fontSize: ResponsiveUtils.sp(context, 16, min: 14, max: 20),
              fontWeight: FontWeight.w600,
              color: Colors.grey.shade700,
            ),
          ),
          SizedBox(height: ResponsiveUtils.hp(context, 1)),
          Text(
            'Complete your profile to start receiving patients',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 16),
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  // ===== Reusable Section Header =====
  Widget _sectionHeader(
    BuildContext context, {
    required String title,
    required IconData icon,
    required VoidCallback onViewAll,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Label
        Container(
          padding: ResponsiveUtils.symmetric(context, h: 3, v: 0.8),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF9F7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: ResponsiveUtils.iconSize(
                  context,
                  mobile: 16,
                  tablet: 18,
                  desktop: 20,
                ),
                color: const Color(0xFF199A8E),
              ),
              SizedBox(width: ResponsiveUtils.wp(context, 1.5)),
              Text(
                title,
                style: TextStyle(
                  fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 16),
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF199A8E),
                ),
              ),
            ],
          ),
        ),

        // View All
        if (recentPatients.length > 3)
          TextButton(
            onPressed: onViewAll,
            child: Text(
              "View All",
              style: TextStyle(
                fontSize: ResponsiveUtils.sp(context, 13, min: 11, max: 16),
                fontWeight: FontWeight.w600,
                color: primaryGreen,
              ),
            ),
          ),
      ],
    );
  }

  Widget _patientCard(
    BuildContext context,
    UserHealthcareMappingModel patient,
  ) {
    final radius = ResponsiveUtils.radius(context);
    final user = patient.user;
    final patientName = user != null
        ? [
            user.firstName?.trim(),
            user.lastName?.trim(),
          ].where((e) => e != null && e!.isNotEmpty).join(' ')
        : '';

    final displayName =
        patientName.isNotEmpty ? patientName : 'Patient ${patient.userId}';

    final patientGender = user?.gender ?? 'Unknown';

    // Show clinic name as fallback
    final clinicName = patient.clinic?.clinicName ?? 'Unknown Clinic';

    final createdDate = DateTime.tryParse(patient.createdOn);
    String lastVisitText = 'Unknown';
    if (createdDate != null) {
      final now = DateTime.now();
      final difference = now.difference(createdDate);

      if (difference.inDays == 0) {
        lastVisitText = 'Today';
      } else if (difference.inDays == 1) {
        lastVisitText = 'Yesterday';
      } else if (difference.inDays < 7) {
        lastVisitText = '${difference.inDays} days ago';
      } else if (difference.inDays < 30) {
        lastVisitText = '${(difference.inDays / 7).floor()} weeks ago';
      } else {
        lastVisitText = '${(difference.inDays / 30).floor()} months ago';
      }
    }

    return InkWell(
      borderRadius: BorderRadius.circular(radius),
      onTap: () {
        final patientId = user?.id ?? patient.userId;
        final name =
            patientName.isNotEmpty ? patientName : 'Patient $patientId';

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PatientDetailsScreen(
              patientId: patientId.toString(),
              patientName: name,
            ),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: ResponsiveUtils.hp(context, 1.5)),
        padding: ResponsiveUtils.all(context, 3.5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(radius),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Avatar
            UserAvatar(
              userName: displayName,
              imageUrl:
                  'https://ui-avatars.com/api/?name=${Uri.encodeComponent(displayName ?? 'Patient')}', // safe fallback
              radius: ResponsiveUtils.wp(context, 7),
            ),
            SizedBox(width: ResponsiveUtils.wp(context, 3)),

            // Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize:
                          ResponsiveUtils.sp(context, 15, min: 13, max: 20),
                      color: user == null ? Colors.grey.shade600 : Colors.black,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.hp(context, 0.5)),

                  // Show clinic name if user data is missing
                  Text(
                    user != null ? 'Gender: $patientGender' : clinicName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize:
                          ResponsiveUtils.sp(context, 13, min: 11, max: 17),
                    ),
                  ),

                  SizedBox(height: ResponsiveUtils.hp(context, 0.5)),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: ResponsiveUtils.sp(context, 12, min: 10, max: 16),
                        color: Colors.grey.shade500,
                      ),
                      SizedBox(width: ResponsiveUtils.wp(context, 1)),
                      Text(
                        'Joined: $lastVisitText',
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize:
                              ResponsiveUtils.sp(context, 12, min: 10, max: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Right Icon/Status
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: patient.isActive
                    ? const Color(0xFFEFF9F7)
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                patient.isActive ? Icons.check_circle : Icons.pending,
                color: patient.isActive ? primaryGreen : Colors.grey,
                size: ResponsiveUtils.iconSize(
                  context,
                  mobile: 22,
                  tablet: 26,
                  desktop: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

List<UserHealthcareMappingModel> _uniquePatients(
  List<UserHealthcareMappingModel> patients,
) {
  final map = <int, UserHealthcareMappingModel>{};

  for (final patient in patients) {
    // userId is the uniqueness key
    map[patient.userId] = patient;
  }

  return map.values.toList();
}
