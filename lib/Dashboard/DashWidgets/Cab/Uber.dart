import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class UberCard extends StatelessWidget {
  const UberCard({Key? key}) : super(key: key);

  _openUber() async {
    // Simple URL launch approach - opens Play Store or app if installed
    const String dt = "market://details?id=com.ubercab";
    final Uri url = Uri.parse(dt);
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
                _openUber();
              },
              child: Container(
                height: 50,
                width: 50,
                child: Center(
                  child: Image.asset("assets/uber.png", height: 32),
                ),
              ),
            ),
          ),
          Text("Uber"),
        ],
      ),
    );
  }
}
