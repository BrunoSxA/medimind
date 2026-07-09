import 'package:hive/hive.dart';

/// Una toma individual programada de un medicamento (typeId = 1).
class Toma extends HiveObject {
  int medicamentoKey;
  String nombreMedicamento;
  String dosis;
  DateTime horaProgramada;
  bool tomada;
  DateTime? horaConfirmacion;

  Toma({
    required this.medicamentoKey,
    required this.nombreMedicamento,
    required this.dosis,
    required this.horaProgramada,
    this.tomada = false,
    this.horaConfirmacion,
  });
}

class TomaAdapter extends TypeAdapter<Toma> {
  @override
  final int typeId = 1;

  @override
  Toma read(BinaryReader reader) {
    final numeroCampos = reader.readByte();
    final campos = <int, dynamic>{
      for (int i = 0; i < numeroCampos; i++) reader.readByte(): reader.read(),
    };
    return Toma(
      medicamentoKey: campos[0] as int,
      nombreMedicamento: campos[1] as String,
      dosis: campos[2] as String,
      horaProgramada: campos[3] as DateTime,
      tomada: campos[4] as bool,
      horaConfirmacion: campos[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, Toma obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.medicamentoKey)
      ..writeByte(1)
      ..write(obj.nombreMedicamento)
      ..writeByte(2)
      ..write(obj.dosis)
      ..writeByte(3)
      ..write(obj.horaProgramada)
      ..writeByte(4)
      ..write(obj.tomada)
      ..writeByte(5)
      ..write(obj.horaConfirmacion);
  }
}