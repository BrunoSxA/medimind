class MedicamentoModel {
  final String id;
  final String nombre;
  final String tipo; // Pastilla, Gotas, Jarabe, etc.
  final String dosis; // Cantidad
  final DateTime fechaInicio;
  final String horaInicio; // Hora inicial de la toma
  final int frecuenciaHoras; // Cada cuántas horas (ej: 8, 12, 24)
  final int duracionDias; // Días totales
  final String observaciones; // Notas adicionales

  MedicamentoModel({
    required this.id,
    required this.nombre,
    required this.tipo,
    required this.dosis,
    DateTime? fechaInicio,
    required this.horaInicio,
    required this.frecuenciaHoras,
    required this.duracionDias,
    this.observaciones = '',
  }) : this.fechaInicio = fechaInicio ?? DateTime.now();

  // Convertir el objeto a un Mapa JSON para SharedPreferences
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'tipo': tipo,
      'dosis': dosis,
      'fechaInicio': fechaInicio.toIso8601String(),
      'horaInicio': horaInicio,
      'frecuenciaHoras': frecuenciaHoras,
      'duracionDias': duracionDias,
      'observaciones': observaciones,
    };
  }

  // Reconstruir el objeto desde los datos guardados
  factory MedicamentoModel.fromMap(Map<String, dynamic> map) {
    return MedicamentoModel(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      tipo: map['tipo'] ?? 'Pastilla',
      dosis: map['dosis'] ?? '',
      fechaInicio: map['fechaInicio'] != null 
          ? DateTime.parse(map['fechaInicio']) 
          : DateTime.now(),
      horaInicio: map['horaInicio'] ?? '08:00 AM',
      frecuenciaHoras: map['frecuenciaHoras'] ?? 8,
      duracionDias: map['duracionDias'] ?? 7,
      observaciones: map['observaciones'] ?? '',
    );
  }
}