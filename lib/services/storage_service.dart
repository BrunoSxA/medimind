import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/familiar_model.dart';
import '../models/medicamento_model.dart'; // Asegúrate de tener creado este modelo

class StorageService {
  // Claves de almacenamiento local
  static const String _keyFamiliares = 'lista_familiares_medimind';
  static const String _keyMedicamentos = 'lista_medicamentos_medimind';

  // ==========================================
  // SECCIÓN: FAMILIARES
  // ==========================================

  // Guardar la lista completa de familiares
  static Future<bool> guardarFamiliares(List<FamiliarModel> familiares) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<Map<String, dynamic>> maps = familiares.map((f) => f.toMap()).toList();
      final String jsonString = jsonEncode(maps);
      return await prefs.setString(_keyFamiliares, jsonString);
    } catch (e) {
      print("❌ Error al guardar en StorageService (Familiares): $e");
      return false;
    }
  }

  // Cargar la lista completa de familiares
  static Future<List<FamiliarModel>> cargarFamiliares() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_keyFamiliares);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => FamiliarModel.fromMap(item)).toList();
    } catch (e) {
      print("❌ Error al cargar en StorageService (Familiares): $e");
      return [];
    }
  }

  // ==========================================
  // SECCIÓN: MEDICAMENTOS
  // ==========================================

  // Guardar lista completa de medicamentos
  static Future<bool> guardarMedicamentos(List<MedicamentoModel> lista) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String jsonString = jsonEncode(lista.map((m) => m.toMap()).toList());
      return await prefs.setString(_keyMedicamentos, jsonString);
    } catch (e) {
      print("❌ Error al guardar en StorageService (Medicamentos): $e");
      return false;
    }
  }

  // Cargar lista completa de medicamentos
  static Future<List<MedicamentoModel>> cargarMedicamentos() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? jsonString = prefs.getString(_keyMedicamentos);
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      
      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => MedicamentoModel.fromMap(item)).toList();
    } catch (e) {
      print("❌ Error al cargar en StorageService (Medicamentos): $e");
      return [];
    }
  }
}