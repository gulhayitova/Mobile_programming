import 'package:api_catalog/bloc/search_bloc.dart';
import 'package:api_catalog/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  blocTest<SearchBloc, SearchState>(
    'SearchSubmitted("phone") gives Loading then Results',
    build: () => SearchBloc(ProductApi(client: okClient())),
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [isA<SearchLoading>(), isA<SearchResults>()],
  );

  blocTest<SearchBloc, SearchState>(
    'SearchSubmitted(" ") gives only Idle',
    build: () => SearchBloc(ProductApi(client: okClient())),
    act: (bloc) => bloc.add(const SearchSubmitted(' ')),
    expect: () => [isA<SearchIdle>()],
  );
}
