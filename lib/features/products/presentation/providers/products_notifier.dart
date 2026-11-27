import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/base/base_usecase.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../auth/presentation/providers/auth_notifier.dart';
import '../../di/products_providers.dart';
import '../../domain/entities/product.dart';
import '../../domain/entities/product_category.dart';
import '../../domain/usecases/get_products_usecase.dart';

class ProductsState extends Equatable {
  const ProductsState({
    this.products = const [],
    this.categories = const [],
    this.selectedCategory,
    this.isLoading = true,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.error,
    this.loadMoreError,
  });

  final List<Product> products;
  final List<ProductCategory> categories;

  /// slug выбранной категории; null - показываем все товары.
  final String? selectedCategory;

  /// Загрузка первой страницы.
  final bool isLoading;

  /// Подгрузка следующей страницы при скролле.
  final bool isLoadingMore;
  final bool hasMore;
  final String? error;
  final String? loadMoreError;

  ProductsState copyWith({
    List<Product>? products,
    List<ProductCategory>? categories,
    String? selectedCategory,
    bool clearCategory = false,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    String? error,
    bool clearError = false,
    String? loadMoreError,
    bool clearLoadMoreError = false,
  }) {
    return ProductsState(
      products: products ?? this.products,
      categories: categories ?? this.categories,
      selectedCategory: clearCategory ? null : (selectedCategory ?? this.selectedCategory),
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      error: clearError ? null : (error ?? this.error),
      loadMoreError: clearLoadMoreError ? null : (loadMoreError ?? this.loadMoreError),
    );
  }

  @override
  List<Object?> get props => [
        products,
        categories,
        selectedCategory,
        isLoading,
        isLoadingMore,
        hasMore,
        error,
        loadMoreError,
      ];
}

final productsProvider =
    NotifierProvider<ProductsNotifier, ProductsState>(ProductsNotifier.new);

class ProductsNotifier extends Notifier<ProductsState> {
  // Счётчики нужны, чтобы отбрасывать устаревшие ответы:
  // например, пользователь быстро переключил категорию.
  int _session = 0;
  int _requestId = 0;

  @override
  ProductsState build() {
    _session++;
    _requestId++;
    // Следим за пользователем: после выхода/входа состояние сбрасывается.
    final userId = ref.watch(authProvider.select((s) => s.user?.id));
    if (userId != null) Future.microtask(_init);
    return const ProductsState();
  }

  Future<void> _init() async {
    _loadCategories();
    await _loadFirstPage();
  }

  Future<void> _loadCategories() async {
    final session = _session;
    final result = await ref.read(getCategoriesUseCaseProvider)(const NoParams());
    if (session != _session) return;
    result.fold(
      (failure) {}, // без категорий список всё равно работает
      (categories) {
        state = state.copyWith(categories: categories);
      },
    );
  }

  Future<void> _loadFirstPage({bool silent = false}) async {
    final requestId = ++_requestId;
    state = silent
        ? state.copyWith(isLoadingMore: false, clearLoadMoreError: true)
        : state.copyWith(
            products: const [],
            isLoading: true,
            isLoadingMore: false,
            hasMore: true,
            clearError: true,
            clearLoadMoreError: true,
          );

    final result = await ref.read(getProductsUseCaseProvider)(
      GetProductsParams(
        limit: ApiConstants.pageSize,
        skip: 0,
        category: state.selectedCategory,
      ),
    );
    if (requestId != _requestId) return;

    result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
      },
      (page) {
        state = state.copyWith(
          products: page.products,
          isLoading: false,
          hasMore: page.hasMore,
          clearError: true,
        );
      },
    );
  }

  /// Подгрузка следующей страницы (вызывается при прокрутке вниз).
  /// Уже загруженные товары остаются в списке.
  Future<void> loadMore({bool retry = false}) async {
    if (state.isLoading || state.isLoadingMore || !state.hasMore) return;
    if (!retry && state.loadMoreError != null) return;

    final requestId = _requestId;
    state = state.copyWith(isLoadingMore: true, clearLoadMoreError: true);

    final result = await ref.read(getProductsUseCaseProvider)(
      GetProductsParams(
        limit: ApiConstants.pageSize,
        skip: state.products.length,
        category: state.selectedCategory,
      ),
    );
    if (requestId != _requestId) return;

    result.fold(
      (failure) {
        state = state.copyWith(isLoadingMore: false, loadMoreError: failure.message);
      },
      (page) {
        state = state.copyWith(
          products: [...state.products, ...page.products],
          isLoadingMore: false,
          hasMore: page.hasMore,
        );
      },
    );
  }

  /// Фильтр по категории. null - все товары.
  Future<void> selectCategory(String? slug) async {
    if (slug == state.selectedCategory) return;
    state = state.copyWith(selectedCategory: slug, clearCategory: slug == null);
    await _loadFirstPage();
  }

  /// Pull-to-refresh: перезагружает первую страницу, не убирая список с экрана.
  Future<void> refresh() => _loadFirstPage(silent: true);

  /// Повторить после ошибки первой загрузки.
  Future<void> retry() => _loadFirstPage();
}
