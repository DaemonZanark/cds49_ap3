import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobil_cds49/services/api/gestion_user/user_api.dart';

class Accueil extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const Accueil({super.key, this.onNavigate});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {  
  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              'CDS 49 - Chevrollier Driving School',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: 20),
            
            FutureBuilder<DateTime?>(
              future: UserApi.getProchaineLecon(),
              builder: (context, snapshot) {
                return AnimatedOpacity(
                  duration: const Duration(milliseconds: 500),
                  opacity: snapshot.connectionState == ConnectionState.done ? 1.0 : 0.0,
                  child: Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor.withOpacity(0.1),
                            Theme.of(context).cardColor,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: _buildLessonContent(snapshot),
                      ),
                    ),
                  ),
                );
              },
            ),
            
            const SizedBox(height: 20),
            
            // CORRIGÉ : L'image s'adapte maintenant à la largeur de l'écran sans être coupée
            ClipRRect(
              borderRadius: BorderRadius.circular(15.0),
              child: Image.asset(
                'assets/images/header.png',
                fit: BoxFit.fitWidth, // S'assure que toute la largeur est utilisée, hauteur proportionnelle
                // La largeur et la hauteur fixes ont été retirées pour permettre l'adaptation
              ),
            ),            
          ],
        ),
    );
  }

  Widget _buildLessonContent(AsyncSnapshot<DateTime?> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const Center(child: CircularProgressIndicator());
    } else if (snapshot.hasError) {
      return const Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red, size: 30),
          SizedBox(width: 10),
          Expanded(child: Text("Erreur de chargement.", style: TextStyle(color: Colors.red, fontSize: 16))),
        ],
      );
    } else if (snapshot.hasData && snapshot.data != null) {
      final prochaineLecon = snapshot.data!;
      final formattedDate = DateFormat('EEEE d MMMM y \'à\' HH:mm', 'fr_FR').format(prochaineLecon.toLocal());
      return Row(
        children: [
          const Icon(Icons.calendar_today_outlined, size: 40, color: Colors.blueAccent),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Prochaine Leçon",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Theme.of(context).textTheme.bodyLarge?.color),
                ),
                const SizedBox(height: 8),
                Text(
                  formattedDate,
                  style: TextStyle(fontSize: 18, color: Theme.of(context).textTheme.bodyMedium?.color),
                ),
              ],
            ),
          ),
        ],
      );
    } else {
      return const Row(
        children: [
          Icon(Icons.event_busy_outlined, size: 40, color: Colors.grey),
          SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Prochaine Leçon",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  "Aucune leçon à venir.",
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ],
      );
    }
  }
}
