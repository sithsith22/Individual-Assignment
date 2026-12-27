import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:my_app/config/app_url.dart';
import 'package:my_app/models/product_model.dart';
import 'package:my_app/services/api_response.dart';

class ProductService {
  final Uri url = Uri.parse('${AppUrl.baseUrl}api/products');
  static const _headers = {'Accept': 'application/json'};

  Uri _productUrl(String id) {
    return url.replace(pathSegments: [...url.pathSegments, id]);
  }

  void _throwIfUnsuccessful(http.Response response) {
    if (!ApiResponse.isSuccessful(response)) {
      throw Exception(ApiResponse.errorMessage(response));
    }
  }

  ProductModel _productFromResponse(http.Response response) {
    _throwIfUnsuccessful(response);
    final product = ApiResponse.data(ApiResponse.decode(response));
    if (product is! Map) {
      throw const FormatException('Product response must contain an object');
    }
    return ProductModel.fromJson(Map<String, dynamic>.from(product));
  }

  Future<List<ProductModel>> getProducts() async {
    final response = await http.get(url, headers: _headers);
    _throwIfUnsuccessful(response);
    final products = ApiResponse.data(ApiResponse.decode(response));
    if (products is! List) {
      throw const FormatException('Product response must contain a list');
    }
    return products
        .map(
          (product) =>
              ProductModel.fromJson(Map<String, dynamic>.from(product as Map)),
        )
        .toList();
  }

  Future<ProductModel> getProductById(String id) async {
    final response = await http.get(_productUrl(id), headers: _headers);
    return _productFromResponse(response);
  }

  Future<bool> createProduct({
    required String name,
    required String categoryId,
    required String quantity,
    required String unitPriceIn,
    required String unitPriceOut,
    String? description,
    String? barcode,
    String? expireDate,
    XFile? image,
  }) async {
    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(_headers)
      ..fields['ProductName'] = name.trim()
      ..fields['category_id'] = categoryId
      ..fields['Qty'] = quantity
      ..fields['UnitPriceIn'] = unitPriceIn
      ..fields['UnitPriceOut'] = unitPriceOut;
    _addOptionalFields(request, description, barcode, expireDate);
    await _addImage(request, image);

    final response = await http.Response.fromStream(await request.send());
    _throwIfUnsuccessful(response);
    return true;
  }

  Future<bool> updateProduct({
    required String id,
    required String name,
    required String categoryId,
    required String quantity,
    required String unitPriceIn,
    required String unitPriceOut,
    String? description,
    String? barcode,
    String? expireDate,
    XFile? image,
  }) async {
    final request = http.MultipartRequest('POST', _productUrl(id))
      ..headers.addAll(_headers)
      ..fields['_method'] = 'PUT'
      ..fields['ProductName'] = name.trim()
      ..fields['category_id'] = categoryId
      ..fields['Qty'] = quantity
      ..fields['UnitPriceIn'] = unitPriceIn
      ..fields['UnitPriceOut'] = unitPriceOut;
    _addOptionalFields(request, description, barcode, expireDate);
    await _addImage(request, image);

    final response = await http.Response.fromStream(await request.send());
    _throwIfUnsuccessful(response);
    return true;
  }

  void _addOptionalFields(
    http.MultipartRequest request,
    String? description,
    String? barcode,
    String? expireDate,
  ) {
    request.fields['Description'] = description?.trim() ?? '';
    request.fields['Barcode'] = barcode?.trim() ?? '';
    if (expireDate != null && expireDate.trim().isNotEmpty) {
      request.fields['Expiredate'] = expireDate.trim();
    }
  }

  Future<void> _addImage(http.MultipartRequest request, XFile? image) async {
    if (image == null) return;
    request.files.add(
      http.MultipartFile.fromBytes(
        'ProductImage',
        await image.readAsBytes(),
        filename: image.name,
      ),
    );
  }

  Future<bool> deleteProduct(String id) async {
    final response = await http.delete(_productUrl(id), headers: _headers);
    _throwIfUnsuccessful(response);
    return true;
  }
}
