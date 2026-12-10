import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';

class ConnectivityService {
  final _connectivity = Connectivity();
  StreamSubscription<List<ConnectivityResult>>? _sub;
  bool _isOffline = false;

  bool get isOffline => _isOffline;

  Future<bool> check() async {
    final results = await _connectivity.checkConnectivity();
    _isOffline = _isReallyOffline(results);
    return _isOffline;
  }

  void listen(void Function(bool isOffline) onChange) {
    _sub?.cancel();
    _sub = _connectivity.onConnectivityChanged.listen((results) {
      final offline = _isReallyOffline(results);
      if (offline != _isOffline) {
        _isOffline = offline;
        onChange(offline);
      }
    });
  }

  bool _isReallyOffline(List<ConnectivityResult> results) {
    return results.isEmpty ||
        results.every((r) => r == ConnectivityResult.none);
  }

  void dispose() {
    _sub?.cancel();
  }
}