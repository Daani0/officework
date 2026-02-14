import 'package:flutter/material.dart';
import 'patient_list_tile.dart';

class PatientCard extends StatelessWidget {
  final String name;
  final String age;
  final String condition;
  final String visits;
  final String lastVisit;
  final String imageUrl;

  const PatientCard({
    super.key,
    required this.name,
    required this.age,
    required this.condition,
    required this.visits,
    required this.lastVisit,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: PatientListTile(
        name: name,
        age: age,
        condition: condition,
        visits: visits,
        lastVisit: lastVisit,
        imageUrl: imageUrl,
      ),
    );
  }
}
