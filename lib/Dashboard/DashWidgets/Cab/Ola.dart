import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class OlaCard extends StatelessWidget {
  const OlaCard({Key? key}) : super(key: key);

  _openOla() async {
    const String olaPackageName = 'com.olacabs.customer';
    const String playStoreUrl =
        'https://play.google.com/store/apps/details?id=$olaPackageName&gl=US';

    // Simple URL launch approach - opens Play Store or app if installed
    final Uri url = Uri.parse(playStoreUrl);
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20),
      child: Column(
        children: [
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
            child: InkWell(
              onTap: () {
                _openOla();
                // Navigator.of(context).push(MaterialPageRoute(builder: (context) => Detection()));
              },
              child: Container(
                height: 50,
                width: 50,
                child: Center(child: Image.asset("assets/ola.png", height: 32)),
              ),
            ),
          ),
          Text("Ola"),
        ],
      ),
    );
  }
}
