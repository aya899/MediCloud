class LabTestTypeModel {
  final int id;
  final String name;
  final String? category;

  LabTestTypeModel({
    required this.id,
    required this.name,
    this.category,
  });

  factory LabTestTypeModel.fromJson(Map<String, dynamic> json) {
    return LabTestTypeModel(
      id: json['id'],
      name: json['name'] ?? '',
      category: json['category'],
    );
  }
}
