import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/Dashboard/ContactScreens/phonebook_view.dart';
import 'package:wosafe/theme.dart';

const _tints = [
  (W.lavender, W.lavenderDeep),
  (W.mint, W.mintDeep),
  (W.peach, W.peachDeep),
  (W.sky, W.skyDeep),
  (W.butter, W.butterDeep),
];

class MyContactsScreen extends StatefulWidget {
  const MyContactsScreen({Key? key}) : super(key: key);

  @override
  State<MyContactsScreen> createState() => _MyContactsScreenState();
}

class _MyContactsScreenState extends State<MyContactsScreen> {
  List<String>? contacts;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) setState(() => contacts = prefs.getStringList("numbers") ?? []);
  }

  Future<void> _remove(String entry, String name) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: W.canvas,
        title: Text("Remove $name?", style: W.display(20)),
        content: const Text("They won't get your SOS alerts anymore."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("Keep"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: W.coral),
            child: const Text("Remove"),
          ),
        ],
      ),
    );
    if (ok != true) return;
    final next = [...contacts!]..remove(entry);
    (await SharedPreferences.getInstance()).setStringList("numbers", next);
    setState(() => contacts = next);
    toast("$name removed");
  }

  Future<void> _add() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PhoneBook()),
    );
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final list = contacts;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text("SOS contacts", style: W.display(28)),
        const SizedBox(height: 4),
        const Text(
          "These people get a text with your location when you send an SOS.",
          style: TextStyle(color: W.inkSoft, fontSize: 14.5, height: 1.4),
        ),
        const SizedBox(height: 20),
        if (list == null)
          const Center(child: CircularProgressIndicator())
        else if (list.isEmpty)
          Tile(
            color: W.blush,
            padding: const EdgeInsets.all(22),
            child: Column(
              children: [
                const IconBadge("assets/add-contact.png", size: 64),
                const SizedBox(height: 14),
                Text("No one here yet", style: W.display(20)),
                const SizedBox(height: 4),
                const Text(
                  "Add at least one person you trust so SOS can reach them.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: W.inkSoft),
                ),
              ],
            ),
          )
        else
          for (var i = 0; i < list.length; i++) _contact(list[i], i),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: _add,
          icon: const Icon(Icons.person_add_alt_1_rounded),
          label: const Text("Add from phone contacts"),
        ),
      ],
    );
  }

  Widget _contact(String entry, int i) {
    final parts = entry.split("***");
    final name = parts.first.isEmpty ? "No name" : parts.first;
    final number = parts.length > 1 && parts[1].isNotEmpty
        ? parts[1]
        : "No number saved";
    final (bg, fg) = _tints[i % _tints.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Tile(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 10, 4, 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: bg,
              child: Text(
                name.characters.first.toUpperCase(),
                style: W.display(20, color: fg),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                  Text(number, style: const TextStyle(color: W.inkSoft)),
                ],
              ),
            ),
            IconButton(
              tooltip: "Remove $name",
              onPressed: () => _remove(entry, name),
              icon: const Icon(Icons.close_rounded, color: W.inkSoft),
            ),
          ],
        ),
      ),
    );
  }
}
