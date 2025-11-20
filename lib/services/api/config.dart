//Classe pour la configuration de l'application (adresses de l'API)
// apiBaseUrlC est actuellement non fonctionnelle dans l'application et via API
// Uilisation apiBaseUrlA Fonctionnelle

/*class AppConfig {
  static const String apiBaseUrlA = "http://10.0.2.2:9000"; // Adresse IP de l'API --ici accès localhost depuis un émulateur androïd
  static const String apiBaseUrlC = "http://localhost:9000"; // Adresse IP de l'API --ici accès localhost depuis un navigateur web
}*/
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart' show rootBundle;

class AppConfig {
  static late String apiBaseUrl;
  static late String appVersion;

  static Future<void> load() async {
    //CHANGER ICI POUR PASSER EN PRODUCTION
    // final jsonString = await rootBundle.loadString('assets/env.prod.json');
    final jsonString = await rootBundle.loadString('env.prod.json');
    final Map<String, dynamic> config = jsonDecode(jsonString);

    if (kIsWeb) {
      apiBaseUrl = config['API_URL_WEB'];
    } else if (Platform.isAndroid) {
      apiBaseUrl = config['API_URL_ANDROID'];
    } else if (Platform.isIOS) {
      apiBaseUrl = config['API_URL_IOS'];
    } else {
      apiBaseUrl = config['API_URL_WEB'];
    }


    appVersion = config['APP_VERSION'] ?? '1.0.0';
  }

}

