class DonorModel {
  final String name;
  final String contact;
  final String email;
  final int total;
  final int due;

  DonorModel({
    required this.name,
    required this.contact,
    required this.email,
    required this.total,
    required this.due,
  });

  factory DonorModel.fromJson(Map<String, dynamic> json) {
    final personal = json['personalDetails'] ?? {};
    final payment = json['paymentDetails'] ?? {};

    /// 🔥 SAFE PARSE
    int totalAmount =
        int.tryParse(payment['totalInstallmentsAmount']?.toString() ?? '') ?? 0;

    return DonorModel(
      name: "${personal['firstName'] ?? ''} ${personal['lastName'] ?? ''}"
          .trim(),
      contact: personal['mobileNumber'] ?? '',
      email: personal['email'] ?? '',

      /// ✅ TOTAL from paymentDetails
      total: totalAmount,

      /// ❗ Due logic (for now same as total OR customize later)
      due: totalAmount,
    );
  }
}
