import 'package:cart_hub/providers/favorites_provider.dart';
import 'package:cart_hub/providers/product_provider.dart';
import 'package:cart_hub/screens/product_detail_screen.dart';
import 'package:cart_hub/widgets/product_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductListScreen extends ConsumerWidget {
  final String? searchQuery;

  const ProductListScreen({super.key, this.searchQuery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncProducts = ref.watch(productProvider);
    final favorites = ref.watch(favoritesProvider);
    final query = (searchQuery ?? '').toLowerCase();

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(productProvider);
      },
      child: asyncProducts.when(
        data: (items) {
          final filtered = items
              .where(
                (p) =>
                    p.title.toLowerCase().contains(query) ||
                    p.category.toLowerCase().contains(query),
              )
              .toList();

          if (filtered.isEmpty) {
            return const _EmptyState(
              icon: Icons.search_off_rounded,
              title: 'No products found',
              subtitle: 'Try a different title or category.',
            );
          }

          return LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  _horizontalPadding(width),
                  16,
                  _horizontalPadding(width),
                  24,
                ),
                itemCount: filtered.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: _calculateCrossAxisCount(width),
                  childAspectRatio: _calculateChildAspectRatio(width),
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                ),
                itemBuilder: (context, index) {
                  final product = filtered[index];
                  final isFavorite = favorites.contains(product.id);
                  return ProductCard(
                    product: product,
                    isFavorite: isFavorite,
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
        loading: () => const _LoadingGrid(),
        error: (e, st) => _EmptyState(
          icon: Icons.cloud_off_rounded,
          title: 'Could not load products',
          subtitle: '$e',
        ),
      ),
    );
  }
}

class _LoadingGrid extends StatelessWidget {
  const _LoadingGrid();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            _horizontalPadding(width),
            16,
            _horizontalPadding(width),
            24,
          ),
          itemCount: _calculateCrossAxisCount(width) * 2,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: _calculateCrossAxisCount(width),
            childAspectRatio: _calculateChildAspectRatio(width),
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
          ),
          itemBuilder: (context, index) {
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const LinearProgressIndicator(minHeight: 6),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _EmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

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
              Icon(icon, size: 54, color: colorScheme.primary),
              const SizedBox(height: 16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                subtitle,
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

int _calculateCrossAxisCount(double width) {
  if (width >= 1280) return 5;
  if (width >= 980) return 4;
  if (width >= 680) return 3;
  if (width >= 430) return 2;
  return 1;
}

double _calculateChildAspectRatio(double width) {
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
