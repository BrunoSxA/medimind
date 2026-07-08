import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../styles/estilo.dart';
import '../models/familiar_model.dart';
import '../services/storage_service.dart';

class PantallaContactoMedico extends StatefulWidget {
  const PantallaContactoMedico({super.key});

  @override
  State<PantallaContactoMedico> createState() => _PantallaContactoMedicoState();
}

class _PantallaContactoMedicoState extends State<PantallaContactoMedico> {
  List<FamiliarModel> _familiares = [];
  bool _cargando = true;

  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _telefonoController = TextEditingController();
  
  final List<String> _opcionesParentesco = [
    'Hijo/a',
    'Esposo/a',
    'Hermano/a',
    'Nieto/a',
    'Amigo/a',
    'Médico/a',
    'Otro'
  ];
  String _parentescoSeleccionado = 'Hijo/a';
  bool _recibeAlertas = true;

  @override
  void initState() {
    super.initState();
    _cargarContactosDeAlmacenamiento();
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _telefonoController.dispose();
    super.dispose();
  }

  Future<void> _cargarContactosDeAlmacenamiento() async {
    if (!mounted) return;
    setState(() => _cargando = true);
    
    try {
      print("🔍 [MediMind] Intentando cargar familiares desde disco...");
      final lista = await StorageService.cargarFamiliares();
      print("📦 [MediMind] Familiares recuperados: ${lista.length} contactos.");
      
      if (mounted) {
        setState(() {
          _familiares = List.from(lista); // Hacemos una copia profunda limpia
          _cargando = false;
        });
      }
    } catch (e) {
      print("❌ [MediMind] Error leyendo disco local: $e");
      if (mounted) {
        setState(() => _cargando = false);
      }
    }
  }

  String _generarIniciales(String nombreTexto) {
    String iniciales = 'FM';
    if (nombreTexto.isNotEmpty) {
      List<String> palabras = nombreTexto.split(' ');
      if (palabras.length >= 2) {
        iniciales = "${palabras[0][0]}${palabras[1][0]}".toUpperCase();
      } else {
        iniciales = nombreTexto.substring(0, math.min(2, nombreTexto.length)).toUpperCase();
      }
    }
    return iniciales;
  }

  Future<void> _guardarOActualizarContacto(BuildContext modalContext, {FamiliarModel? contactoExistente}) async {
    if (_nombreController.text.trim().isEmpty || _telefonoController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, llena el nombre y el teléfono')),
      );
      return;
    }

    String nombreTexto = _nombreController.text.trim();
    String iniciales = _generarIniciales(nombreTexto);

    List<FamiliarModel> listaTemporal = List.from(_familiares);

    if (contactoExistente == null) {
      // MODO: NUEVO
      List<int> paletaColores = [0xFF006699, 0xFF00D2C4, 0xFFFD7E14, 0xFF6F42C1];
      int colorSeleccionado = paletaColores[listaTemporal.length % paletaColores.length];

      final nuevoFamiliar = FamiliarModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        nombre: nombreTexto,
        telefono: _telefonoController.text.trim(),
        parentesco: _parentescoSeleccionado,
        recibeAlertas: _recibeAlertas,
        iniciales: iniciales,
        colorHex: colorSeleccionado,
      );

      listaTemporal.add(nuevoFamiliar);
    } else {
      // MODO: EDITAR
      int index = listaTemporal.indexWhere((f) => f.id == contactoExistente.id);
      if (index != -1) {
        listaTemporal[index] = FamiliarModel(
          id: contactoExistente.id,
          nombre: nombreTexto,
          telefono: _telefonoController.text.trim(),
          parentesco: _parentescoSeleccionado,
          recibeAlertas: _recibeAlertas,
          iniciales: iniciales,
          colorHex: contactoExistente.colorHex,
        );
      }
    }

    // CRUCIAL: Primero guardamos de forma asíncrona en las preferencias del dispositivo
    print("💾 [MediMind] Guardando lista actualizada en SharedPreferences...");
    bool guardadoExitoso = await StorageService.guardarFamiliares(listaTemporal);
    print("💾 [MediMind] ¿Guardado exitoso en disco?: $guardadoExitoso");

    // Luego actualizamos el estado de la UI
    if (mounted) {
      setState(() {
        _familiares = listaTemporal;
      });
    }

    _nombreController.clear();
    _telefonoController.clear();

    Navigator.of(modalContext).pop();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(contactoExistente == null ? 'Contacto guardado' : 'Contacto actualizado')),
      );
    }
  }

  void _confirmarEliminacion(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text('¿Eliminar contacto?', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text('¿Seguro que quieres eliminar a ${_familiares[index].nombre}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR', style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              
              List<FamiliarModel> listaTemporal = List.from(_familiares);
              listaTemporal.removeAt(index);
              
              await StorageService.guardarFamiliares(listaTemporal);
              
              if (mounted) {
                setState(() {
                  _familiares = listaTemporal;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Contacto eliminado')),
                );
              }
            },
            child: const Text('ELIMINAR', style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: EstiloSenior.textoOscuro),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Red de Apoyo Familiar',
          style: TextStyle(color: EstiloSenior.textoOscuro, fontWeight: FontWeight.bold, fontSize: 20),
        ),
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF006699)))
          : _familiares.isEmpty
              ? _construirPantallaVacia()
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _familiares.length,
                  itemBuilder: (context, index) {
                    final familiar = _familiares[index];
                    return _construirTarjetaFamiliar(familiar, index);
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _mostrarFormularioRegistro(context),
        backgroundColor: const Color(0xFF006699),
        icon: const Icon(Icons.person_add_alt_1_rounded, color: Colors.white),
        label: const Text('AÑADIR APOYO', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
            Icon(Icons.people_alt_rounded, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            const Text(
              'Aún no tienes contactos de apoyo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: EstiloSenior.textoOscuro),
            ),
            const SizedBox(height: 10),
            const Text(
              'Agrega a tus familiares más cercanos para que reciban avisos automáticos.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.black54, height: 1.4),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjetaFamiliar(FamiliarModel familiar, int index) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: Color(familiar.colorHex),
          child: Text(
            familiar.iniciales,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
          ),
        ),
        title: Text(
          familiar.nombre,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17, color: EstiloSenior.textoOscuro),
        ),
        subtitle: Text(
          '${familiar.parentesco} • ${familiar.telefono}\nAlertas: ${familiar.recibeAlertas ? "Activadas" : "Desactivadas"}',
          style: const TextStyle(color: Colors.black54, fontSize: 13, height: 1.4),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.settings_outlined, color: Color(0xFF006699)),
              onPressed: () => _mostrarFormularioRegistro(context, contacto: familiar),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
              onPressed: () => _confirmarEliminacion(index),
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarFormularioRegistro(BuildContext context, {FamiliarModel? contacto}) {
    if (contacto != null) {
      _nombreController.text = contacto.nombre;
      _telefonoController.text = contacto.telefono;
      _recibeAlertas = contacto.recibeAlertas;
      _parentescoSeleccionado = _opcionesParentesco.contains(contacto.parentesco) 
          ? contacto.parentesco 
          : _opcionesParentesco.first;
    } else {
      _nombreController.clear();
      _telefonoController.clear();
      _parentescoSeleccionado = _opcionesParentesco.first;
      _recibeAlertas = true;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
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
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: EstiloSenior.textoOscuro),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _nombreController,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: const Icon(Icons.person_outline_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _telefonoController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: 'Número celular',
                      prefixIcon: const Icon(Icons.phone_android_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: _parentescoSeleccionado,
                    decoration: InputDecoration(
                      labelText: 'Parentesco / Relación',
                      prefixIcon: const Icon(Icons.family_restroom_rounded),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
                    ),
                    items: _opcionesParentesco.map((String valor) {
                      return DropdownMenuItem<String>(
                        value: valor,
                        child: Text(valor),
                      );
                    }).toList(),
                    onChanged: (String? nuevoValor) {
                      if (nuevoValor != null) {
                        setModalState(() {
                          _parentescoSeleccionado = nuevoValor;
                        });
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    title: const Text(
                      'Enviar alertas médicas automáticas',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: EstiloSenior.textoOscuro),
                    ),
                    contentPadding: EdgeInsets.zero,
                    activeColor: const Color(0xFF006699),
                    value: _recibeAlertas,
                    onChanged: (bool value) {
                      setModalState(() {
                        _recibeAlertas = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      onPressed: () => _guardarOActualizarContacto(bottomSheetContext, contactoExistente: contacto),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF006699),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      child: Text(
                        contacto == null ? 'VINCULAR CONTACTO' : 'GUARDAR CONFIGURACIÓN',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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