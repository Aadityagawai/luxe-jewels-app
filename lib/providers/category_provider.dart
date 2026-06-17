import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/category.dart';
import '../utils/app_constants.dart';

class CategoryProvider with ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;
  String? _error;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCategories() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(AppConstants.categories);

      if (response.success && response.data != null) {
        _categories = (response.data as List)
            .map((item) => Category.fromJson(item))
            .toList();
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

  Category? getCategoryById(int id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (_) {
      return null;
    }
  }

  List<SubCategory> getSubcategories(int categoryId) {
    final category = getCategoryById(categoryId);
    return category?.subcategories ?? [];
  }
}
