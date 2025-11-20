import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'package:mobil_cds49/screens/screen_contact/contact.dart';
import 'package:mobil_cds49/screens/screen_login/log_user.dart';
import 'package:mobil_cds49/screens/screen_score/score.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';
import 'package:mobil_cds49/services/theme/generer_theme.dart';
import 'package:mobil_cds49/services/theme/gestion_theme.dart';
import 'package:mobil_cds49/screens/screen_accueil/accueil.dart';
import 'package:mobil_cds49/screens/screen_param/param_app.dart';
import 'package:mobil_cds49/screens/screen_qcm/gestionqcm.dart';
import 'package:mobil_cds49/widgets/app_bar.dart';
import 'package:mobil_cds49/widgets/bottom_bar.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io' show Platform;
import 'services/api/config.dart';
import 'services/api/gestion_user/user_api.dart';
import 'models/user.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await AppConfig.load();
  List<ThemeData> listtheme = await loadDataBeforeRunningApp();
  runApp(MyApp(lightTheme: listtheme[0], darkTheme: listtheme[1]));
}

Future<List<ThemeData>> loadDataBeforeRunningApp() async {
  final lightThemeStr = await rootBundle.loadString('assets/theme/cds49_light.json');
  final darkThemeStr = await rootBundle.loadString('assets/theme/cds49_night.json');
  final lightThemeJson = jsonDecode(lightThemeStr);
  final darkThemeJson = jsonDecode(darkThemeStr);
  final lightTheme = GenererTheme.buildThemeFromJson(lightThemeJson);
  final darkTheme = GenererTheme.buildThemeFromJson(darkThemeJson);
  return [lightTheme, darkTheme];
}

class MyApp extends StatelessWidget {
  final ThemeData lightTheme;
  final ThemeData darkTheme;
  const MyApp({super.key, required this.lightTheme, required this.darkTheme});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ScoreNotifier()),
        ChangeNotifierProvider(create: (context) => UserNotifier()),
      ],
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: themeController,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'CDS 49',
            debugShowCheckedModeBanner: false,
            theme: lightTheme,
            darkTheme: darkTheme,
            themeMode: themeMode,
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [
              Locale('en', ''),
              Locale('fr', ''),
            ],
            home: const MyHomePage(title: 'CDS 49'),
          );
        },
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int currentPageIndex = 0;
  Widget? currentBody;

  @override
  void initState() {
    super.initState();
    currentBody = Accueil(onNavigate: afficherNouvellePage);
    Provider.of<UserNotifier>(context, listen: false).loadUser();
  }

  void afficherNouvellePage(Widget nouvellePage) {
    setState(() {
      currentBody = nouvellePage;
    });
  }

  Future<void> _onDestinationSelected(int index) async {
    if (index == 1 || index == 2) {
      final autorise = await GestionToken.isLogged();
      if (!autorise && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Veuillez vous connecter pour accéder à cette page')),
        );
        return;
      }
    }

    setState(() {
      currentPageIndex = index;
      switch (index) {
        case 0:
          currentBody = Accueil(onNavigate: afficherNouvellePage);
          break;
        case 1:
          currentBody = CodeQCM(onNavigate: afficherNouvellePage);
          break;
        case 2:
          currentBody = Score(onNavigate: afficherNouvellePage);
          break;
        case 3:
          currentBody = Contact(onNavigate: afficherNouvellePage);
          break;
        case 4:
          currentBody = const ParamApp();
          break;
        default:
          currentBody = const Center(child: Text('Page introuvable'));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarPrincipal(
        actions: <Widget>[
          FutureBuilder<bool>(
            future: GestionToken.isLogged(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(width: 48);
              }
              if (snapshot.data == true) {
                return Consumer<UserNotifier>(
                  builder: (context, userNotifier, child) {
                    final user = userNotifier.user;
                    String initials = user?.prenomeleve?.substring(0, 1) ?? '';
                    initials += user?.nomeleve?.substring(0, 1) ?? '';
                    
                    return Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: PopupMenuButton(
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'logout',
                            child: Text('Déconnexion'),
                          ),
                        ],
                        onSelected: (value) {
                          if (value == 'logout') {
                            GestionToken.logout();
                            Provider.of<UserNotifier>(context, listen: false).clearUser(); 
                            _onDestinationSelected(0); 
                            setState(() {});
                          }
                        },
                        // CORRIGÉ : Le child est maintenant un Row avec l'avatar et une icône
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Theme.of(context).primaryColor,
                              child: Text(
                                initials.isNotEmpty ? initials.toUpperCase() : '?',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                            const Icon(Icons.arrow_drop_down, color: Colors.white),
                          ],
                        ),
                      ),
                    );
                  },
                );
              }
              return IconButton(
                icon: const Icon(Icons.login),
                tooltip: 'Se connecter',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const LoginUtilisateur()),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: currentBody ?? const Center(child: Text('Page introuvable')),
      ),
      bottomNavigationBar: BottomNavbar(
        currentIndex: currentPageIndex,
        onDestinationSelected: _onDestinationSelected,
      ),
    );
  }
}
