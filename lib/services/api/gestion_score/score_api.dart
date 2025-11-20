import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobil_cds49/models/score.dart';
import 'package:mobil_cds49/services/api/config.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

class ScoreApi {

  // Récupère TOUS les scores de l'utilisateur depuis la nouvelle API /api/scores
  static Future<List<Score>> getScoresFromServer() async {
    final token = await GestionToken.getToken();
    final userId = await GestionToken.getUserIdFromToken(); // NOUVEAU : Récupère l'ID utilisateur

    if (token == null || token.isEmpty || userId == null) {
      throw Exception('Utilisateur non authentifié ou ID utilisateur manquant');
    }

    final url = Uri.parse('${AppConfig.apiBaseUrl}/api/scores');
    
    try {
      final response = await http.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseBody = jsonDecode(response.body);
        final List<dynamic> scoreData = responseBody['data']['scores'];
        
        // Passe le userId au constructeur fromApiMap
        return scoreData.map((data) => Score.fromApiMap(data, userId: userId)).toList();
      } else {
        throw Exception('Échec de la récupération des scores depuis le serveur. Statut: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur lors de la récupération des scores depuis le serveur: $e');
    }
  }

  static Future<int> envoyerScore(int score, int nbQuestions, int? categorieId) async {
    final token = await GestionToken.getToken();
    if (token == null || token.isEmpty) {
      return 401;
    }

    final url = Uri.parse('${AppConfig.apiBaseUrl}/api/fin-test');
    final Map<String, dynamic> body = {
      'score': score,
      'nbquestions': nbQuestions,
    };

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
      return 500;
    }
  }
}
