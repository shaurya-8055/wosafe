import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phone_direct_caller/flutter_phone_direct_caller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wosafe/Dashboard/DashWidgets/SafeHome.dart';
import 'package:wosafe/Dashboard/DashWidgets/Scream.dart';
import 'package:wosafe/Fake%20call/fake.dart';
import 'package:wosafe/HiddenCamera/spy_check.dart';
import 'package:wosafe/SelfDefence/ho.dart';
import 'package:wosafe/SwipeButton.dart';
import 'package:wosafe/blog/blog_screen.dart';
import 'package:wosafe/plate/plate_screen.dart';
import 'package:wosafe/theme.dart';

// (name, number to dial, number as shown, tint, ink, icon)
const _helplines = [
  ("Women in distress", "1091", "1091", W.blush, W.coral, "assets/women.png"),
  ("Emergency", "112", "112", W.lavender, W.lavenderDeep, "assets/icons/alert1.png"),
  ("Mahila helpline", "181", "181", W.peach, W.peachDeep, "assets/icons/phone.png"),
  ("Cyber crime", "1930", "1930", W.sky, W.skyDeep, "assets/spy.png"),
  ("Ambulance", "102", "102", W.mint, W.mintDeep, "assets/ambulance.png"),
  ("Fire brigade", "101", "101", W.butter, W.butterDeep, "assets/flame.png"),
];

class Home extends StatefulWidget {
  const Home({Key? key}) : super(key: key);

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  final player = AudioPlayer();
  bool sirenOn = false;

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  void _toggleSiren() {
    sirenOn ? player.stop() : player.play(AssetSource('emergency.mp3'));
    player.setReleaseMode(ReleaseMode.loop);
    setState(() => sirenOn = !sirenOn);
  }

  void _push(Widget page) =>
      Navigator.push(context, CupertinoPageRoute(builder: (_) => page));

  Future<void> _openMap(String query) async {
    final ok = await launchUrl(
      Uri.parse('https://www.google.com/maps/search/?api=1&query=$query'),
      mode: LaunchMode.externalApplication,
    );
    if (!ok) toast("Couldn't open Maps. Call 112 if urgent.", bad: true);
  }

  Future<void> _openStore(String package) => launchUrl(
    Uri.parse('https://play.google.com/store/apps/details?id=$package'),
    mode: LaunchMode.externalApplication,
  );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        // Greeting
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Welcome to wosafe",
                style: TextStyle(color: W.inkSoft, fontSize: 15),
              ),
              const SizedBox(height: 2),
              Text("Stay safe today", style: W.display(27)),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Siren
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Tile(
            color: sirenOn ? W.coral : W.blush,
            onTap: _toggleSiren,
            padding: const EdgeInsets.fromLTRB(14, 14, 20, 14),
            child: Row(
              children: [
                const IconBadge("assets/siren.png", size: 52),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sirenOn ? "Siren is playing" : "Danger siren",
                        style: W.display(
                          19,
                          color: sirenOn ? Colors.white : W.ink,
                        ),
                      ),
                      Text(
                        sirenOn
                            ? "Tap to stop"
                            : "Plays a loud alarm to draw attention",
                        style: TextStyle(
                          fontSize: 13.5,
                          color: sirenOn ? Colors.white : W.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  sirenOn ? Icons.stop_rounded : Icons.volume_up_rounded,
                  color: sirenOn ? Colors.white : W.coral,
                  size: 28,
                ),
              ],
            ),
          ),
        ),

        // Helplines
        const SectionTitle("Call for help", hint: "One tap dials the number"),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              for (final h in _helplines)
                Tile(
                  color: h.$4,
                  onTap: () => FlutterPhoneDirectCaller.callNumber(h.$2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      IconBadge(h.$6, size: 40),
                      const Spacer(),
                      Text(h.$3, style: W.display(30, color: h.$5)),
                      Text(
                        h.$1,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        // Alerts
        const SectionTitle(
          "Auto alerts",
          hint: "Work while wosafe is open",
        ),
        const Scream(),
        const SafeHome(),

        // Tools
        const SectionTitle("Safety tools"),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              _tool("Fake call", "Get a pretend call to leave a situation",
                  "assets/call.png", W.lavender, () => _push(Fake())),
              _tool("Spy camera check", "4 quick checks for hidden cameras",
                  "assets/camera.png", W.mint, () => _push(const SpyCheckScreen())),
              _tool("Cab number plate", "Read a cab's plate and text it to your contacts",
                  "", W.sky, () => _push(const PlateScreen()),
                  glyph: Icons.local_taxi_rounded),
              _tool("Self defence", "Short videos of moves that work",
                  "assets/self.png", W.peach, () => _push(Ho())),
              _tool(
                "Report to NCW",
                "File a complaint with the National Commission for Women",
                "assets/indian.png",
                W.butter,
                () => launchUrl(
                  Uri.parse(
                    "https://ncwapps.nic.in/onlinecomplaintsv2/frmInstructions.aspx",
                  ),
                  mode: LaunchMode.externalApplication,
                ),
              ),
            ],
          ),
        ),

        // Nearby
        const SectionTitle("Nearby places", hint: "Opens in Google Maps"),
        _chips([
          ("Police", "assets/police-badge.png", () => _openMap("Police stations near me")),
          ("Hospitals", "assets/hospital.png", () => _openMap("Hospitals near me")),
          ("Pharmacies", "assets/pharmacy.png", () => _openMap("Pharmacies near me")),
          ("Bus stops", "assets/bus-stop.png", () => _openMap("Bus stations near me")),
        ]),

        const SectionTitle("Book a cab"),
        _chips([
          ("Uber", "assets/uber.png", () => _openStore("com.ubercab")),
          ("Ola", "assets/ola.png", () => _openStore("com.olacabs.customer")),
          ("Rapido", "assets/rapido.png", () => _openStore("com.rapido.passenger")),
        ]),

        // Reading
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 28, 8, 12),
          child: Row(
            children: [
              Expanded(child: Text("Articles", style: W.display(21))),
              TextButton(
                onPressed: () => _push(const BlogScreen()),
                child: const Text("See all"),
              ),
            ],
          ),
        ),
        const BlogPreview(),
        const SizedBox(height: 16),
        const SwipeButtonDemo(
          pageRoute: "/fifth",
          buttonTitle: "Swipe to call the NCW helpline",
        ),
      ],
    );
  }

  Widget _tool(
    String title,
    String hint,
    String icon,
    Color color,
    VoidCallback onTap, {
    IconData? glyph, // Material icon in place of a PNG [icon]
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tile(
        color: color,
        onTap: onTap,
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            glyph == null
                ? IconBadge(icon, size: 46)
                : Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.75),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(glyph, color: W.skyDeep, size: 26),
                  ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    hint,
                    style: const TextStyle(color: W.inkSoft, fontSize: 13.5),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, color: W.inkSoft),
          ],
        ),
      ),
    );
  }

  Widget _chips(List<(String, String, VoidCallback)> items) {
    return SizedBox(
      height: 48,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final (label, icon, onTap) = items[i];
          return Material(
            color: Colors.white,
            shape: const StadiumBorder(side: BorderSide(color: W.line)),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 18, 0),
                child: Row(
                  children: [
                    IconBadge(icon, size: 32),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
