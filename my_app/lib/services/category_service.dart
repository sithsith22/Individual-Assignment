import 'package:image_picker/image_picker.dart';
import 'package:my_app/config/app_url.dart';
import 'package:my_app/models/category_model.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/services/api_response.dart';

class CategoryService {
  final Uri url = Uri.parse('${AppUrl.baseUrl}api/categories');
  static const _headers = {'Accept': 'application/json'};

  Uri _categoryUrl(String id) {
    return url.replace(pathSegments: [...url.pathSegments, id]);
  }

  void _throwIfUnsuccessful(http.Response response) {
    if (!ApiResponse.isSuccessful(response)) {
      throw Exception(ApiResponse.errorMessage(response));
    }
  }

  Future<bool> addCategory(String name, String? desc, XFile? image) async {
    final request = http.MultipartRequest('POST', url)
      ..headers.addAll(_headers)
      ..fields['category_name'] = name.trim()
      ..fields['description'] = desc?.trim() ?? '';

    if (image != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );
    }

    final response = await http.Response.fromStream(await request.send());
    _throwIfUnsuccessful(response);
    return true;
  }

  Stream<List<CategoryModel>> getCategories() async* {
    final response = await http.get(url, headers: _headers);
    _throwIfUnsuccessful(response);
    final items = ApiResponse.data(ApiResponse.decode(response));
    if (items is! List) {
      throw const FormatException('Category response must contain a list');
    }
    yield items
        .map(
          (item) =>
              CategoryModel.fromjson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<CategoryModel> getCategoryById(String id) async {
    final response = await http.get(_categoryUrl(id), headers: _headers);
    _throwIfUnsuccessful(response);
    final item = ApiResponse.data(ApiResponse.decode(response));
    if (item is! Map) {
      throw const FormatException('Category response must contain an object');
    }
    return CategoryModel.fromjson(Map<String, dynamic>.from(item));
  }

  Future<bool> updateCategory(
    String id,
    String name,
    String? desc,
    XFile? image,
  ) async {
    final request = http.MultipartRequest('POST', _categoryUrl(id))
      ..headers.addAll(_headers)
      ..fields['_method'] = 'PUT'
      ..fields['category_name'] = name.trim()
      ..fields['description'] = desc?.trim() ?? '';

    if (image != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          await image.readAsBytes(),
          filename: image.name,
        ),
      );
    }

    final response = await http.Response.fromStream(await request.send());
    _throwIfUnsuccessful(response);
    return true;
  }

  Future<bool> deleteCategory(String id) async {
    final response = await http.delete(_categoryUrl(id), headers: _headers);
    _throwIfUnsuccessful(response);
    return true;
  }
}
