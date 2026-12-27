class ProductModel {
  final String id;
  final String name;
  final String? description;
  final String categoryId;
  final String categoryName;
  final String? barcode;
  final String? expireDate;
  final int quantity;
  final double unitPriceIn;
  final double unitPriceOut;
  final String? image;

  const ProductModel({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.categoryName,
    required this.quantity,
    required this.unitPriceIn,
    required this.unitPriceOut,
    this.description,
    this.barcode,
    this.expireDate,
    this.image,
  });

  factory ProductModel.fromJson(Map<String, dynamic> data) {
    final id = data['ProductID'] ?? data['id'];
    if (id == null) {
      throw const FormatException('Product response is missing ProductID');
    }

    final category = data['category'];
    return ProductModel(
      id: id.toString(),
      name: (data['ProductName'] ?? '').toString(),
      description: data['Description']?.toString(),
      categoryId: (data['category_id'] ?? '').toString(),
      categoryName: category is Map
          ? (category['category_name'] ?? '').toString()
          : '',
      barcode: data['Barcode']?.toString(),
      expireDate: data['Expiredate']?.toString(),
      quantity: _asInt(data['Qty'], 'Qty'),
      unitPriceIn: _asDouble(data['UnitPriceIn'], 'UnitPriceIn'),
      unitPriceOut: _asDouble(data['UnitPriceOut'], 'UnitPriceOut'),
      image: data['ProductImage']?.toString(),
    );
  }

  static int _asInt(dynamic value, String field) {
    if (value is int) return value;
    final parsed = int.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException('Product response has an invalid $field');
    }
    return parsed;
  }

  static double _asDouble(dynamic value, String field) {
    if (value is num) return value.toDouble();
    final parsed = double.tryParse(value?.toString() ?? '');
    if (parsed == null) {
      throw FormatException('Product response has an invalid $field');
    }
    return parsed;
  }
}
