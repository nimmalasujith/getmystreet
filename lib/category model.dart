class CategoryModel {
  final String categoryId;
  final String name;
  final String image;

  CategoryModel({
    required this.categoryId,
    required this.name,
    required this.image,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json, String id) {
    return CategoryModel(
      categoryId: id,
      name: json['name'] ?? '',
      image: json['image'] ?? '',
    );
  }
}