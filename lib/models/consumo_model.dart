class ConsumoModel {
  final double datosUsadosGB;
  final double datosTotalGB;
  final int smsUsados;
  final int smsTotal;
  final int minutosUsados;
  final int minutosTotal;
  final DateTime fechaRenovacion;

  ConsumoModel({
    required this.datosUsadosGB,
    required this.datosTotalGB,
    required this.smsUsados,
    required this.smsTotal,
    required this.minutosUsados,
    required this.minutosTotal,
    required this.fechaRenovacion,
  });

  double get porcentajeDatos =>
      datosTotalGB > 0 ? datosUsadosGB / datosTotalGB : 0;

  double get porcentajeSms => smsTotal > 0 ? smsUsados / smsTotal : 0;

  double get porcentajeMinutos =>
      minutosTotal > 0 ? minutosUsados / minutosTotal : 0;

  factory ConsumoModel.fromJson(Map<String, dynamic> json) {
    return ConsumoModel(
      datosUsadosGB: (json['datos_usados_gb'] ?? 0).toDouble(),
      datosTotalGB: (json['datos_total_gb'] ?? 0).toDouble(),
      smsUsados: json['sms_usados'] ?? 0,
      smsTotal: json['sms_total'] ?? 0,
      minutosUsados: json['minutos_usados'] ?? 0,
      minutosTotal: json['minutos_total'] ?? 0,
      fechaRenovacion: json['fecha_renovacion'] != null
          ? DateTime.parse(json['fecha_renovacion'])
          : DateTime.now(),
    );
  }
}
