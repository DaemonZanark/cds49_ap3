import 'dart:convert';
import 'package:flutter/material.dart'; 
import 'package:http/http.dart' as http;
import 'package:mobil_cds49/models/user.dart';
import 'package:mobil_cds49/services/api/config.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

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

  Future<void> loadUser() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final token = await GestionToken.getToken();
      if (token == null || token.isEmpty) {
        _user = null;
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
        await GestionToken.logout();
        return null;
      }
    } catch (e) {
      print("Erreur réponse serveur pour infoUser: $e");
      return null; 
    }
    return null;
  }

  // Récupère la prochaine leçon de l'utilisateur
  static Future<DateTime?> getProchaineLecon() async {
    final allLessons = await getAllLessons();
    if (allLessons.isEmpty) return null;

    final maintenant = DateTime.now();
    for (var dateLecon in allLessons) {
      if (dateLecon.isAfter(maintenant)) {
        return dateLecon;
      }
    }
    return null; // Pas de leçon future trouvée
  }

  // NOUVEAU : Récupère TOUTES les leçons de l'utilisateur
  static Future<List<DateTime>> getAllLessons() async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return [];
    }

    final url = Uri.parse('${AppConfig.apiBaseUrl}/api/date-lesson');
    
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final jsonBody = jsonDecode(response.body);
        final List<dynamic>? dates = jsonBody['data']?['heuredebut'];

        if (dates == null || dates.isEmpty) {
          return [];
        }

        List<DateTime> lessonDates = [];
        for (var dateStr in dates) {
          try {
            lessonDates.add(DateTime.parse(dateStr as String));
          } catch (_) {}
        }
        lessonDates.sort(); // Trie les dates
        return lessonDates;
      }
    } catch (e) {
      print("Erreur lors de la récupération des dates de leçons: $e");
    }
    return [];
  }
}
