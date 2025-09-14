
import 'package:flutter/material.dart';
import '../../models/phonecaller.dart';

// Ecran d'accueil de l'application
class Contact extends StatelessWidget {
  final void Function(Widget)? onNavigate;
  const Contact({super.key, this.onNavigate});


  @override
  Widget build(BuildContext context) {
    // TODO: implement build

    final String cdsPhoneNumber = '+33 1 23 45 67 89';
    final String cdsName = 'CDS49 auto-école';

    return Scaffold(
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: ListView(
          children: <Widget>[
            Text(
              'Nous Contacter',
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            Text(
              'Qui sommes nous ?',
              style: TextStyle(fontSize: 20),
              textAlign: TextAlign.left,
            ),
            Text(
                "L'auto-école Chevrollier Driving School 49 (CDS 49) vous accompagne"
                    " dans l'apprentissage de la conduite.\nNous mettons à votre disposition"
                    " des moniteurs expérimentés et une pédagogie adaptée à chacun pour vous mener "
                    "vers la réussite de votre permis de conduire.",
            ),
            ListTile(
              subtitle: Text("- Forfait 20 heures\n- Forfait 25 heures\n- Leçon de perfectionnement"),
            ),
            const Divider(),
            Container(
              margin: EdgeInsets.symmetric(vertical: 1.0),
              padding: EdgeInsets.symmetric(vertical: 1.0),
              child: Column(
                children: <Widget>[
                  Padding(
                      padding: EdgeInsets.only(left: 16.0, right: 16.0),
                      child: Text( "Contact", style: TextStyle(fontSize: 20))
                  ),
                  ListTile(
                    leading: Icon(Icons.house, size: 20),
                    title: Text("5 Rue Adrien Recouvreur\n49000 Angers, France",
                        style: TextStyle(fontWeight: FontWeight.normal, fontSize: 15)),
                  ),
                  ListTile(
                    leading: Icon(Icons.phone, size: 20),
                    title: Text(cdsPhoneNumber, style: TextStyle(fontWeight: FontWeight.normal, fontSize: 15)),
                    onTap: () {
                      PhoneCaller.showCall(context, cdsName, cdsPhoneNumber);
                    },
                  ),
                  ListTile(
                    leading: Icon(Icons.mail, size: 20),
                    title: Text("cds49@chevrollier-driving-school.fr", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 15)),
                  ),
                  ListTile(
                    leading: Icon(Icons.web, size: 20),
                    title: Text("cds49.fr", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 15)),
                  ),
                  ListTile(
                    leading: Icon(Icons.schedule, size: 20),
                    title: Text("08 - 18H", style: TextStyle(fontWeight: FontWeight.normal, fontSize: 15)),
                  ),
                ],
              )
            ),
            const Divider(),

          ],
        ),
      ),
    );
  }

}
