import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:mobil_cds49/services/api/config.dart';

import '../../../models/categorie.dart';

class CategorieApi {

  /// Permet de récupérer les questions d'un QCM
  Future<List<Categorie>> getCategorie() async {
    final response = await http.get(Uri.parse('${AppConfig.apiBaseUrl}/api/categorie'));

    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      final List<dynamic>  listeCategorie = jsonData['data'];
      return listeCategorie.map((item) => Categorie.fromJson(item)).toList();
    } else {
      throw Exception('Erreur lors de la récupération des questions');
    }
  }


}