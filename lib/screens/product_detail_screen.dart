import 'package:cart_hub/models/product.dart';
import 'package:cart_hub/providers/favorites_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductDetailScreen extends ConsumerWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFavorite = ref.watch(favoritesProvider).contains(product.id);
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          product.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border_rounded,
              color: isFavorite ? Colors.redAccent : null,
            ),
            onPressed: () {
              ref.read(favoritesProvider.notifier).toggle(product.id);
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 800;
          final image = Hero(
            tag: 'product_image_${product.id}',
            child: Container(
              width: double.infinity,
              constraints: BoxConstraints(
                minHeight: isWide ? 460 : 320,
                maxHeight: isWide ? 560 : 380,
              ),
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.35,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              padding: const EdgeInsets.all(28),
              child: Image.network(
                product.image,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Icon(
                    Icons.image_not_supported_outlined,
                    color: colorScheme.onSurfaceVariant,
                    size: 48,
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;
                  return const Center(child: CircularProgressIndicator());
                },
              ),
            ),
          );
          final details = _ProductDetailsContent(
            product: product,
            isFavorite: isFavorite,
          );

          if (isWide) {
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1160),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: image),
                      const SizedBox(width: 28),
                      Expanded(
                        flex: 4,
                        child: SingleChildScrollView(child: details),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [image, const SizedBox(height: 16), details],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ProductDetailsContent extends ConsumerWidget {
  final Product product;
  final bool isFavorite;

  const _ProductDetailsContent({
    required this.product,
    required this.isFavorite,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Chip(
              avatar: const Icon(Icons.category_outlined, size: 18),
              label: Text(product.category),
            ),
            Chip(
              avatar: Icon(
                Icons.star_rounded,
                size: 18,
                color: colorScheme.secondary,
              ),
              label: Text(
                '${product.rating.toStringAsFixed(1)} (${product.ratingCount})',
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w900,
            height: 1.12,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: theme.textTheme.headlineMedium?.copyWith(
            color: colorScheme.primary,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colorScheme.onSurfaceVariant,
            height: 1.55,
          ),
        ),
        const SizedBox(height: 26),
        LayoutBuilder(
          builder: (context, constraints) {
            final stackButtons = constraints.maxWidth < 420;
            final cartButton = ElevatedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.shopping_cart_outlined),
              label: const Text('Add to Cart'),
            );
            final favoriteButton = OutlinedButton.icon(
              onPressed: () {
                ref.read(favoritesProvider.notifier).toggle(product.id);
              },
              icon: Icon(
                isFavorite ? Icons.favorite : Icons.favorite_border_rounded,
                color: isFavorite ? Colors.redAccent : null,
              ),
              label: Text(isFavorite ? 'Saved' : 'Favorite'),
            );

            if (stackButtons) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  cartButton,
                  const SizedBox(height: 10),
                  favoriteButton,
                ],
              );
            }

            return Row(
              children: [
                Expanded(child: cartButton),
                const SizedBox(width: 12),
                Expanded(child: favoriteButton),
              ],
            );
          },
        ),
      ],
    );
  }
}
