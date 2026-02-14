import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/user_profile_model.dart';
import '../../provider/profile_notifier.dart';

// ═══════════════════════════════════════════════════════════════════
//  ProfileHeader
//
//  • Reads the current profile from profileProvider so the avatar
//    always shows the real photo (or initials fallback).
//  • Camera badge opens the image picker.
//  • Previously used a hardcoded AssetImage — that was the reason
//    the live profile picture never appeared on the edit screen.
// ═══════════════════════════════════════════════════════════════════

class ProfileHeader extends ConsumerStatefulWidget {
  final double avatarRadius;

  const ProfileHeader({super.key, required this.avatarRadius});

  @override
  ConsumerState<ProfileHeader> createState() => _ProfileHeaderState();
}

class _ProfileHeaderState extends ConsumerState<ProfileHeader> {
  File? _pickedFile; // local preview before upload

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      imageQuality: 85,
    );

    if (picked == null) return;

    final file = File(picked.path);

    // Show instant preview
    setState(() => _pickedFile = file);

    try {
      // Convert image to base64
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      // Get current profile
      final asyncProfile = ref.read(profileProvider);

      if (asyncProfile is! AsyncData<UserProfileModel>) return;

      final currentProfile = asyncProfile.value;
      if (currentProfile == null) return;

      // Create updated profile model
      final updatedProfile = currentProfile.copyWith(
        user: currentProfile.user?.copyWith(
          profilePictureBase64: base64Image,
        ),
      );

      // Update provider (this will update backend also)
      await ref.read(profileProvider.notifier).updateProfile(updatedProfile);

      debugPrint("✅ Profile picture updated successfully");
    } catch (e) {
      debugPrint("❌ Failed to update profile picture: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.avatarRadius;
    final asyncProfile = ref.watch(profileProvider);

    final user = asyncProfile is AsyncData<UserProfileModel>
        ? asyncProfile.value.user
        : null;

    // Resolve image: local pick → provider base64/url → null (initials)
    ImageProvider? imageProvider;
    if (_pickedFile != null) {
      imageProvider = FileImage(_pickedFile!);
    } else {
      imageProvider = ProfilePictureHelper.getImageProvider(
        user?.profilePictureBase64,
      );
    }

    final initials = ProfilePictureHelper.getInitials(
      '${user?.firstName ?? ''} ${user?.lastName ?? ''}',
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            // ── Avatar ─────────────────────────────────────
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: r,
                backgroundColor: Colors.white,
                backgroundImage: imageProvider,
                child: imageProvider == null
                    ? Text(
                        initials,
                        style: TextStyle(
                          fontSize: r * 0.45,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF199A8E),
                        ),
                      )
                    : null,
              ),
            ),

            // ── Camera badge ────────────────────────────────
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                padding: EdgeInsets.all(r * 0.18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF199A8E), Color(0xFF32C6B3)],
                  ),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 2.5),
                ),
                child: Icon(
                  Icons.camera_alt_rounded,
                  size: r * 0.28,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: r * 0.5),
      ],
    );
  }
}
