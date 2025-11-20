import 'dart:convert';
import 'package:flutter/material.dart'; // NOUVEAU : Import pour ChangeNotifier
import 'package:http/http.dart' as http;
import 'package:mobil_cds49/models/user.dart';
import 'package:mobil_cds49/services/api/config.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

// NOUVEAU : Classe pour gérer l'état de l'utilisateur et notifier les changements
class UserNotifier extends ChangeNotifier {
  User? _user; 
  bool _isLoading = false;
  String? _errorMessage;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  void setErrorMessage(String? message) {
    _errorMessage = message;
    notifyListeners();
  }

  // Charge les informations de l'utilisateur
  Future<void> loadUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await GestionToken.getToken();
      if (token == null || token.isEmpty) {
        _user = null; // Pas de token, pas d'utilisateur
        setErrorMessage("Veuillez vous connecter.");
        return;
      }

      _user = await UserApi.infoUser();
      if (_user == null) {
        setErrorMessage("Impossible de récupérer les informations utilisateur.");
      }
    } catch (e) {
      _errorMessage = "Erreur lors du chargement de l'utilisateur: $e";
      print("$_errorMessage");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // NOUVEAU : Méthode pour vider l'utilisateur (à la déconnexion)
  void clearUser() {
    _user = null;
    _errorMessage = null;
    notifyListeners();
  }
}

class UserApi {
  Future<Map<String, dynamic>?> loginUser(String mail, String paswd) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/api/login'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String>{
        'email': mail,
        'password': paswd,
      }),
    );

    switch (response.statusCode) {
      case 200:
        final data = jsonDecode(response.body);
        if (data['status'] == "success") {
          await GestionToken.saveToken(data['data']['token']);
          // NOUVEAU : Sauvegarde directement l'ideleve lors de la connexion
          if (data['data']['user'] != null && data['data']['user']['ideleve'] != null) {
            await GestionToken.saveUserId(data['data']['user']['ideleve']);
          }
          return {
            "message": data['message'],
            "user": data['data']['user'],
            "token": data['data']['token']
          };
        }
        break;
      case 400:
        return {"message": "Email et mot de passe requis", "user": null, "token": null};
      case 401:
        return {"message": "Identifiants incorrects", "user": null, "token": null};
      case 405:
        return {"message": "Méthode non autorisée", "user": null, "token": null};
      default:
        return null;
    }
    return null;
  }

  Future<Map<String, dynamic>?> inscription(String nom, String prenom, String email, String motDePasse, String dateNaissance, String? numTelephone) async {
    final response = await http.post(
      Uri.parse('${AppConfig.apiBaseUrl}/api/inscription'),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(<String, String?>{
        'nom': nom,
        'prenom': prenom,
        'email': email,
        'motdepasse': motDePasse,
        'datenaissance': dateNaissance,
        'numtelephone': numTelephone,
      }),
    );
    return jsonDecode(response.body);
  }

  // Permet de récupérer les informations de l'utilisateur connecté
  // NOUVEAU : La méthode infoUser() ne dépend plus de getUserIdFromToken() ici,
  // car UserNotifier gérera la logique de l'utilisateur connecté.
  static Future<User?> infoUser() async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return null; 
    }
    final url = Uri.parse('${AppConfig.apiBaseUrl}/api/profile/get');
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );
      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final userJson = jsonBody['data']['user'];
        return User.fromJson(userJson);
      } else if (response.statusCode == 401) {
        // Si non autorisé, l'utilisateur a peut-être un token expiré. Déconnexion.
        await GestionToken.logout();
        return null;
      }
    } catch (e) {
      print("Erreur réponse serveur pour infoUser: $e");
      return null; 
    }
    return null;
  }
}
