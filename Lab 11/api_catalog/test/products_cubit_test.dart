import 'package:api_catalog/cubit/products_cubit.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  blocTest<ProductsCubit, ProductsState>(
    'load: success gives Loading then Loaded',
    build: () => ProductsCubit(ProductApi(client: okClient())),
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsLoaded>()],
  );

  blocTest<ProductsCubit, ProductsState>(
    'load: failure gives Loading then Error',
    build: () => ProductsCubit(ProductApi(client: failingClient())),
    act: (cubit) => cubit.load(),
    expect: () => [isA<ProductsLoading>(), isA<ProductsError>()],
  );
}
