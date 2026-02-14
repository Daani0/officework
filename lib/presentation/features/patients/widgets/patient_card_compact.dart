// lib/presentation/features/patient_list/widgets/patient_card_compact.dart

import 'package:flutter/material.dart';

import '../../patient_details/widgets/patient_avatar.dart';

const Color primaryGreen = Color(0xff199A8E);

class PatientCardCompact extends StatelessWidget {
  final String name;
  final String age;
  final String gender;
  final String? mobile;
  final String condition;
  final String lastVisit;
  final String imageUrl;
  final VoidCallback onTap;
  final bool isActive;

  const PatientCardCompact({
    super.key,
    required this.name,
    required this.age,
    required this.gender,
    this.mobile,
    required this.condition,
    required this.lastVisit,
    required this.imageUrl,
    required this.onTap,
    this.isActive = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              UserAvatar(
                userName: name,
                imageUrl: imageUrl,
                radius: 25,
              ),

              const SizedBox(width: 12),

              // Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.black87,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Gender - $gender',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[700],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (mobile != null) ...[
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(Icons.phone, size: 12, color: primaryGreen),
                          const SizedBox(width: 4),
                          Text(
                            'Last Call: $lastVisit',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              Icon(
                Icons.chevron_right,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
