import 'package:flutter/material.dart' hide Banner;
import '../data/api_service.dart';
import '../models/product.dart';
import '../models/banner.dart';
import '../utils/app_constants.dart';

class ProductProvider with ChangeNotifier {
  List<Product> _products = [];
  List<Product> _featuredProducts = [];
  List<Banner> _banners = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;
  int _total = 0;

  List<Product> get products => _products;
  List<Product> get featuredProducts => _featuredProducts;
  List<Banner> get banners => _banners;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;
  int get total => _total;

  Future<void> fetchHomeData() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(AppConstants.home);

      if (response.success && response.data != null) {
        if (response.data['banners'] != null) {
          _banners = (response.data['banners'] as List)
              .map((item) => Banner.fromJson(item))
              .toList();
        }
        
        if (response.data['featured_products'] != null) {
          _featuredProducts = (response.data['featured_products'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }
        
        if (response.data['new_arrivals'] != null) {
          _products = (response.data['new_arrivals'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }

        if (_products.isEmpty && response.data['featured_products'] != null) {
          _products = (response.data['featured_products'] as List)
              .map((item) => Product.fromJson(item))
              .toList();
        }
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchProducts({
    int? categoryId, 
    int? subcategoryId, 
    String? search,
    bool refresh = false,
  }) async {
    if (refresh) {
      _currentPage = 1;
      _products = [];
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      List<String> queryParams = [];
      queryParams.add('page=$_currentPage');
      
      if (categoryId != null) queryParams.add('category_id=$categoryId');
      if (subcategoryId != null) queryParams.add('subcategory_id=$subcategoryId');
      if (search != null && search.isNotEmpty) queryParams.add('search=$search');

      final query = queryParams.isNotEmpty ? '?${queryParams.join('&')}' : '';
      final response = await ApiService.get('${AppConstants.products}$query');

      if (response.success && response.data != null) {
        final List dataList = response.data['data'] ?? [];
        final newProducts = dataList.map((item) => Product.fromJson(item)).toList();
        
        if (refresh) {
          _products = newProducts;
        } else {
          _products.addAll(newProducts);
        }
        
        _currentPage = response.data['current_page'] ?? 1;
        _lastPage = response.data['last_page'] ?? 1;
        _total = response.data['total'] ?? 0;
      } else {
        _error = response.message;
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMore({int? categoryId, int? subcategoryId, String? search}) async {
    if (!hasMore || _isLoading) return;
    _currentPage++;
    await fetchProducts(
      categoryId: categoryId, 
      subcategoryId: subcategoryId, 
      search: search,
    );
  }

  Future<Product?> fetchProductById(int id) async {
    try {
      final response = await ApiService.get('${AppConstants.products}/$id');

      if (response.success && response.data != null) {
        return Product.fromJson(response.data['product']);
      }
    } catch (e) {
      debugPrint('Error fetching product: $e');
    }
    return null;
  }

  Future<void> fetchFeaturedProducts() async {
    try {
      final response = await ApiService.get(AppConstants.featuredProducts);

      if (response.success && response.data != null) {
        _featuredProducts = (response.data as List)
            .map((item) => Product.fromJson(item))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching featured products: $e');
    }
  }

  Future<void> fetchBanners() async {
    try {
      final response = await ApiService.get(AppConstants.banners);

      if (response.success && response.data != null) {
        _banners = (response.data as List)
            .map((item) => Banner.fromJson(item))
            .toList();
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error fetching banners: $e');
    }
  }

  void clearProducts() {
    _products = [];
    _currentPage = 1;
    _lastPage = 1;
    _total = 0;
    notifyListeners();
  }
}
