import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../styles/estilo.dart';
import '../models/contacto_model.dart';
import '../services/servicio_contactos.dart';
import '../services/servicio_nube.dart';

class PantallaContactoMedico extends StatefulWidget {
  const PantallaContactoMedico({super.key});

  @override
  State<PantallaContactoMedico> createState() =>
      _PantallaContactoMedicoState();
}

class _PantallaContactoMedicoState extends State<PantallaContactoMedico> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _tokenController = TextEditingController();

  final List<String> _opcionesParentesco = [
    'Hijo/a', 'Esposo/a', 'Hermano/a', 'Nieto/a', 'Amigo/a', 'Médico/a', 'Otro',
  ];
  String _parentescoSeleccionado = 'Hijo/a';
  bool _recibeAlertas = true;

  @override
  void dispose() {
    _nombreController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstiloSenior.fondoGris,
      appBar: AppBar(
        title: const Text('Red de Apoyo'),
      ),
      body: Column(
        children: [
          _construirTarjetaMiCodigo(),
          Expanded(
            child: ValueListenableBuilder<Box<Contacto>>(
              valueListenable: ServicioContactos.caja.listenable(),
              builder: (context, caja, _) {
                final contactos = ServicioContactos.obtenerTodos();
                if (contactos.isEmpty) return _construirPantallaVacia();
                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: contactos.length,
                  itemBuilder: (context, index) =>
                      _construirTarjetaContacto(contactos[index]),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioRegistro(context),
        backgroundColor: EstiloSenior.primario,
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text('AÑADIR APOYO',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  /// Muestra el código propio de 8 dígitos que otras personas deben
  /// ingresar para agregarme a MÍ como su contacto de confianza.
  Widget _construirTarjetaMiCodigo() {
    final miToken = ServicioNube.miToken ?? '--------';
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [EstiloSenior.primario, EstiloSenior.primarioOscuro],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.qr_code_2_rounded, color: Colors.white, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('TU CÓDIGO PERSONAL',
                    style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1)),
                const SizedBox(height: 4),
                Text(miToken,
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 3)),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.copy_rounded, color: Colors.white),
            tooltip: 'Copiar código',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Comparte este código con tu familiar')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _construirPantallaVacia() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.people_alt_rounded, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            const Text('Aún no tienes contactos de apoyo',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: EstiloSenior.textoOscuro)),
            const SizedBox(height: 10),
            const Text(
              'Agrega el código de 8 dígitos de tu familiar para que reciba tus avisos automáticos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 14, color: EstiloSenior.textoSecundario, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaContacto(Contacto contacto) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: EstiloSenior.decoracionTarjeta(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Color(contacto.colorHex),
          child: Text(contacto.iniciales,
              style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ),
        title: Text(contacto.nombre,
            style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 17,
                color: EstiloSenior.textoOscuro)),
        subtitle: Text(
          '${contacto.parentesco} • Código: ${contacto.token}\nAlertas: ${contacto.recibeAlertas ? "Activadas" : "Desactivadas"}',
          style: const TextStyle(
              color: EstiloSenior.textoSecundario, fontSize: 13, height: 1.4),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: EstiloSenior.primario),
              onPressed: () => _mostrarFormularioRegistro(context, contacto: contacto),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: EstiloSenior.error),
              onPressed: () => _confirmarEliminacion(contacto),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmarEliminacion(Contacto contacto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('¿Eliminar contacto?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('¿Seguro que quieres eliminar a ${contacto.nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR',
                style: TextStyle(color: EstiloSenior.textoSecundario)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await ServicioContactos.eliminarContacto(contacto);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contacto eliminado')),
                );
              }
            },
            child: const Text('ELIMINAR',
                style: TextStyle(color: EstiloSenior.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Future<void> _guardarOActualizarContacto(
      BuildContext modalContext, {Contacto? contactoExistente}) async {
    final nombre = _nombreController.text.trim();
    final token = _tokenController.text.trim();

    if (nombre.isEmpty || token.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, llena el nombre y el código')),
      );
      return;
    }
    if (!ServicioNube.esTokenValido(token)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('El código debe tener 8 caracteres (letras y números)')),
      );
      return;
    }

    if (contactoExistente == null) {
      await ServicioContactos.agregarContacto(
        nombre: nombre,
        token: token,
        parentesco: _parentescoSeleccionado,
        recibeAlertas: _recibeAlertas,
      );
    } else {
      await ServicioContactos.editarContacto(
        contacto: contactoExistente,
        nombre: nombre,
        token: token,
        parentesco: _parentescoSeleccionado,
        recibeAlertas: _recibeAlertas,
      );
    }

    _nombreController.clear();
    _tokenController.clear();
    Navigator.of(modalContext).pop();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(contactoExistente == null
                ? 'Contacto guardado'
                : 'Contacto actualizado')),
      );
    }
  }

  void _mostrarFormularioRegistro(BuildContext context, {Contacto? contacto}) {
    if (contacto != null) {
      _nombreController.text = contacto.nombre;
      _tokenController.text = contacto.token;
      _recibeAlertas = contacto.recibeAlertas;
      _parentescoSeleccionado = _opcionesParentesco.contains(contacto.parentesco)
          ? contacto.parentesco
          : _opcionesParentesco.first;
    } else {
      _nombreController.clear();
      _tokenController.clear();
      _parentescoSeleccionado = _opcionesParentesco.first;
      _recibeAlertas = true;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (bottomSheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                top: 24,
                left: 24,
                right: 24,
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    contacto == null ? 'Nuevo Enlace Familiar' : 'Ajustes del Contacto',
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: EstiloSenior.textoOscuro),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nombreController,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _tokenController,
                    textCapitalization: TextCapitalization.characters,
                    maxLength: 8,
                    decoration: const InputDecoration(
                      labelText: 'Código de 8 dígitos de esa persona',
                      prefixIcon: Icon(Icons.vpn_key_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 4),
                  DropdownButtonFormField<String>(
                    value: _parentescoSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Parentesco / Relación',
                      prefixIcon: Icon(Icons.family_restroom_rounded),
                    ),
                    items: _opcionesParentesco.map((String valor) {
                      return DropdownMenuItem<String>(value: valor, child: Text(valor));
                    }).toList(),
                    onChanged: (String? nuevoValor) {
                      if (nuevoValor != null) {
                        setModalState(() => _parentescoSeleccionado = nuevoValor);
                      }
                    },
                  ),
                  const SizedBox(height: 4),
                  SwitchListTile(
                    title: const Text(
                      'Enviar alertas médicas automáticas',
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: EstiloSenior.textoOscuro),
                    ),
                    contentPadding: EdgeInsets.zero,
                    activeColor: EstiloSenior.primario,
                    value: _recibeAlertas,
                    onChanged: (bool value) {
                      setModalState(() => _recibeAlertas = value);
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => _guardarOActualizarContacto(
                          bottomSheetContext, contactoExistente: contacto),
                      child: Text(
                        contacto == null ? 'VINCULAR CONTACTO' : 'GUARDAR CONFIGURACIÓN',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}