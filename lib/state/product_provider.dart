

import 'package:flutter/foundation.dart';
import '../api/fakestore_api.dart';
import '../models/product.dart';

// Represents the tabs in our app
enum ProductTab { all, electronics, clothing }

// Data state for a single tab
class TabState {
  final List<Product> products;
  final bool isLoading;
  final String? error;

  const TabState({
    this.products = const [],
    this.isLoading = false,
    this.error,
  });

  TabState copyWith({
    List<Product>? products,
    bool? isLoading,
    String? error,
  }) {
    return TabState(
      products: products ?? this.products,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

class ProductProvider extends ChangeNotifier {
  // Map: tab → its current state
  final Map<ProductTab, TabState> _tabStates = {
    ProductTab.all: const TabState(),
    ProductTab.electronics: const TabState(),
    ProductTab.clothing: const TabState(),
  };

  TabState stateFor(ProductTab tab) => _tabStates[tab]!;

  // Fetches products for a tab if not already loaded.
  Future<void> loadTab(ProductTab tab, {bool forceRefresh = false}) async {
    final current = _tabStates[tab]!;

    // Already has data and no refresh requested → skip
    if (current.products.isNotEmpty && !forceRefresh) return;

    // Mark as loading
    _tabStates[tab] = current.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      List<Product> products;
      switch (tab) {
        case ProductTab.all:
          products = await FakeStoreApi.getAllProducts(limit: 20);
        case ProductTab.electronics:
          products = await FakeStoreApi.getProductsByCategory('electronics');
        case ProductTab.clothing:
          // Combine men's and women's clothing
          final mens =
              await FakeStoreApi.getProductsByCategory("men's clothing");
          final womens =
              await FakeStoreApi.getProductsByCategory("women's clothing");
          products = [...mens, ...womens];
      }

      _tabStates[tab] = TabState(products: products);
    } catch (e) {
      _tabStates[tab] = TabState(error: e.toString());
    }

    notifyListeners();
  }

  // Refresh all tabs (for global pull-to-refresh)
  Future<void> refreshAll(ProductTab currentTab) async {
    await loadTab(currentTab, forceRefresh: true);
  }
}
