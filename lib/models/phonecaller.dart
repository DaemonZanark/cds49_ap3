import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneCaller {

  // Methode permettant d'appeller un destinataire
  static Future<void> makeCall(String phoneNumber, {BuildContext? context}) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    try {
      await launchUrl(launchUri);
    } on Exception catch (err){
      if (context != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("Error: $err"))
        );
      }
    }
  }

  // Methode de confirmation d'un appel
  static Future<void> showCall(
      BuildContext context,String nameDestinator, String phoneNumber) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext dialogContext) {

        return AlertDialog(
          title: Text('Confirmer l\'appel'),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Voulez-vous vraiment appeler $nameDestinator ?'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Annuler'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
              },
            ),
            TextButton(
              child: const Text('Appeler'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                PhoneCaller.makeCall(phoneNumber, context: context);
              },
            ),
          ],
        );
      },
    );
  }


}