import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wosafe/sos.dart';
import 'package:wosafe/theme.dart';

/// Pick people from the phonebook to add to the SOS contacts.
class PhoneBook extends StatefulWidget {
  const PhoneBook({Key? key}) : super(key: key);

  @override
  State<PhoneBook> createState() => _PhoneBookState();
}

class _PhoneBookState extends State<PhoneBook> {
  List<Contact>? _all;
  String _query = '';
  bool _denied = false;
  final Map<String, Contact> _picked = {}; // keyed by contact id

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!await Permission.contacts.request().isGranted) {
      setState(() => _denied = true);
      return;
    }
    final contacts = await FlutterContacts.getContacts(withProperties: true);
    if (mounted) {
      setState(() => _all = contacts.where((c) => c.phones.isNotEmpty).toList());
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    final numbers = prefs.getStringList("numbers") ?? [];
    for (final c in _picked.values) {
      final entry = "${c.displayName}***${normalizePhone(c.phones.first.number)}";
      if (!numbers.contains(entry)) numbers.add(entry);
    }
    await prefs.setStringList("numbers", numbers);
    toast("Saved ${_picked.length} contact(s)", good: true);
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final list = (_all ?? [])
        .where((c) => c.displayName.toLowerCase().contains(_query))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text("Add SOS contacts")),
      bottomNavigationBar: _picked.isEmpty
          ? null
          : SafeArea(
              minimum: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: FilledButton(
                onPressed: _save,
                child: Text("Save ${_picked.length} contact(s)"),
              ),
            ),
      body: _denied
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text("wosafe can't see your contacts", style: W.display(22)),
                  const SizedBox(height: 8),
                  const Text(
                    "Allow contacts access so you can choose who gets your SOS.",
                    textAlign: TextAlign.center,
                    style: TextStyle(color: W.inkSoft),
                  ),
                  const SizedBox(height: 20),
                  FilledButton(
                    onPressed: openAppSettings,
                    child: const Text("Open app settings"),
                  ),
                ],
              ),
            )
          : _all == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                  child: TextField(
                    textInputAction: TextInputAction.search,
                    decoration: const InputDecoration(
                      hintText: "Search by name",
                      prefixIcon: Icon(Icons.search_rounded),
                    ),
                    onChanged: (v) => setState(() => _query = v.toLowerCase()),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    itemCount: list.length,
                    itemBuilder: (_, i) => _row(list[i]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _row(Contact c) {
    final picked = _picked.containsKey(c.id);
    final name = c.displayName.isEmpty ? "No name" : c.displayName;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Tile(
        color: picked ? W.lavender : Colors.white,
        padding: const EdgeInsets.fromLTRB(12, 10, 14, 10),
        onTap: () => setState(
          () => picked ? _picked.remove(c.id) : _picked[c.id] = c,
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: picked ? W.lavenderDeep : W.blush,
              child: Text(
                name.characters.first.toUpperCase(),
                style: W.display(18, color: picked ? Colors.white : W.coral),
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
                      fontWeight: FontWeight.w600,
                      fontSize: 15.5,
                    ),
                  ),
                  Text(
                    c.phones.first.number,
                    style: const TextStyle(color: W.inkSoft),
                  ),
                ],
              ),
            ),
            Icon(
              picked
                  ? Icons.check_circle_rounded
                  : Icons.add_circle_outline_rounded,
              color: picked ? W.lavenderDeep : W.inkSoft,
            ),
          ],
        ),
      ),
    );
  }
}
