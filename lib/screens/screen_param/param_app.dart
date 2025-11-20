import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // NOUVEAU : Import pour Provider
import 'package:mobil_cds49/models/user.dart';
import 'package:mobil_cds49/services/api/gestion_user/user_api.dart'; // NOUVEAU : Import pour UserNotifier
import 'package:mobil_cds49/services/theme/gestion_theme.dart';


class ParamApp extends StatefulWidget {
  const ParamApp({super.key});

  @override
  State<ParamApp> createState() => _ParamAppState();
}

class _ParamAppState extends State<ParamApp> {
  bool light = false;
  
  @override
  void initState() {
    super.initState();
    // NOUVEAU : Charger l'utilisateur via le notifier au cas où il ne l'aurait pas été
    // ou pour rafraîchir si nécessaire (ex: après une longue période d'inactivité)
    Provider.of<UserNotifier>(context, listen: false).loadUser();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: double.infinity,
      child: Column(
        children: <Widget>[          
          Expanded(
            child: ListView(
              children: [ 
                 Card(
                  margin: const EdgeInsets.all(12),
                  child: 
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                        Text(light ? 'Passer en mode clair' : 'Passer en mode sombre',
                        style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),),
                        const SizedBox(height: 8),
                        Center(
                          child : Switch(
                            value: light, 
                            onChanged: (bool value) {
                              setState(() {
                                light = value;
                              });
                              themeController.toggleTheme();
                            },
                          ),
                        ),
                    ],
                    ),
                  ),
                ),      
                // NOUVEAU : Utilisation de Consumer pour écouter UserNotifier
                Consumer<UserNotifier>(
                  builder: (context, userNotifier, child) {
                    if (userNotifier.isLoading) {
                      return const Card(
                        margin: EdgeInsets.all(12),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Center(child: CircularProgressIndicator()),
                        ),
                      );
                    } else if (userNotifier.errorMessage != null) {
                      return Card(
                        margin: const EdgeInsets.all(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text("Erreur: ${userNotifier.errorMessage}", style: const TextStyle(color: Colors.red)),
                        ),
                      );
                    } else if (userNotifier.user == null) {
                      return const Card(
                        margin: EdgeInsets.all(12),
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: Text("Non connecté. Veuillez vous connecter pour voir vos informations."),
                        ),
                      );
                    } else {
                      final User userInfo = userNotifier.user!;
                      return Card(
                        margin: const EdgeInsets.all(12),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Informations utilisateur',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text('Prénom : ${userInfo.prenomeleve ?? "Non renseigné"}'),
                                Text('Nom : ${userInfo.nomeleve ?? "Non renseigné" }'),
                                Text('Email: ${userInfo.emaileleve ?? "Non renseigné"}'),
                                Text('Date de naissance : ${userInfo.datenaissanceeleve ?? "Non renseigné"}')
                              ],
                            ),
                        ),
                      );
                    }
                  },
                ),           
              ],
            ),
          ),
          
        ],
      ),
    );
  }
}
