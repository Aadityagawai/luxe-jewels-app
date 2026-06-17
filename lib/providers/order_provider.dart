import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/order.dart';
import '../models/product.dart';
import '../utils/app_constants.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  Order? _selectedOrder;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  List<Order> get orders => _orders;
  Order? get selectedOrder => _selectedOrder;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;

  Future<void> fetchMyOrders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _orders = [];
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('${AppConstants.myOrders}?page=$_currentPage');

      if (response.success && response.data != null) {
        final List dataList = response.data['data'] ?? [];
        final newOrders = dataList.map((item) => Order.fromJson(item)).toList();
        
        if (refresh) {
          _orders = newOrders;
        } else {
          _orders.addAll(newOrders);
        }
        
        _currentPage = response.data['current_page'] ?? 1;
        _lastPage = response.data['last_page'] ?? 1;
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

  Future<void> fetchOrderDetail(int orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('${AppConstants.orders}/$orderId');

      if (response.success && response.data != null) {
        _selectedOrder = Order.fromJson(response.data);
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

  Future<Order?> placeOrder({
    required List<Product> items,
    required String shippingAddress,
    required String phone,
    String? notes,
    String paymentMethod = 'cod',
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final orderItems = items.map((item) => {
        'product_id': item.id,
        'quantity': item.quantity,
      }).toList();

      final response = await ApiService.post(AppConstants.orders, {
        'items': orderItems,
        'shipping_address': shippingAddress,
        'phone': phone,
        'payment_method': paymentMethod,
        if (notes != null) 'notes': notes,
      });

      if (response.success && response.data != null) {
        final order = Order.fromJson(response.data);
        _orders.insert(0, order);
        _isLoading = false;
        notifyListeners();
        return order;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return null;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  Future<bool> cancelOrder(int orderId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('${AppConstants.orders}/$orderId/cancel', {});

      if (response.success) {
        final index = _orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          await fetchMyOrders(refresh: true);
        }
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _error = response.message;
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  void clearSelection() {
    _selectedOrder = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
