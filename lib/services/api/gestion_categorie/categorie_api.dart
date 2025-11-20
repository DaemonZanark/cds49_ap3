import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart'; // NOUVEAU : Import pour SharedPreferences
import 'package:mobil_cds49/services/api/config.dart';

import '../../../models/categorie.dart';

class CategorieApi {
  static const _cachedCategoriesKey = 'cached_categories'; // Clé pour le cache

  /// Permet de récupérer les catégories depuis l'API ou le cache.
  Future<List<Categorie>> getCategorie() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Tenter de récupérer les catégories depuis le cache
    final cachedData = prefs.getString(_cachedCategoriesKey);
    if (cachedData != null) {
      try {
        final List<dynamic> jsonList = json.decode(cachedData);
        print("Catégories chargées depuis le cache.");
        return jsonList.map((item) => Categorie.fromJson(item)).toList();
      } catch (e) {
        print("Erreur lors du décodage du cache des catégories: $e");
        // Si le cache est corrompu, on continue pour faire un appel API
      }
    }

    // 2. Si non trouvé dans le cache ou si le cache est invalide, faire l'appel API
    final response = await http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/categorie'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<dynamic> listeCategorie = jsonData['data'];
      
      // 3. Sauvegarder les catégories dans le cache après un appel réussi
      prefs.setString(_cachedCategoriesKey, json.encode(listeCategorie));
      print("Catégories chargées depuis l'API et mises en cache.");

      return listeCategorie.map((item) => Categorie.fromJson(item)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des catégories depuis l\'API');
    }
  }

  // NOUVEAU : Méthode pour vider le cache des catégories (utile à la déconnexion)
  static Future<void> clearCategoriesCache() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cachedCategoriesKey);
    print("Cache des catégories vidé.");
  }
}
