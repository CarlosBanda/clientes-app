import 'package:flutter/material.dart';

class Transaction {
  final String id;
  final String descripcion;
  final double monto;
  final DateTime fecha;
  final TipoTransaccion tipo;
  final EstadoTransaccion estado;

  Transaction({
    required this.id,
    required this.descripcion,
    required this.monto,
    required this.fecha,
    required this.tipo,
    required this.estado,
  });
}

enum TipoTransaccion { recarga, pago, reembolso }

enum EstadoTransaccion { completada, pendiente, fallida }

class WalletProvider extends ChangeNotifier {
  double _saldo = 150.00;
  final List<Transaction> _transacciones = [];
  bool _isLoading = false;

  double get saldo => _saldo;
  List<Transaction> get transacciones => _transacciones;
  bool get isLoading => _isLoading;

  WalletProvider() {
    _loadTransacciones();
  }

  void _loadTransacciones() {
    _transacciones.addAll([
      Transaction(
        id: '1',
        descripcion: 'Recarga de saldo',
        monto: 200.00,
        fecha: DateTime.now().subtract(const Duration(days: 2)),
        tipo: TipoTransaccion.recarga,
        estado: EstadoTransaccion.completada,
      ),
      Transaction(
        id: '2',
        descripcion: 'Pago Plan Estándar',
        monto: -199.00,
        fecha: DateTime.now().subtract(const Duration(days: 5)),
        tipo: TipoTransaccion.pago,
        estado: EstadoTransaccion.completada,
      ),
      Transaction(
        id: '3',
        descripcion: 'Recarga de saldo',
        monto: 100.00,
        fecha: DateTime.now().subtract(const Duration(days: 10)),
        tipo: TipoTransaccion.recarga,
        estado: EstadoTransaccion.completada,
      ),
      Transaction(
        id: '4',
        descripcion: 'Pago Plan Básico',
        monto: -99.00,
        fecha: DateTime.now().subtract(const Duration(days: 35)),
        tipo: TipoTransaccion.pago,
        estado: EstadoTransaccion.completada,
      ),
      Transaction(
        id: '5',
        descripcion: 'Recarga de saldo',
        monto: 150.00,
        fecha: DateTime.now().subtract(const Duration(days: 40)),
        tipo: TipoTransaccion.recarga,
        estado: EstadoTransaccion.completada,
      ),
    ]);
  }

  Future<bool> recargarSaldo(double monto) async {
    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _saldo += monto;
    _transacciones.insert(
      0,
      Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        descripcion: 'Recarga de saldo',
        monto: monto,
        fecha: DateTime.now(),
        tipo: TipoTransaccion.recarga,
        estado: EstadoTransaccion.completada,
      ),
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }

  Future<bool> pagarConSaldo(double monto, String descripcion) async {
    if (monto > _saldo) return false;

    _isLoading = true;
    notifyListeners();

    await Future.delayed(const Duration(seconds: 1));

    _saldo -= monto;
    _transacciones.insert(
      0,
      Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        descripcion: descripcion,
        monto: -monto,
        fecha: DateTime.now(),
        tipo: TipoTransaccion.pago,
        estado: EstadoTransaccion.completada,
      ),
    );

    _isLoading = false;
    notifyListeners();
    return true;
  }
}
