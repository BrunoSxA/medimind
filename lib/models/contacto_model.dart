import 'package:hive/hive.dart';

/// Contacto de apoyo agregado por MI token de 8 dígitos (typeId = 2).
/// Al guardarlo, además de quedar en Hive local, se avisa en la nube
/// (Firestore) para que esa persona vea mi progreso en su pantalla
/// de "Vinculados".
class Contacto extends HiveObject {
  String nombre;
  String token; // Código de 8 caracteres (letras y números) de la otra persona
  String parentesco;
  bool recibeAlertas;
  String iniciales;
  int colorHex;
  DateTime fechaAgregado;

  Contacto({
    required this.nombre,
    required this.token,
    required this.parentesco,
    required this.recibeAlertas,
    required this.iniciales,
    required this.colorHex,
    DateTime? fechaAgregado,
  }) : fechaAgregado = fechaAgregado ?? DateTime.now();
}

class ContactoAdapter extends TypeAdapter<Contacto> {
  @override
  final int typeId = 2;

  @override
  Contacto read(BinaryReader reader) {
    final numeroCampos = reader.readByte();
    final campos = <int, dynamic>{
      for (int i = 0; i < numeroCampos; i++) reader.readByte(): reader.read(),
    };
    return Contacto(
      nombre: campos[0] as String,
      token: campos[1] as String,
      parentesco: campos[2] as String,
      recibeAlertas: campos[3] as bool,
      iniciales: campos[4] as String,
      colorHex: campos[5] as int,
      fechaAgregado: campos[6] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Contacto obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.nombre)
      ..writeByte(1)
      ..write(obj.token)
      ..writeByte(2)
      ..write(obj.parentesco)
      ..writeByte(3)
      ..write(obj.recibeAlertas)
      ..writeByte(4)
      ..write(obj.iniciales)
      ..writeByte(5)
      ..write(obj.colorHex)
      ..writeByte(6)
      ..write(obj.fechaAgregado);
  }
}