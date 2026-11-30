import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/product_api.dart';
import 'products_state.dart';

export 'products_state.dart';

class ProductsCubit extends Cubit<ProductsState> {
  ProductsCubit(this._api) : super(const ProductsLoading());

  final ProductApi _api;

  /// First load and Retry: shows the spinner.
  Future<void> load() async {
    emit(const ProductsLoading());
    await _fetchFirstPage();
  }

  /// Pull to refresh: keeps the list on screen while the request runs.
  Future<void> refresh() => _fetchFirstPage();

  Future<void> _fetchFirstPage() async {
    try {
      final page = await _api.getProducts();
      if (isClosed) return;
      emit(ProductsLoaded(page.products, total: page.total));
    } on ApiException catch (e) {
      if (!isClosed) emit(ProductsError(e.message));
    }
  }

  /// Next page. A second call while one is running does nothing (loadingMore guard).
  Future<void> loadMore() async {
    final current = state;
    if (current is! ProductsLoaded || !current.hasMore || current.loadingMore) return;

    emit(ProductsLoaded(current.products, total: current.total, loadingMore: true));
    try {
      final page = await _api.getProducts(skip: current.products.length);
      if (isClosed) return;
      emit(ProductsLoaded([...current.products, ...page.products], total: page.total));
    } on ApiException {
      // Keep the list we already have; the user can tap "Load more" again.
      if (!isClosed) emit(ProductsLoaded(current.products, total: current.total));
    }
  }
}
