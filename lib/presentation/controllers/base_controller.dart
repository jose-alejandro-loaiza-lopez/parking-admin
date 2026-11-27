import 'package:flutter/foundation.dart';

/// Base para controladores con estado de carga y error.
///
/// Centraliza el patrón Observer (`ChangeNotifier`) y evita notificar después
/// de que la pantalla fue destruida.
abstract class BaseController extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _disposed = false;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  @protected
  bool get isDisposed => _disposed;

  @protected
  void beginLoad() {
    _isLoading = true;
    _errorMessage = null;
    notify();
  }

  @protected
  void finishLoad() {
    _isLoading = false;
    notify();
  }

  @protected
  void failLoad(String message) {
    _isLoading = false;
    _errorMessage = message;
    notify();
  }

  @protected
  void notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
