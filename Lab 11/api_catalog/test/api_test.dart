import 'package:api_catalog/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/testing.dart';

import 'helpers.dart';

void main() {
  test('getProducts returns one product from a mocked page', () async {
    final api = ProductApi(client: okClient());

    final result = await api.getProducts();

    expect(result.products.length, 1);
    expect(result.total, 1);
  });

  test('getProduct throws ApiException on 404', () async {
    final client = MockClient((_) async => jsonResponse('{"message":"not found"}', 404));
    final api = ProductApi(client: client);

    await expectLater(api.getProduct(0), throwsA(isA<ApiException>()));
  });
}
