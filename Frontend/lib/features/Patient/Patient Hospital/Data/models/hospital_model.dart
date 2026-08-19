class HospitalModel {
  final String hospitalId;
  final String name;
  final String address;
  final String city;
  final String phone;
  final String email;
  final String? logoUrl; // زي ما هو عندك
  final String? description; // زي ما هو عندك
  final String? locationUrl; // 👈 الإضافة الجديدة بتاعة الخريطة

  HospitalModel({
    required this.hospitalId,
    required this.name,
    required this.address,
    required this.city,
    required this.phone,
    required this.email,
    this.logoUrl,
    this.description,
    this.locationUrl, // 👈 طلبناه هنا
  });

  factory HospitalModel.fromJson(Map<String, dynamic> json) {
    return HospitalModel(
      hospitalId: json['hospital_id'] ?? '',
      name: json['name'] ?? '',
      address: json['address'] ?? 'Address not available',
      city: json['city'] ?? 'Not specified',
      phone: json['phone'] ?? 'No phone',
      email: json['email'] ?? '',
      // Logo
      logoUrl: json['image'] == 'No image' ? null : json['image'], 
      // Description
      description: json['description'] == 'No description' ? null : json['description'],
      // 👈 Location URL (بنفس الطريقة بتاعتك بالظبط)
      locationUrl: json['location_url'] == 'No url' ? null : json['location_url'],
    );
  }
}