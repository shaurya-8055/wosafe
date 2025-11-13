import 'package:flutter/material.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MyContactsScreen extends StatefulWidget {
  const MyContactsScreen({Key? key}) : super(key: key);

  @override
  _MyContactsScreenState createState() => _MyContactsScreenState();
}

class _MyContactsScreenState extends State<MyContactsScreen> {
  // Use a Future variable to avoid re-running the checkforContacts() on every rebuild
  late Future<List<String>> _contactsFuture;

  @override
  void initState() {
    super.initState();
    _contactsFuture = checkforContacts();
  }

  Future<List<String>> checkforContacts() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> contacts = prefs.getStringList("numbers") ?? [];
    print(contacts);
    return contacts;
  }

  updateNewContactList(List<String> contacts) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setStringList("numbers", contacts);
    print(contacts);
    // Refresh the UI by updating the future
    setState(() {
      _contactsFuture = Future.value(contacts);
    });
  }

  // Helper function to safely parse contact data
  // This prevents crashes if the string is malformed
  Map<String, String> _getContactParts(String contactString) {
    final parts = contactString.split("***");
    return {
      'name': parts.length > 0 ? parts[0] : "No Name",
      'number': parts.length > 1 ? parts[1] : "No Contact",
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFFAFCFE),
      appBar: AppBar(
        centerTitle: true,
        elevation: 0,
        title: Text(
          "SOS Contacts",
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w900,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.transparent,
        leading: IconButton(
          icon: Image.asset("assets/phone_red.png"),
          onPressed: () {},
        ),
      ),
      body: FutureBuilder<List<String>>(
        // Use the state variable here
        future: _contactsFuture,
        builder: (context, AsyncSnapshot<List<String>> snap) {
          // Handle loading state
          if (snap.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          
          // Handle error state
          if (snap.hasError) {
            return Center(child: Text("Error loading contacts."));
          }

          // Handle empty or null data
          if (!snap.hasData || (snap.data?.isEmpty ?? true)) {
            return Center(child: Text("No Contacts found!"));
          }

          // Data is available and not empty
          final contacts = snap.data!;
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: [
                    Expanded(child: Divider(indent: 20, endIndent: 20)),
                    Text("Swipe left to delete Contact"),
                    Expanded(child: Divider(indent: 20, endIndent: 20)),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: contacts.length,
                  itemBuilder: (context, index) {
                    final contactString = contacts[index];
                    final contact = _getContactParts(contactString);
                    final name = contact['name']!;
                    final number = contact['number']!;

                    // CORRECTED: Using modern flutter_slidable syntax
                    return Slidable(
                      // Add a key for dismissible items
                      key: ValueKey(contactString),

                      // This is the new syntax for actions (replaces secondaryActions)
                      endActionPane: ActionPane(
                        // This replaces SlidableDrawerActionPane()
                        motion: const DrawerMotion(),
                        // This replaces actionExtentRatio
                        extentRatio: 0.25,
                        children: [
                          // This replaces IconSlideAction
                          SlidableAction(
                            label: 'Delete',
                            backgroundColor: Colors.red,
                            icon: Icons.delete,
                            // This replaces onTap
                            onPressed: (context) {
                              print('Delete');
                              // We can directly modify the list and then update state
                              contacts.remove(contactString);
                              Fluttertoast.showToast(
                                msg: "$name removed!",
                              );
                              // Update SharedPreferences and refresh the UI
                              updateNewContactList(contacts);
                            },
                          ),
                        ],
                      ),
                      child: Container(
                        color: Colors.white,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.grey[200],
                            backgroundImage: AssetImage("assets/user.png"),
                          ),
                          // Use the safe values
                          title: Text(name),
                          subtitle: Text(number),
                        ),
                      ),
                    );
                  },
                ),
              ),
              SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}