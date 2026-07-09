import 'package:hive/hive.dart';

/// Un tratamiento registrado por el usuario (typeId = 0).
class Medicamento extends HiveObject {
  String nombre;
  String tipo;
  String dosis;
  int intervaloHoras;
  int duracionDias;
  DateTime fechaInicio;
  String observaciones;

  Medicamento({
    required this.nombre,
    required this.tipo,
    required this.dosis,
    required this.intervaloHoras,
    required this.duracionDias,
    required this.fechaInicio,
    this.observaciones = '',
  });
}

class MedicamentoAdapter extends TypeAdapter<Medicamento> {
  @override
  final int typeId = 0;

  @override
  Medicamento read(BinaryReader reader) {
    final numeroCampos = reader.readByte();
    final campos = <int, dynamic>{
      for (int i = 0; i < numeroCampos; i++) reader.readByte(): reader.read(),
    };
    return Medicamento(
      nombre: campos[0] as String,
      tipo: campos[1] as String,
      dosis: campos[2] as String,
      intervaloHoras: campos[3] as int,
      duracionDias: campos[4] as int,
      fechaInicio: campos[5] as DateTime,
      observaciones: campos[6] as String? ?? '',
    );
  }

  @override
  void write(BinaryWriter writer, Medicamento obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.nombre)
      ..writeByte(1)
      ..write(obj.tipo)
      ..writeByte(2)
      ..write(obj.dosis)
      ..writeByte(3)
      ..write(obj.intervaloHoras)
      ..writeByte(4)
      ..write(obj.duracionDias)
      ..writeByte(5)
      ..write(obj.fechaInicio)
      ..writeByte(6)
      ..write(obj.observaciones);
  }
}