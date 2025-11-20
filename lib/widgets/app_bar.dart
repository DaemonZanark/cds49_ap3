import 'package:flutter/material.dart';

class AppBarPrincipal extends StatefulWidget implements PreferredSizeWidget {
  final List<Widget> actions;
  const AppBarPrincipal({super.key, this.actions = const []});
  @override
  State<AppBarPrincipal> createState() => _AppBarPrincipalState();
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _AppBarPrincipalState extends State<AppBarPrincipal> {
  @override
  Widget build(BuildContext context) {
    return AppBar(
      // NOUVEAU : Utilisation de flexibleSpace pour le dégradé
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.8),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
      elevation: 4.0, // Ajoute une ombre subtile
      title: Image.asset('assets/images/logo_cds49_transparent.png', width: 50, height: 50, fit: BoxFit.contain),
      actions: <Widget>[        
        ...widget.actions,
      ],
    );
  }
}
