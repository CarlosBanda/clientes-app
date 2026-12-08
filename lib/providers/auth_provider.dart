import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/storage_service.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _user;
  bool _isAuthenticated = false;
  bool _isLoading = false;
  bool _biometricEnabled = false;
  String? _pin;

  UserModel? get user => _user;
  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  bool get biometricEnabled => _biometricEnabled;
  bool get hasPin => _pin != null && _pin!.isNotEmpty;

  final StorageService _storage = StorageService();

  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    _isAuthenticated = await _storage.isLoggedIn();
    _biometricEnabled = await _storage.getBiometricEnabled();
    _pin = await _storage.getPin();

    if (_isAuthenticated) {
      final userData = await _storage.getUserData();
      if (userData != null) {
        _user = UserModel.fromJson(userData);
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    // Simular autenticación
    await Future.delayed(const Duration(seconds: 1));

    _user = UserModel(
      id: '1',
      nombre: 'Carlos',
      apellido: 'Banda',
      email: email,
      telefono: '+52 612 345 6789',
      planActual: 'Plan Básico 5GB',
    );

    _isAuthenticated = true;
    await _storage.setLoggedIn(true);
    await _storage.saveUserData(_user!.toJson());

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> register({
    required String nombre,
    required String apellido,
    required String email,
    required String telefono,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    // Simular registro
    await Future.delayed(const Duration(seconds: 2));

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    _user = null;
    _isAuthenticated = false;
    await _storage.setLoggedIn(false);
    await _storage.clearUserData();
    notifyListeners();
  }

  Future<void> setBiometric(bool enabled) async {
    _biometricEnabled = enabled;
    await _storage.setBiometricEnabled(enabled);
    notifyListeners();
  }

  Future<void> setPin(String pin) async {
    _pin = pin;
    await _storage.setPin(pin);
    notifyListeners();
  }

  bool validatePin(String pin) {
    return _pin == pin;
  }

  Future<void> removePin() async {
    _pin = null;
    await _storage.removePin();
    notifyListeners();
  }
}
