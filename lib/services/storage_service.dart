import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:shared_preferences/shared_preferences.dart';
// Importación condicional segura para no romper compilación móvil
import 'dart:html' as html if (dart.library.io) 'package:shared_preferences/shared_preferences.dart';

import '../models/familiar_model.dart';

class StorageService {
  static const String _keyFamiliares = 'lista_familiares_medimind';

  // Guardar la lista completa
  static Future<bool> guardarFamiliares(List<FamiliarModel> familiares) async {
    try {
      final List<Map<String, dynamic>> maps = familiares.map((f) => f.toMap()).toList();
      final String jsonString = jsonEncode(maps);

      // SI ESTAMOS EN WEB (Edge, Chrome, etc.)
      if (kIsWeb) {
        html.window.localStorage[_keyFamiliares] = jsonString;
        print("💾 [MediMind Web] Guardado exitoso en LocalStorage.");
        return true;
      } 
      
      // SI ESTAMOS EN MÓVIL (Android / iOS)
      else {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        return await prefs.setString(_keyFamiliares, jsonString);
      }
    } catch (e) {
      print("❌ Error al guardar en StorageService: $e");
      return false;
    }
  }

  // Cargar la lista completa
  static Future<List<FamiliarModel>> cargarFamiliares() async {
    try {
      String? jsonString;

      // SI ESTAMOS EN WEB
      if (kIsWeb) {
        jsonString = html.window.localStorage[_keyFamiliares];
      } 
      
      // SI ESTAMOS EN MÓVIL
      else {
        final SharedPreferences prefs = await SharedPreferences.getInstance();
        jsonString = prefs.getString(_keyFamiliares);
      }
      
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.map((item) => FamiliarModel.fromMap(item)).toList();
    } catch (e) {
      print("❌ Error al cargar en StorageService: $e");
      return [];
    }
  }
}