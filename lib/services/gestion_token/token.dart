import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobil_cds49/services/api/gestion_categorie/categorie_api.dart'; // NOUVEAU : Import pour vider le cache des catégories

class GestionToken {
  static const _authTokenKey = 'auth_token';
  static const _userIdKey = 'user_id';

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    print("Token reçu et sauvegardé: $token");
    await prefs.setString(_authTokenKey, token);
  }

  static Future<void> saveUserId(int userId) async {
    final prefs = await SharedPreferences.getInstance();
    print("ID utilisateur reçu et sauvegardé: $userId");
    await prefs.setInt(_userIdKey, userId);
  }

  static Future<bool> isLogged() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_authTokenKey);
    final userId = prefs.getInt(_userIdKey);
    return token != null && token.isNotEmpty && userId != null; // On ne vérifie pas l'expiration ici
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_authTokenKey);
    await prefs.remove(_userIdKey);
    await CategorieApi.clearCategoriesCache(); // NOUVEAU : Vide le cache des catégories à la déconnexion
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_authTokenKey);
  }

  static Future<int?> getUserIdFromToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_userIdKey);
  }
}
