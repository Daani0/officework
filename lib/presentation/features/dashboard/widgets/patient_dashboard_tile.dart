import 'package:flutter/material.dart';

class PatientDashboardTile extends StatelessWidget {
  final String name;
  final String time;

  const PatientDashboardTile(this.name, this.time, {super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundImage: AssetImage(
            'assets/images/common/placeholders/blackdoctor_profilepic.png',
          ),
          backgroundColor: Color(0xff199A8E),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: const TextStyle(fontWeight: FontWeight.w600)),
              Text(
                "Searched your profile • $time",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ),
        OutlinedButton(
          onPressed: () {},
          child: const Text(
            "View",
          ),
        ),
      ],
    );
  }
}
