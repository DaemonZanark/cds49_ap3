import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobil_cds49/services/api/config.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

class ScoreApi {
  // Envoie le score, le nombre de questions et l'ID de catégorie (optionnel) à l'API
  static Future<int> envoyerScore(int score, int nbQuestions, int? categorieId) async {  
    final token = await GestionToken.getToken(); 
    if (token == null || token.isEmpty) {
      return 401; // Non autorisé, utilisateur non connecté ou token manquant
    }

    final url = Uri.parse('${AppConfig.apiBaseUrl}/api/fin-test');  
    
    // Préparation du corps de la requête
    final Map<String, dynamic> body = {
      'score': score,
      'nbquestions': nbQuestions,
    };

    // Ajoute l'ID de la catégorie seulement s'il n'est pas nul
    if (categorieId != null) {
      body['categorieId'] = categorieId;
    }

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );
      
      return response.statusCode; 
            
    } catch (e) {
      return 500; // Erreur de connexion ou autre problème
    }  
  }
}