class PlanModel {
  final String id;
  final String nombre;
  final String descripcion;
  final double precio;
  final double datosGB;
  final int sms;
  final int minutosLlamadas;
  final int vigenciaDias;

  PlanModel({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.precio,
    required this.datosGB,
    required this.sms,
    required this.minutosLlamadas,
    required this.vigenciaDias,
  });

  factory PlanModel.fromJson(Map<String, dynamic> json) {
    return PlanModel(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      descripcion: json['descripcion'] ?? '',
      precio: (json['precio'] ?? 0).toDouble(),
      datosGB: (json['datos_gb'] ?? 0).toDouble(),
      sms: json['sms'] ?? 0,
      minutosLlamadas: json['minutos_llamadas'] ?? 0,
      vigenciaDias: json['vigencia_dias'] ?? 30,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'descripcion': descripcion,
      'precio': precio,
      'datos_gb': datosGB,
      'sms': sms,
      'minutos_llamadas': minutosLlamadas,
      'vigencia_dias': vigenciaDias,
    };
  }
}
