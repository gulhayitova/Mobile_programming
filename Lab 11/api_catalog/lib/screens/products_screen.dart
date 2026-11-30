import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/products_cubit.dart';
import '../widgets/product_tile.dart';
import 'search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SearchScreen()),
            ),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(message, textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.read<ProductsCubit>().load(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            ),
          ProductsLoaded loaded => _ProductList(loaded),
        },
      ),
    );
  }
}

class _ProductList extends StatelessWidget {
  const _ProductList(this.state);

  final ProductsLoaded state;

  @override
  Widget build(BuildContext context) {
    final products = state.products;
    return RefreshIndicator(
      onRefresh: () => context.read<ProductsCubit>().refresh(),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: products.length + (state.hasMore ? 1 : 0),
        itemBuilder: (context, i) {
          if (i < products.length) return ProductTile(products[i]);
          return Padding(
            padding: const EdgeInsets.all(12),
            child: Center(
              child: state.loadingMore
                  ? const CircularProgressIndicator()
                  : TextButton(
                      onPressed: () => context.read<ProductsCubit>().loadMore(),
                      child: Text('Load more (${products.length} of ${state.total})'),
                    ),
            ),
          );
        },
      ),
    );
  }
}
