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
import 'dart:io'show Platform;
import 'services/api/config.dart';
import 'services/api/gestion_user/user_api.dart'; // NOUVEAU : Import pour UserNotifier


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
    // NOUVEAU : Utilise MultiProvider pour fournir ScoreNotifier et UserNotifier
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ScoreNotifier()),
        ChangeNotifierProvider(create: (context) => UserNotifier()), // NOUVEAU : Fournit le UserNotifier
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
    // NOUVEAU : Charge les informations utilisateur au démarrage de l'application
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
                return Container();
              }
              if (snapshot.data == true) {
                return IconButton(
                  icon: const Icon(Icons.logout),
                  onPressed: () {
                    GestionToken.logout();
                    // NOUVEAU : Vide les infos utilisateur après déconnexion
                    Provider.of<UserNotifier>(context, listen: false).clearUser(); 
                    _onDestinationSelected(0); 
                    setState(() {});
                  },
                );
              }
              return IconButton(
                icon: const Icon(Icons.perm_identity),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => LoginUtilisateur()),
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
