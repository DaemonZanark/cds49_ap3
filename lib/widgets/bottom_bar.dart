import 'package:flutter/material.dart';
import 'package:mobil_cds49/services/gestion_token/token.dart';

class BottomNavbar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onDestinationSelected;

  const BottomNavbar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
  });

  // Cette vérification est maintenant gérée dans main.dart, on peut simplifier ici.
  // La fonction est conservée pour la compatibilité mais appelle directement onDestinationSelected.
  Future<void> _handleNavigation(BuildContext context, int index) async {
    onDestinationSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    // Construction de la barre de navigation 
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: (index) => _handleNavigation(context, index),
      labelBehavior: NavigationDestinationLabelBehavior.onlyShowSelected,
      destinations: const [
        NavigationDestination(
          selectedIcon: Icon(Icons.home),
          icon: Icon(Icons.home_outlined),
          label: 'Accueil',
        ),
        NavigationDestination(
          selectedIcon: Icon(Icons.question_mark),
          icon: Icon(Icons.question_mark_outlined),
          label: 'QCM',
        ),
        // CORRIGÉ : Utilisation de l'icône leaderboard pour les scores
        NavigationDestination(
          selectedIcon: Icon(Icons.leaderboard),
          icon: Icon(Icons.leaderboard_outlined),
          label: 'Scores',
        ),
        NavigationDestination(
          selectedIcon: Icon(Icons.contact_mail),
          icon: Icon(Icons.contact_mail_outlined),
          label: 'Contact',
        ),
        NavigationDestination(
          selectedIcon: Icon(Icons.settings),
          icon: Icon(Icons.settings_outlined),
          label: 'Paramètres',
        ),
      ],
    );
  }
}
