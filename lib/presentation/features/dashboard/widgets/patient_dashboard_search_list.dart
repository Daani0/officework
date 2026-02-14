import 'package:doctor_app/presentation/features/dashboard/widgets/patient_dashboard_tile.dart';
import 'package:flutter/material.dart';
import '../../dashboard/widgets/dashboard_card.dart';

class PatientSearchList extends StatelessWidget {
  const PatientSearchList({super.key});

  @override
  Widget build(BuildContext context) {
    return DashboardCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                "Recent Patient Searches",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const Spacer(),
              TextButton(
                onPressed: () {},
                child: const Text("View All",
                    style: TextStyle(color: Color(0xff199A8E))),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const PatientDashboardTile("Aman Gupta", "2 hours ago"),
          const Divider(height: 24),
          const PatientDashboardTile("Priya Patel", "5 hours ago"),
          const Divider(height: 24),
          const PatientDashboardTile("Karan Mehta", "1 day ago"),
        ],
      ),
    );
  }
}
