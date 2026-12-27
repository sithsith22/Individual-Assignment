class CategoryModel {
  //fields
  final String id;
  final String categoryName;
  final String? description;
  final String? image;

  //constructor
  CategoryModel({
    required this.id,
    required this.categoryName,
    this.description,
    this.image,
  });

  //methods
  Map<String, dynamic> toMap() {
    return {
      'category_name': categoryName.trim(),
      'description': description,
      'image': image,
    };
  }

  factory CategoryModel.fromjson(Map<String, dynamic> data) {
    return CategoryModel(
      id: (data['category_id'] ?? data['id'] ?? '').toString(),
      categoryName: (data['category_name'] ?? '').toString(),
      description: data['description']?.toString(),
      image: data['image']?.toString(),
    );
  }
}
