import 'package:flutter/material.dart';
import 'package:wosafe/Dashboard/Settings/AboutCard.dart';
import 'package:wosafe/theme.dart';

class AboutUs extends StatelessWidget {
  const AboutUs({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text("About", style: W.display(28)),
          const SizedBox(height: 20),
          const AboutCard(
            asset: "wosafe_logo",
            desc:
                """wosafe is a vigilant mobile application that enables the user to stay connected with the ones who care! It gives the user an option to share live location to concerned people through SOS alerts and enables the user to access emergency services. Be a witness of the unfortunate occurring incident and call for help. It is your personal companion.""",
            subtitle: "You deserve to be safe!",
            title: "wosafe",
          ),
          const SizedBox(height: 16),
          const AboutCard(
            desc: "Shaurya Shakya",
            asset: "about",
            subtitle: "Made with ❤️ for her!",
            title: "wosafe team",
            color: W.blush,
          ),
          const SizedBox(height: 16),
          Tile(
            color: W.mint,
            onTap: () => showLicences(context),
            child: const Row(
              children: [
                IconBadge("assets/card.png"),
                SizedBox(width: 14),
                Expanded(
                  child: Text(
                    "Licences",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: W.inkSoft),
              ],
            ),
          ),
          const SizedBox(height: 40),
          const Center(
            child: Text(
              "© 2022 Shaurya Shakya, all rights reserved.",
              style: TextStyle(color: W.inkSoft, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  showLicences(context) {
    showAboutDialog(
      context: context,
      applicationVersion: "1.0.0",
      applicationIcon: Image.asset("assets/wosafe_logo.png", height: 40),
      applicationName: "wosafe - Women Safety",
      applicationLegalese:
          "wosafe is providing with a solution to female’s problems, an entirely userfriendly app and a need of the hour, aiming to connect you to the ones who care for you!",
    );
  }
}
