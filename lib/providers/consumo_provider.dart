import 'package:flutter/material.dart';
import '../models/consumo_model.dart';

class ConsumoProvider extends ChangeNotifier {
  ConsumoModel? _consumo;
  bool _isLoading = false;

  ConsumoModel? get consumo => _consumo;
  bool get isLoading => _isLoading;

  Future<void> fetchConsumo() async {
    _isLoading = true;
    notifyListeners();

    // Simular carga de datos desde API
    await Future.delayed(const Duration(seconds: 2));

    _consumo = ConsumoModel(
      datosUsadosGB: 3.5,
      datosTotalGB: 5.0,
      smsUsados: 42,
      smsTotal: 100,
      minutosUsados: 120,
      minutosTotal: 300,
      fechaRenovacion: DateTime.now().add(const Duration(days: 15)),
    );

    _isLoading = false;
    notifyListeners();
  }

  Future<void> refresh() async {
    await fetchConsumo();
  }
}
