import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class PhoneCaller {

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

}