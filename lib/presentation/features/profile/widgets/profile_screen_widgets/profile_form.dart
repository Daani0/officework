import 'package:flutter/material.dart';
import '../../models/user_profile_model.dart';

class ProfileForm extends StatefulWidget {
  final FocusNode nameFocusNode;
  final UserProfileModel user;

  const ProfileForm({
    super.key,
    required this.nameFocusNode,
    required this.user,
  });

  @override
  ProfileFormState createState() => ProfileFormState();
}

class ProfileFormState extends State<ProfileForm> {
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

  @override
  void initState() {
    super.initState();

    final doctorUser = widget.user.user;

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
    experienceController = TextEditingController(
        text: widget.user.experienceYears?.toString() ?? '');
    qualificationController =
        TextEditingController(text: widget.user.qualification ?? '');
    registrationNumberController =
        TextEditingController(text: widget.user.registrationNumber ?? '');
    registrationCouncilController =
        TextEditingController(text: widget.user.registrationCouncil ?? '');
    consultationFeeController = TextEditingController(
        text: widget.user.consultationFee?.toString() ?? '');
    aboutController = TextEditingController(text: widget.user.about ?? '');
  }

  @override
  void didUpdateWidget(covariant ProfileForm oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.user != oldWidget.user) {
      final doctorUser = widget.user.user;

      firstNameController.text = doctorUser?.firstName ?? '';
      lastNameController.text = doctorUser?.lastName ?? '';
      genderController.text = doctorUser?.gender ?? '';
      mobileController.text = doctorUser?.mobile ?? '';
      addressController.text = doctorUser?.address ?? '';
      ageController.text = doctorUser?.age ?? '';
      dobController.text = doctorUser?.dob ?? '';

      experienceController.text = widget.user.experienceYears?.toString() ?? '';
      qualificationController.text = widget.user.qualification ?? '';
      registrationNumberController.text = widget.user.registrationNumber ?? '';
      registrationCouncilController.text =
          widget.user.registrationCouncil ?? '';
      consultationFeeController.text =
          widget.user.consultationFee?.toString() ?? '';
      aboutController.text = widget.user.about ?? '';
    }
  }

  @override
  void dispose() {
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

  OutlineInputBorder _border({Color color = const Color(0xff199A8E)}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: color, width: 1.4),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Personal Information',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
          _buildTextField(
            controller: firstNameController,
            label: 'First Name',
            hint: 'Enter your first name',
            focusNode: widget.nameFocusNode,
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
          const SizedBox(height: 24),
          const Text(
            'Healthcare Professional Profile',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 18),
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
          const SizedBox(height: 80), // <-- Extra space at the end
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    int maxLines = 1,
    FocusNode? focusNode,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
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
}
