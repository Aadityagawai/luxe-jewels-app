import 'package:flutter/material.dart';
import '../data/api_service.dart';
import '../models/bissi.dart';
import '../utils/app_constants.dart';

class BissiProvider with ChangeNotifier {
  List<Bissi> _bissiList = [];
  List<BissiMember> _myMemberships = [];
  Bissi? _selectedBissi;
  BissiMember? _selectedMembership;
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  int _lastPage = 1;

  List<Bissi> get bissiList => _bissiList;
  List<BissiMember> get myMemberships => _myMemberships;
  Bissi? get selectedBissi => _selectedBissi;
  BissiMember? get selectedMembership => _selectedMembership;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _currentPage < _lastPage;

  List<BissiMember> get pendingMemberships => 
      _myMemberships.where((m) => m.isPending).toList();

  List<BissiMember> get activeMemberships => 
      _myMemberships.where((m) => m.isApproved).toList();

  Future<void> fetchBissiList({bool availableOnly = true, bool refresh = false}) async {
    if (refresh) {
      _currentPage = 1;
      _bissiList = [];
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      String query = '?page=$_currentPage';
      if (availableOnly) query += '&available_only=1';

      final response = await ApiService.get('${AppConstants.bissi}$query');

      if (response.success && response.data != null) {
        final List dataList = response.data['data'] ?? [];
        final newBissis = dataList.map((item) => Bissi.fromJson(item)).toList();
        
        if (refresh) {
          _bissiList = newBissis;
        } else {
          _bissiList.addAll(newBissis);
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

  Future<void> fetchBissiDetail(int id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get('${AppConstants.bissi}/$id');

      if (response.success && response.data != null) {
        _selectedBissi = Bissi.fromJson(response.data['bissi']);
        if (response.data['user_membership'] != null) {
          _selectedMembership = BissiMember.fromJson(response.data['user_membership']);
        } else {
          _selectedMembership = null;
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

  Future<bool> joinBissi(int bissiId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.post('${AppConstants.bissi}/$bissiId/join', {});

      if (response.success) {
        await fetchMyMemberships();
        await fetchBissiDetail(bissiId);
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

  Future<void> fetchMyMemberships() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await ApiService.get(AppConstants.myBissiMemberships);

      if (response.success && response.data != null) {
        _myMemberships = (response.data as List)
            .map((item) => BissiMember.fromJson(item))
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

  Future<List<BissiPayment>> fetchMemberPayments(int membershipId) async {
    try {
      final response = await ApiService.get('${AppConstants.bissi}/my/payments/$membershipId');

      if (response.success && response.data != null) {
        final membership = BissiMember.fromJson(response.data['membership']);
        return membership.payments ?? [];
      }
    } catch (e) {
      debugPrint('Error fetching payments: $e');
    }
    return [];
  }

  void clearSelection() {
    _selectedBissi = null;
    _selectedMembership = null;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}
