import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/toma.dart';

/// Maneja todo lo que necesita comunicarse entre DOS dispositivos distintos:
/// - Mi "token" (código de 8 caracteres, único, se genera una sola vez y
///   se guarda localmente).
/// - Avisar a otro usuario que lo agregué como contacto (vinculación).
/// - Subir mis tomas a la nube para que quien me tenga agregado pueda verlas.
/// - Escuchar en vivo quién me agregó a mí, y ver sus tomas.
///
/// Requiere que ya se haya llamado a Firebase.initializeApp() en main().
class ServicioNube {
  static const String _cajaPerfilNombre = 'perfil';
  static const String _claveToken = 'miToken';
  static const String _claveNombre = 'miNombre';

  static final FirebaseFirestore _db = FirebaseFirestore.instance;
  static const String _coleccionUsuarios = 'usuarios';
  static const String _subcoleccionVinculadoPor = 'vinculadoPor';
  static const String _subcoleccionTomas = 'tomas';

  static Box get _cajaPerfil => Hive.box(_cajaPerfilNombre);

  /// Debe llamarse una vez, después de Hive.initFlutter() y de
  /// Firebase.initializeApp(), típicamente en main().
  static Future<void> inicializar() async {
    if (!Hive.isBoxOpen(_cajaPerfilNombre)) {
      await Hive.openBox(_cajaPerfilNombre);
    }
    if (miToken == null) {
      await _generarYRegistrarToken();
    }
  }

  /// Mi código de 8 caracteres. Null si aún no se ha generado.
  static String? get miToken => _cajaPerfil.get(_claveToken) as String?;

  static String get miNombre =>
      (_cajaPerfil.get(_claveNombre) as String?) ?? 'Usuario MediMind';

  static Future<void> establecerMiNombre(String nombre) async {
    await _cajaPerfil.put(_claveNombre, nombre);
    final token = miToken;
    if (token != null) {
      await _db.collection(_coleccionUsuarios).doc(token).set(
        {'nombre': nombre},
        SetOptions(merge: true),
      );
    }
  }

  static Future<void> _generarYRegistrarToken() async {
    String candidato = _crearTokenAleatorio();
    // Nos aseguramos de que no exista ya otro usuario con el mismo código.
    while ((await _db.collection(_coleccionUsuarios).doc(candidato).get())
        .exists) {
      candidato = _crearTokenAleatorio();
    }
    await _cajaPerfil.put(_claveToken, candidato);
    await _db.collection(_coleccionUsuarios).doc(candidato).set({
      'nombre': miNombre,
      'creado': FieldValue.serverTimestamp(),
    });
  }

  static String _crearTokenAleatorio() {
    const caracteres = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rnd = Random.secure();
    return List.generate(8, (_) => caracteres[rnd.nextInt(caracteres.length)])
        .join();
  }

  /// Valida el formato de un token escrito a mano (8 caracteres, letras/números).
  static bool esTokenValido(String token) {
    final regex = RegExp(r'^[A-Za-z0-9]{8}$');
    return regex.hasMatch(token.trim());
  }

  /// Avisa a la nube que agregué a [tokenDestino] como mi contacto de apoyo.
  /// Esto hace que YO aparezca en la pantalla "Vinculados" de esa persona.
  static Future<void> vincularme({required String tokenDestino}) async {
    final miToken0 = miToken;
    if (miToken0 == null) return;
    await _db
        .collection(_coleccionUsuarios)
        .doc(tokenDestino)
        .collection(_subcoleccionVinculadoPor)
        .doc(miToken0)
        .set({
      'nombre': miNombre,
      'token': miToken0,
      'fecha': FieldValue.serverTimestamp(),
    });
  }

  /// Quita la vinculación (por ejemplo si elimino ese contacto).
  static Future<void> desvincularme({required String tokenDestino}) async {
    final miToken0 = miToken;
    if (miToken0 == null) return;
    await _db
        .collection(_coleccionUsuarios)
        .doc(tokenDestino)
        .collection(_subcoleccionVinculadoPor)
        .doc(miToken0)
        .delete();
  }

  /// Sube (o actualiza) todas mis tomas a la nube para que las personas
  /// que me tienen agregado puedan verlas. Se llama después de cualquier
  /// cambio local (crear, marcar tomada, editar, eliminar tratamiento).
  static Future<void> sincronizarTomas(List<Toma> tomas) async {
    final token = miToken;
    if (token == null) return;
    final coleccion = _db
        .collection(_coleccionUsuarios)
        .doc(token)
        .collection(_subcoleccionTomas);

    final lote = _db.batch();
    for (final toma in tomas) {
      final idDoc = toma.key.toString();
      lote.set(coleccion.doc(idDoc), {
        'nombreMedicamento': toma.nombreMedicamento,
        'dosis': toma.dosis,
        'horaProgramada': Timestamp.fromDate(toma.horaProgramada),
        'tomada': toma.tomada,
      });
    }
    await lote.commit();
  }

  /// Elimina de la nube las tomas cuyo id (key local de Hive) esté en [keys].
  static Future<void> eliminarTomasDeNube(List<int> keys) async {
    final token = miToken;
    if (token == null || keys.isEmpty) return;
    final coleccion = _db
        .collection(_coleccionUsuarios)
        .doc(token)
        .collection(_subcoleccionTomas);
    final lote = _db.batch();
    for (final key in keys) {
      lote.delete(coleccion.doc(key.toString()));
    }
    await lote.commit();
  }

  /// Stream en vivo de las personas que me agregaron a mí como su contacto.
  /// Cada mapa trae: {'nombre': ..., 'token': ...}
  static Stream<List<Map<String, dynamic>>> streamVinculadoPor() {
    final token = miToken;
    if (token == null) return const Stream.empty();
    return _db
        .collection(_coleccionUsuarios)
        .doc(token)
        .collection(_subcoleccionVinculadoPor)
        .orderBy('fecha', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }

  /// Stream en vivo de las tomas de la persona dueña de [tokenDeLaPersona].
  static Stream<List<Map<String, dynamic>>> streamTomasDe(
      String tokenDeLaPersona) {
    return _db
        .collection(_coleccionUsuarios)
        .doc(tokenDeLaPersona)
        .collection(_subcoleccionTomas)
        .orderBy('horaProgramada')
        .snapshots()
        .map((snap) => snap.docs.map((d) => d.data()).toList());
  }
}