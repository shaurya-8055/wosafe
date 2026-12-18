import 'package:flutter/material.dart';
import 'package:wosafe/theme.dart';

class AboutCard extends StatelessWidget {
  final String? title;
  final String? subtitle;
  final String? desc;
  final String? asset;
  final Color color;
  const AboutCard({
    super.key,
    this.asset,
    this.desc,
    this.subtitle,
    this.title,
    this.color = W.lavender,
  });

  @override
  Widget build(BuildContext context) {
    return Tile(
      color: color,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 88,
            height: 88,
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: ClipOval(
              child: Image.asset(
                "assets/${asset ?? 'about'}.png",
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(title ?? "", style: W.display(22)),
          if (subtitle != null)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                subtitle!,
                style: const TextStyle(color: W.inkSoft, fontSize: 14),
              ),
            ),
          if (desc != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(desc!, style: const TextStyle(height: 1.5)),
            ),
        ],
      ),
    );
  }
}
