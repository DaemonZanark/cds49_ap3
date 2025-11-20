import 'package:flutter/material.dart';
import 'package:mobil_cds49/main.dart';
import 'package:mobil_cds49/services/api/gestion_user/user_api.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';
import '../screen_signup/signup.dart';
import '../../models/user.dart';

class LoginUtilisateur extends StatefulWidget {
  const LoginUtilisateur({super.key});
  @override
  State<LoginUtilisateur> createState() => _LoginUtilisateurState();
}

class _LoginUtilisateurState extends State<LoginUtilisateur> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool isPasswordVisible = false;

  void _login() async {
    String email = emailController.text;
    String password = passwordController.text;

    if (email.isNotEmpty && password.isNotEmpty) {
      final result = await UserApi().loginUser(email, password);
      
      if (!mounted) return;

      if (result != null && result['user'] != null) {
        // Conversion des données utilisateur en objet User depuis la réponse de login
        final User userFromLogin = User.fromJson(result['user']);
        await GestionToken.saveUserId(userFromLogin.ideleve);

        // NOUVEAU : Récupération des informations complètes de l'utilisateur après connexion
        final User? fullUser = await UserApi.infoUser();
        
        // Détermine le nom à afficher, en utilisant le nom complet si disponible, sinon celui de la connexion, sinon une valeur par défaut
        final String userName = fullUser?.nomeleve ?? userFromLogin.nomeleve ?? 'Cher utilisateur'; 

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Connexion réussie ! Bienvenue $userName',
            ),
          ),
        ); 
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MyHomePage(title: 'CDS 49')),
        );
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(result?['message'] ?? 'Échec de connexion')));
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Veuillez remplir tous les champs')),
      );
    }
  }

  void _navigateToSignup() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Signup(
          onSignupSuccess: () {
            Navigator.pop(context); 
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Connexion')),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
            SizedBox(height: 20),
            TextField(
              controller: passwordController,
              obscureText: !isPasswordVisible,
              decoration: InputDecoration(
                labelText: 'Mot de passe',
                prefixIcon: Icon(Icons.lock),
                border: OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () {
                    setState(() {
                      isPasswordVisible = !isPasswordVisible;
                    });
                  },
                ),
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(onPressed: _login, child: Text('Se connecter')),
            SizedBox(height: 10),
            TextButton(
              onPressed: _navigateToSignup,
              child: Text("Pas encore de compte ? S'inscrire"),
            )
          ],
        ),
      ),
    );
  }
}
