class ContactFormModel {
  final int? id; // only for response
  final String form; // REQUIRED by backend
  final String firstName;
  final String lastName;
  final String email;
  final String phone;
  final String subject;
  final String message;
  final String contactSource;
  final bool subscribeToNewsletter;
  final DateTime submittedAt;

  ContactFormModel({
    this.id,
    this.form = "MHealthCoachContactForm",
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phone,
    required this.subject,
    required this.message,
    this.contactSource = "Health Coach App",
    this.subscribeToNewsletter = false,
    DateTime? submittedAt,
  }) : submittedAt = submittedAt ?? DateTime.now();

  /// 🚀 REQUEST JSON (NO id)
  Map<String, dynamic> toJson() {
    return {
      "form": form,
      "firstName": firstName,
      "lastName": lastName,
      "email": email,
      "phone": phone,
      "subject": subject,
      "message": message,
      "contactSource": contactSource,
      "subscribeToNewsletter": subscribeToNewsletter,
      "submittedAt": submittedAt.toIso8601String(),
    };
  }

  /// 📥 RESPONSE JSON (id allowed)
  factory ContactFormModel.fromJson(Map<String, dynamic> json) {
    return ContactFormModel(
      id: json["id"],
      form: json["form"] ?? "MHealthCoachContactForm",
      firstName: json["firstName"],
      lastName: json["lastName"] ?? "",
      email: json["email"],
      phone: json["phone"] ?? "",
      subject: json["subject"],
      message: json["message"],
      contactSource: json["contactSource"] ?? "Health Coach App",
      subscribeToNewsletter: json["subscribeToNewsletter"] ?? false,
      submittedAt: DateTime.parse(json["submittedAt"]),
    );
  }
}
