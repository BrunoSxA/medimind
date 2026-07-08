class FamiliarModel {
  final String id;
  final String nombre;
  final String telefono;
  final String parentesco;
  final bool recibeAlertas;
  final String iniciales;
  final int colorHex;

  FamiliarModel({
    required this.id,
    required this.nombre,
    required this.telefono,
    required this.parentesco,
    required this.recibeAlertas,
    required this.iniciales,
    required this.colorHex,
  });

  // Convertir el objeto a un Mapa (para guardarlo en JSON)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nombre': nombre,
      'telefono': telefono,
      'parentesco': parentesco,
      'recibeAlertas': recibeAlertas,
      'iniciales': iniciales,
      'colorHex': colorHex,
    };
  }

  // Crear un objeto FamiliarModel a partir de un Mapa (al leer el JSON)
  factory FamiliarModel.fromMap(Map<String, dynamic> map) {
    return FamiliarModel(
      id: map['id'] ?? '',
      nombre: map['nombre'] ?? '',
      telefono: map['telefono'] ?? '',
      parentesco: map['parentesco'] ?? 'Familiar',
      recibeAlertas: map['recibeAlertas'] ?? true,
      iniciales: map['iniciales'] ?? 'FM',
      colorHex: map['colorHex'] ?? 0xFF006699,
    );
  }
}