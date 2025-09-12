import 'package:flutter/material.dart';

// Ecran d'accueil de l'application
class Contact extends StatelessWidget {
  final void Function(Widget)? onNavigate;
  const Contact({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    // TODO: implement build
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: ListView(
        children: [
          Text(
            'Nous Contacter',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center
          ),
        ],
      ),
    );
  }

}
