import 'package:hive_flutter/hive_flutter.dart';
import '../models/contacto_model.dart';
import 'servicio_nube.dart';

/// CRUD de contactos de apoyo (Hive), y su vinculación en la nube por token.
class ServicioContactos {
  static const String _cajaContactosNombre = 'contactos';

  static Future<void> inicializar() async {
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ContactoAdapter());
    }
    await Hive.openBox<Contacto>(_cajaContactosNombre);
  }

  static Box<Contacto> get caja => Hive.box<Contacto>(_cajaContactosNombre);

  static List<Contacto> obtenerTodos() => caja.values.toList();

  static String generarIniciales(String nombreTexto) {
    final texto = nombreTexto.trim();
    if (texto.isEmpty) return 'MM';
    final palabras = texto.split(RegExp(r'\s+'));
    if (palabras.length >= 2) {
      return '${palabras[0][0]}${palabras[1][0]}'.toUpperCase();
    }
    return texto.substring(0, texto.length >= 2 ? 2 : 1).toUpperCase();
  }

  /// Agrega un nuevo contacto y avisa a la nube para que su dueño
  /// (el token ingresado) me vea en su lista de "Vinculados".
  static Future<void> agregarContacto({
    required String nombre,
    required String token,
    required String parentesco,
    required bool recibeAlertas,
  }) async {
    const paleta = [0xFF0B5C8C, 0xFF00B4D8, 0xFF4A90C4, 0xFF073A5B];
    final color = paleta[caja.length % paleta.length];
    final contacto = Contacto(
      nombre: nombre,
      token: token.toUpperCase(),
      parentesco: parentesco,
      recibeAlertas: recibeAlertas,
      iniciales: generarIniciales(nombre),
      colorHex: color,
    );
    await caja.add(contacto);
    if (recibeAlertas) {
      await ServicioNube.vincularme(tokenDestino: contacto.token);
    }
  }

  static Future<void> editarContacto({
    required Contacto contacto,
    required String nombre,
    required String token,
    required String parentesco,
    required bool recibeAlertas,
  }) async {
    final tokenAnterior = contacto.token;
    final recibiaAntes = contacto.recibeAlertas;

    contacto.nombre = nombre;
    contacto.token = token.toUpperCase();
    contacto.parentesco = parentesco;
    contacto.recibeAlertas = recibeAlertas;
    contacto.iniciales = generarIniciales(nombre);
    await contacto.save();

    // Si cambió el token o se desactivaron las alertas, deshacemos
    // la vinculación anterior antes de crear la nueva.
    if (recibiaAntes && (tokenAnterior != contacto.token || !recibeAlertas)) {
      await ServicioNube.desvincularme(tokenDestino: tokenAnterior);
    }
    if (recibeAlertas) {
      await ServicioNube.vincularme(tokenDestino: contacto.token);
    }
  }

  static Future<void> eliminarContacto(Contacto contacto) async {
    if (contacto.recibeAlertas) {
      await ServicioNube.desvincularme(tokenDestino: contacto.token);
    }
    await contacto.delete();
  }

  /// Vuelve a avisar a todas las personas que agregué (con alertas activas)
  /// cuál es mi nombre actual. Se llama después de cambiar el nombre en
  /// "Mi Perfil", para que no se quede desactualizado en su pantalla de
  /// "Vinculados".
  static Future<void> resincronizarNombreEnVinculos() async {
    final activos = caja.values.where((c) => c.recibeAlertas);
    for (final contacto in activos) {
      await ServicioNube.vincularme(tokenDestino: contacto.token);
    }
  }
}