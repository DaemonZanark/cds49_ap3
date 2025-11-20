import 'package:flutter/material.dart';
import 'package:mobil_cds49/main.dart';
import 'package:mobil_cds49/screens/screen_login/log_user.dart';
import 'package:provider/provider.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:mobil_cds49/models/user.dart';
import 'package:mobil_cds49/services/api/gestion_user/user_api.dart';
import 'package:mobil_cds49/services/api/gestion_categorie/categorie_api.dart'; // NOUVEAU
import 'package:mobil_cds49/services/gestion_token/token.dart';
import 'package:mobil_cds49/services/theme/gestion_theme.dart';
import 'package:mobil_cds49/services/pdf_generator.dart';
import 'package:mobil_cds49/services/database_service.dart';


class ParamApp extends StatefulWidget {
  const ParamApp({super.key});

  @override
  State<ParamApp> createState() => _ParamAppState();
}

class _ParamAppState extends State<ParamApp> {
  String _appVersion = '';
  bool _isGeneratingPdf = false;

  @override
  void initState() {
    super.initState();
    Provider.of<UserNotifier>(context, listen: false).loadUser();
    _initPackageInfo();
  }

  Future<void> _initPackageInfo() async {
    final info = await PackageInfo.fromPlatform();
    setState(() {
      _appVersion = 'Version ${info.version} (${info.buildNumber})';
    });
  }

  Future<void> _generateAndShowPdf() async {
    setState(() {
      _isGeneratingPdf = true;
    });

    try {
      final user = Provider.of<UserNotifier>(context, listen: false).user;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Veuillez vous connecter pour générer le rapport.')));
        return;
      }

      // 1. Récupérer toutes les données nécessaires
      final scores = await DatabaseService.instance.getScores(user.ideleve);
      final lessons = await UserApi.getAllLessons();
      final categories = await CategorieApi().getCategorie(); // NOUVEAU

      // 2. Passer TOUTES les données au générateur de PDF
      await PdfGenerator.generateAndShowPdf(user, scores, lessons, categories);

    } catch (e) {
      print("Erreur lors de la génération du PDF: $e");
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Erreur lors de la génération du PDF.')));
    } finally {
      setState(() {
        _isGeneratingPdf = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Text('Apparence', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          Card(
            elevation: 4,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: ListTile(
              leading: const Icon(Icons.brightness_6_outlined),
              title: const Text('Mode Sombre'),
              trailing: Switch(
                value: isDarkMode,
                onChanged: (bool value) {
                  themeController.toggleTheme();
                },
              ),
            ),
          ),
          const SizedBox(height: 24),

          const Text('Mon Compte', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.grey)),
          Consumer<UserNotifier>(
            builder: (context, userNotifier, child) {
              if (userNotifier.isLoading) {
                return const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                );
              } else if (userNotifier.user == null) {
                return Card(
                  child: ListTile(
                    title: const Text('Non connecté'),
                    subtitle: const Text('Cliquez ici pour vous connecter.'),
                    leading: const Icon(Icons.person_off_outlined, color: Colors.redAccent),
                    onTap: () {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => const LoginUtilisateur()));
                    },
                  ),
                );
              } else {
                final User userInfo = userNotifier.user!;
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.person_outline),
                        title: const Text('Nom'),
                        subtitle: Text('${userInfo.prenomeleve ?? ""} ${userInfo.nomeleve ?? "Non renseigné"}'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.email_outlined),
                        title: const Text('Email'),
                        subtitle: Text(userInfo.emaileleve ?? 'Non renseigné'),
                      ),
                      const Divider(height: 1, indent: 16, endIndent: 16),
                      ListTile(
                        leading: const Icon(Icons.cake_outlined),
                        title: const Text('Date de naissance'),
                        subtitle: Text(userInfo.datenaissanceeleve ?? 'Non renseigné'),
                      ),
                    ],
                  ),
                );
              }
            },
          ),
          const SizedBox(height: 24),

          Consumer<UserNotifier>(
            builder: (context, userNotifier, child) {
              if (userNotifier.user != null) {
                return Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: const Icon(Icons.download_for_offline_outlined, color: Colors.blueAccent),
                    title: const Text('Télécharger mes données'),
                    subtitle: const Text('Générer un PDF avec vos scores et leçons.'),
                    trailing: _isGeneratingPdf ? const CircularProgressIndicator() : const Icon(Icons.chevron_right),
                    onTap: _isGeneratingPdf ? null : _generateAndShowPdf,
                  ),
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
          const SizedBox(height: 32),

          Consumer<UserNotifier>(
            builder: (context, userNotifier, child) {
              if (userNotifier.user != null) {
                return Center(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent.withOpacity(0.1),
                      foregroundColor: Colors.redAccent,
                      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                    ),
                    onPressed: () {
                      GestionToken.logout();
                      userNotifier.clearUser();
                       Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (context) => const MyHomePage(title: 'CDS 49')),
                        (Route<dynamic> route) => false,
                      );
                    },
                    icon: const Icon(Icons.logout),
                    label: const Text('Déconnexion', style: TextStyle(fontSize: 16)),
                  ),
                );
              } else {
                return const SizedBox.shrink();
              }
            },
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              _appVersion,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
