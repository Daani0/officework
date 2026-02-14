import 'package:flutter/material.dart';

class ProfileMenuHeader extends StatelessWidget {
  const ProfileMenuHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return SizedBox(
      height: size.height * 0.30, // controls green area height
      child: const SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: AssetImage(
                  'assets/images/common/placeholders/whitedoctor_profilepic.png',
                ),
              ),
              SizedBox(height: 12),
              Text(
                'Amelia Renata',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
