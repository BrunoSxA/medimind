class MedicamentoModel {
  final String id;
  final String nombre;
  final String dosis;
  final String horaInicial; // Ej. "08:00"
  final int frecuenciaHoras; // Ej. 8 (Cada 8 horas)
  final String estado; // "Tomada", "Retrasada", "Omitida", "Pendiente"

  MedicamentoModel({
    required this.id,
    required this.nombre,
    required this.dosis,
    required this.horaInicial,
    required this.frecuenciaHoras,
    this.estado = 'Pendiente',
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'dosis': dosis,
      'horaInicial': horaInicial,
      'frecuenciaHoras': frecuenciaHoras,
      'estado': estado,
    };
  }

  factory MedicamentoModel.fromJson(Map<String, dynamic> json) {
    return MedicamentoModel(
      id: json['id'] ?? '',
      nombre: json['nombre'] ?? '',
      dosis: json['dosis'] ?? '',
      horaInicial: json['horaInicial'] ?? '00:00',
      frecuenciaHoras: json['frecuenciaHoras'] ?? 8,
      estado: json['estado'] ?? 'Pendiente',
    );
  }
}