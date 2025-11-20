import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class Contact extends StatefulWidget {
  final void Function(Widget)? onNavigate;
  const Contact({super.key, this.onNavigate});

  @override
  State<Contact> createState() => _ContactState();
}

class _ContactState extends State<Contact> {
  bool _isMapInteracting = false;

  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      throw 'Impossible de lancer $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    const String cdsPhoneNumber = '+33123456789';
    const String cdsEmail = 'cds49@chevrollier-driving-school.fr';
    const String cdsWebsite = 'http://192.168.101.10';
    const String cdsAddress = '5 Rue Adrien Recouvreur\n49000 Angers, France';
    final LatLng autoEcoleLocation = LatLng(47.46333, -0.55145);

    final List<Map<String, String>> horairesSemaine = [
      {'jour': 'Lundi', 'heures': '9:00 - 18:00'},
      {'jour': 'Mardi', 'heures': '9:00 - 18:00'},
      {'jour': 'Mercredi', 'heures': '9:00 - 18:00'},
      {'jour': 'Jeudi', 'heures': '9:00 - 18:00'},
      {'jour': 'Vendredi', 'heures': '9:00 - 20:00'},
      {'jour': 'Samedi', 'heures': '10:00 - 13:00'},
      {'jour': 'Dimanche', 'heures': 'Fermé'},
    ];

    return SingleChildScrollView(
      physics: _isMapInteracting ? const NeverScrollableScrollPhysics() : null,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Informations de Contact', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 15),
                    ListTile(
                      leading: const Icon(Icons.location_on_outlined, color: Colors.blueAccent),
                      title: const Text(cdsAddress),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.phone_outlined, color: Colors.green),
                      title: const Text('+33 1 23 45 67 89'),
                      onTap: () => _launchURL('tel:$cdsPhoneNumber'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.email_outlined, color: Colors.orange),
                      title: const Text(cdsEmail),
                      onTap: () => _launchURL('mailto:$cdsEmail'),
                    ),
                    const Divider(),
                    ListTile(
                      leading: const Icon(Icons.web_outlined, color: Colors.purple),
                      title: const Text("cds49-chevrollier.fr"),
                      onTap: () => _launchURL(cdsWebsite),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Horaires d\'ouverture', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    ...horairesSemaine.map((horaire) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(horaire['jour']!, style: const TextStyle(fontWeight: FontWeight.w500)),
                          Text(horaire['heures']!),
                        ],
                      ),
                    )).toList(),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              clipBehavior: Clip.antiAlias,
              child: SizedBox(
                height: 250,
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: autoEcoleLocation,
                    initialZoom: 16.0,
                    onPointerDown: (_, __) => setState(() => _isMapInteracting = true),
                    onPointerUp: (_, __) => setState(() => _isMapInteracting = false),
                    onPointerCancel: (_, __) => setState(() => _isMapInteracting = false),
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                      subdomains: ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 80.0,
                          height: 80.0,
                          point: autoEcoleLocation,
                          alignment: Alignment.topCenter,
                          child: const Icon(
                            Icons.location_on,
                            color: Colors.red,
                            size: 40.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
