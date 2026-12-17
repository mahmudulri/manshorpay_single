import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import '../global_controller/languages_controller.dart';

Future<void> _launchUrl(String url) async {
  final Uri uri = Uri.parse(url);

  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } else {
    throw 'Could not launch $url';
  }
}

final LanguagesController languagesController = Get.find<LanguagesController>();

void showSocialPopup(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext ctx) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
        backgroundColor: Colors.white,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Title
              Text(
                languagesController.tr("FIND_US_ON"),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                  color: Colors.black87,
                ),
              ),

              const SizedBox(height: 20),

              // Social Buttons
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _socialButton(
                    icon: const Icon(
                      Icons.telegram,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: "Telegram",
                    color: Colors.blue,
                    url: "https://t.me/username",
                  ),

                  _socialButton(
                    icon: const Icon(
                      Icons.facebook,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: "Facebook",
                    color: Colors.blueAccent,
                    url: "https://facebook.com/username",
                  ),

                  _socialButton(
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 20,
                    ),
                    label: "Instagram",
                    color: Colors.purple,
                    url: "https://instagram.com/username",
                  ),
                ],
              ),

              const SizedBox(height: 15),

              // Close Button
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  languagesController.tr("CLOSE"),
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Widget _socialButton({
  required Widget icon,
  required String label,
  required Color color,
  required String url,
}) {
  return SizedBox(
    width: 140,
    child: ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      ),
      icon: icon,
      label: Text(label, style: const TextStyle(color: Colors.white)),
      onPressed: () => _launchUrl(url),
    ),
  );
}
