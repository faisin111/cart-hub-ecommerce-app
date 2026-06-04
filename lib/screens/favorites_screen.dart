import 'package:cart_hub/providers/favorites_provider.dart';
import 'package:cart_hub/providers/product_provider.dart';
import 'package:cart_hub/screens/product_detail_screen.dart';
import 'package:cart_hub/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favoriteIds = ref.watch(favoritesProvider);
    final asyncProducts = ref.watch(productProvider);

    return asyncProducts.when(
      data: (items) {
        final favoriteProducts = items
            .where((product) => favoriteIds.contains(product.id))
            .toList();

        if (favoriteProducts.isEmpty) {
          return const _FavoritesEmptyState();
        }

        return LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;
            return GridView.builder(
              padding: EdgeInsets.fromLTRB(
                _horizontalPadding(width),
                16,
                _horizontalPadding(width),
                24,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: _calculateFavCrossAxisCount(width),
                childAspectRatio: _calculateFavAspectRatio(width),
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),
              itemCount: favoriteProducts.length,
              itemBuilder: (context, index) {
                final product = favoriteProducts[index];
                return ProductCard(
                  product: product,
                  isFavorite: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailScreen(product: product),
                    ),
                  ),
                  onFavoriteToggle: () {
                    ref.read(favoritesProvider.notifier).toggle(product.id);
                  },
                );
              },
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, st) => Center(child: Text('Error: $e')),
    );
  }
}

class _FavoritesEmptyState extends StatelessWidget {
  const _FavoritesEmptyState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.favorite_border_rounded,
                size: 58,
                color: colorScheme.primary,
              ),
              const SizedBox(height: 16),
              Text(
                'No favorites yet',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Tap the heart on a product to save it here.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

int _calculateFavCrossAxisCount(double width) {
  if (width >= 1280) return 5;
  if (width >= 980) return 4;
  if (width >= 680) return 3;
  if (width >= 430) return 2;
  return 1;
}

double _calculateFavAspectRatio(double width) {
  if (width >= 1280) return 0.72;
  if (width >= 980) return 0.7;
  if (width >= 680) return 0.68;
  if (width >= 430) return 0.64;
  return 0.86;
}

double _horizontalPadding(double width) {
  if (width >= 1280) return 32;
  if (width >= 680) return 24;
  return 16;
}
