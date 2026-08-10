import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';

class ConnectivityService {
  final Connectivity _connectivity;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  late StreamSubscription _subscription;
  bool _isOnline = true;

  ConnectivityService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _init();
  }

  bool get isOnline => _isOnline;
  Stream<bool> get onConnectivityChanged => _controller.stream;

  void _init() {
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final online = _checkOnline(results);
      if (_isOnline != online) {
        _isOnline = online;
        _controller.add(_isOnline);
      }
    });

    checkConnection();
  }

  Future<bool> checkConnection() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _isOnline = _checkOnline(results);
      _controller.add(_isOnline);
      return _isOnline;
    } catch (e) {
      debugPrint('Connectivity check error: $e');
      _isOnline = true; // Fallback default
      return _isOnline;
    }
  }

  bool _checkOnline(dynamic results) {
    if (results is List<ConnectivityResult>) {
      if (results.isEmpty) return false;
      return !results.contains(ConnectivityResult.none);
    } else if (results is ConnectivityResult) {
      return results != ConnectivityResult.none;
    }
    return true;
  }

  // Method for manual toggle during UI testing / demo mode
  void setSimulatedConnectivity(bool online) {
    if (_isOnline != online) {
      _isOnline = online;
      _controller.add(_isOnline);
    }
  }

  void dispose() {
    _subscription.cancel();
    _controller.close();
  }
}
