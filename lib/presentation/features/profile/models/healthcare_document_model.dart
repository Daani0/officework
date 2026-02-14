class HealthcareDocumentModel {
  final int id;
  final int userId;
  // final String? clinicName;
  // final String? clinicAddress;
  // final double? clinicFees;
  // final String? clinicContact;
  // final String? registrationNo;
  // final String? registrationCouncil;
  final String? healthcareLicense;
  final String? clinicLicense;
  final String? qualificationDocument;
  final String? idProof;
  final bool isVerified;
  final bool isActive;
  final DateTime createdOn;
  final DateTime? modifiedOn;

  HealthcareDocumentModel({
    required this.id,
    required this.userId,
    // this.clinicName,
    // this.clinicAddress,
    // this.clinicFees,
    // this.clinicContact,
    // this.registrationNo,
    // this.registrationCouncil,
    this.healthcareLicense,
    this.clinicLicense,
    this.qualificationDocument,
    this.idProof,
    required this.isVerified,
    required this.isActive,
    required this.createdOn,
    this.modifiedOn,
  });

  factory HealthcareDocumentModel.fromJson(Map<String, dynamic> json) {
    return HealthcareDocumentModel(
      id: json['id']?.toInt() ?? 0,
      userId: json['userId']?.toInt() ?? 0,
      // clinicName: json['clinicName']?.toString(),
      // clinicAddress: json['clinicAddress']?.toString(),
      // clinicFees: json['clinicFees']?.toDouble(),
      // clinicContact: json['clinicContact']?.toString(),
      // registrationNo: json['registrationNo']?.toString(),
      // registrationCouncil: json['registrationCouncil']?.toString(),
      healthcareLicense: json['healthcareLicense']?.toString(),
      clinicLicense: json['clinicLicense']?.toString(),
      qualificationDocument: json['qualificationDocument']?.toString(),
      idProof: json['idProof']?.toString(),
      isVerified: json['isVerified'] ?? false,
      isActive: json['isActive'] ?? false,
      createdOn: DateTime.parse(json['createdOn']),
      modifiedOn: json['modifiedOn'] != null
          ? DateTime.tryParse(json['modifiedOn'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      // 'clinicName': clinicName,
      // 'clinicAddress': clinicAddress,
      // 'clinicFees': clinicFees,
      // 'clinicContact': clinicContact,
      // 'registrationNo': registrationNo,
      // 'registrationCouncil': registrationCouncil,
      'healthcareLicense': healthcareLicense,
      'clinicLicense': clinicLicense,
      'qualificationDocument': qualificationDocument,
      'idProof': idProof,
      'isVerified': isVerified,
      'isActive': isActive,
      'createdOn': createdOn.toIso8601String(),
      'modifiedOn': modifiedOn?.toIso8601String(),
    };
  }

  HealthcareDocumentModel copyWith({
    int? id,
    int? userId,
    String? clinicName,
    String? clinicAddress,
    double? clinicFees,
    String? clinicContact,
    String? registrationNo,
    String? registrationCouncil,
    String? healthcareLicense,
    String? clinicLicense,
    String? qualificationDocument,
    String? idProof,
    bool? isVerified,
    bool? isActive,
    DateTime? createdOn,
    DateTime? modifiedOn,
  }) {
    return HealthcareDocumentModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      // clinicName: clinicName ?? this.clinicName,
      // clinicAddress: clinicAddress ?? this.clinicAddress,
      // clinicFees: clinicFees ?? this.clinicFees,
      // clinicContact: clinicContact ?? this.clinicContact,
      // registrationNo: registrationNo ?? this.registrationNo,
      // registrationCouncil: registrationCouncil ?? this.registrationCouncil,
      healthcareLicense: healthcareLicense ?? this.healthcareLicense,
      clinicLicense: clinicLicense ?? this.clinicLicense,
      qualificationDocument:
          qualificationDocument ?? this.qualificationDocument,
      idProof: idProof ?? this.idProof,
      isVerified: isVerified ?? this.isVerified,
      isActive: isActive ?? this.isActive,
      createdOn: createdOn ?? this.createdOn,
      modifiedOn: modifiedOn ?? this.modifiedOn,
    );
  }
}
