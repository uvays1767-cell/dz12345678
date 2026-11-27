import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/extensions/context_extensions.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../providers/products_notifier.dart';
import '../widgets/category_chips.dart';
import '../widgets/product_card.dart';
import '../widgets/product_detail_dialog.dart';

class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_loadMoreIfNeeded);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Автопагинация: когда до конца списка осталось мало - грузим следующую страницу.
  void _loadMoreIfNeeded() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 400) {
      ref.read(productsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(productsProvider);
    final notifier = ref.read(productsProvider.notifier);
    final user = ref.watch(authProvider.select((s) => s.user));

    // Ошибка при обновлении, когда список уже на экране.
    ref.listen<String?>(productsProvider.select((s) => s.error), (prev, next) {
      if (next != null && ref.read(productsProvider).products.isNotEmpty) {
        context.showSnack(next);
      }
    });

    // При смене категории возвращаемся к началу списка.
    ref.listen<String?>(productsProvider.select((s) => s.selectedCategory), (_, __) {
      if (_scrollController.hasClients) _scrollController.jumpTo(0);
    });

    // Если загруженные товары не заполняют экран (большой монитор) - догружаем.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadMoreIfNeeded();
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Товары'),
        actions: [
          if (user != null)
            Padding(
              padding: const EdgeInsets.only(right: 4),
              child: Center(
                child: Text(user.firstName, style: context.textTheme.labelLarge),
              ),
            ),
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () => ref.read(authProvider.notifier).logout(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (state.categories.isNotEmpty)
            CategoryChips(
              categories: state.categories,
              selected: state.selectedCategory,
              onSelected: notifier.selectCategory,
            ),
          Expanded(child: _buildBody(state, notifier)),
        ],
      ),
    );
  }

  Widget _buildBody(ProductsState state, ProductsNotifier notifier) {
    if (state.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state.products.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.error ?? 'Товары не найдены',
                textAlign: TextAlign.center,
              ),
              if (state.error != null) ...[
                const SizedBox(height: 12),
                FilledButton(onPressed: notifier.retry, child: const Text('Повторить')),
              ],
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: notifier.refresh,
      child: CustomScrollView(
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.all(12),
            sliver: SliverGrid.builder(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.68,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
              ),
              itemCount: state.products.length,
              itemBuilder: (context, index) {
                final product = state.products[index];
                return ProductCard(
                  key: ValueKey(product.id),
                  product: product,
                  onTap: () => showProductDetailDialog(context, product.id),
                );
              },
            ),
          ),
          SliverToBoxAdapter(child: _buildFooter(state, notifier)),
        ],
      ),
    );
  }

  Widget _buildFooter(ProductsState state, ProductsNotifier notifier) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (state.loadMoreError != null) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          children: [
            Text(state.loadMoreError!),
            TextButton(
              onPressed: () => notifier.loadMore(retry: true),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }
    if (!state.hasMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 24),
        child: Center(child: Text('Это все товары')),
      );
    }
    return const SizedBox(height: 24);
  }
}
