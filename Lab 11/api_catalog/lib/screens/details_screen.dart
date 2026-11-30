import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/details_cubit.dart';
import '../data/product_api.dart';
import '../models/product.dart';
import '../models/review.dart';

class DetailsScreen extends StatelessWidget {
  const DetailsScreen({super.key, required this.productId});

  final int productId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => DetailsCubit(c.read<ProductApi>())..load(productId),
      child: Scaffold(
        appBar: AppBar(title: const Text('Details')),
        body: BlocBuilder<DetailsCubit, DetailsState>(
          builder: (context, state) => switch (state) {
            DetailsLoading() => const Center(child: CircularProgressIndicator()),
            DetailsError(:final message) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<DetailsCubit>().load(productId),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            DetailsLoaded(:final product) => _DetailsBody(product),
          },
        ),
      ),
    );
  }
}

class _DetailsBody extends StatelessWidget {
  const _DetailsBody(this.product);

  final Product product;

  @override
  Widget build(BuildContext context) {
    final d = product.dimensions;
    final textTheme = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (product.images.isNotEmpty)
          SizedBox(
            height: 220,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final url in product.images)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Image.network(
                      url,
                      width: 220,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          const SizedBox(width: 220, child: Icon(Icons.broken_image)),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        Text(product.title, style: textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          '\$${product.price.toStringAsFixed(2)} · ★ ${product.rating.toStringAsFixed(1)}',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        Text(product.description),
        const SizedBox(height: 12),
        Text('Dimensions: ${d.width} × ${d.height} × ${d.depth}'),
        const SizedBox(height: 20),
        Text('Reviews (${product.reviews.length})', style: textTheme.titleMedium),
        const SizedBox(height: 8),
        for (final review in product.reviews) _ReviewCard(review),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard(this.review);

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                for (var i = 0; i < 5; i++)
                  Icon(
                    i < review.rating ? Icons.star : Icons.star_border,
                    size: 18,
                    color: Colors.amber,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${review.reviewerName} · ${review.date.toIso8601String().substring(0, 10)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(review.comment),
          ],
        ),
      ),
    );
  }
}
