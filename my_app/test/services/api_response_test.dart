import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:my_app/services/api_response.dart';

void main() {
  group('ApiResponse', () {
    test('unwraps direct and nested data response formats', () {
      expect(
        ApiResponse.data(<String, dynamic>{
          'data': [1, 2],
        }),
        [1, 2],
      );
      expect(
        ApiResponse.data({
          'success': true,
          'data': {
            'data': {'id': 7},
          },
        }),
        {'id': 7},
      );
      expect(ApiResponse.data([1, 2]), [1, 2]);
    });

    test('uses the HTTP status rather than requiring a success JSON field', () {
      expect(
        ApiResponse.isSuccessful(http.Response('{"message":"Saved"}', 201)),
        isTrue,
      );
      expect(ApiResponse.isSuccessful(http.Response('', 204)), isTrue);
      expect(ApiResponse.isSuccessful(http.Response('{}', 422)), isFalse);
    });

    test('extracts Laravel validation errors and handles non-JSON errors', () {
      final validationResponse = http.Response(
        '{"message":"Invalid data","errors":{"ProductName":["Name is required"]}}',
        422,
      );
      expect(ApiResponse.errorMessage(validationResponse), 'Invalid data');

      expect(
        ApiResponse.errorMessage(http.Response('<html>error</html>', 500)),
        'Request failed (500)',
      );
    });
  });
}
