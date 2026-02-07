import 'package:chat_ui_v2/providers/theme_provider.dart';
import 'package:chat_ui_v2/screens/edit_profile_screen.dart';
import 'package:chat_ui_v2/screens/login_screen.dart';
import 'package:chat_ui_v2/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:provider/provider.dart';
import 'chat_screen.dart';

class PersonaSelectionScreen extends StatefulWidget {
  const PersonaSelectionScreen({super.key});

  @override
  State<PersonaSelectionScreen> createState() => _PersonaSelectionScreenState();
}

class _PersonaSelectionScreenState extends State<PersonaSelectionScreen> {
  final AuthService _auth = AuthService();
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> _allPersonas = [];
  List<Map<String, dynamic>> _filteredPersonas = [];

  final List<Map<String, dynamic>> _defaultPersonas = [
    {'name': 'Math Teacher', 'icon': Icons.calculate, 'color': Colors.orange[200]},
    {'name': 'English Teacher', 'icon': Icons.spellcheck, 'color': Colors.lightBlue[200]},
    {'name': 'Lawyer', 'icon': Icons.gavel, 'color': Colors.brown[200]},
    {'name': 'Doctor Consultant', 'icon': Icons.medical_services, 'color': Colors.red[200]},
    {'name': 'Web Developer Expert', 'icon': Icons.code, 'color': Colors.purple[200]},
  ];

  @override
  void initState() {
    super.initState();
    _allPersonas = _defaultPersonas;
    _filteredPersonas = _allPersonas;
    _searchController.addListener(_filterPersonas);
  }

  void _filterPersonas() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredPersonas = _allPersonas.where((p) => p['name'].toLowerCase().contains(query)).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _navigateToEditProfile() {
    Navigator.pop(context);
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const EditProfileScreen()),
    ).then((_) => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Choose Your Persona'),
        backgroundColor: Colors.teal[600],
      ),
      drawer: _buildDrawer(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search Personas...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12.0),
                ),
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(16.0, 0, 16.0, 16.0),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 16.0,
                      mainAxisSpacing: 16.0,
                      childAspectRatio: 1.0,
                    ),
                    itemCount: _filteredPersonas.length,
                    itemBuilder: (context, index) {
                      final persona = _filteredPersonas[index];
                      return InkWell(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChatScreen(persona: persona['name'] as String, bubbleColor: persona['color'] as Color?),
                            ),
                          );
                        },
                        child: Card(
                          elevation: 4.0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(persona['icon'] as IconData, size: 50.0, color: Colors.teal[600]),
                              const SizedBox(height: 12.0),
                              Text(
                                persona['name'] as String,
                                textAlign: TextAlign.center,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    final User? currentUser = FirebaseAuth.instance.currentUser;

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return Drawer(
          child: Column(
            children: [
              UserAccountsDrawerHeader(
                accountName: Text(currentUser?.displayName ?? 'No Name'),
                accountEmail: Row(
                  children: [
                    Text(currentUser?.email ?? 'No Email'),
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                      onPressed: _navigateToEditProfile,
                      tooltip: 'Edit Profile',
                    ),
                  ],
                ),
                currentAccountPicture: CircleAvatar(
                  backgroundImage: currentUser?.photoURL != null ? NetworkImage(currentUser!.photoURL!) : null,
                  backgroundColor: Colors.white,
                  child: (currentUser?.photoURL == null)
                      ? Text(
                          currentUser?.email?.substring(0, 1).toUpperCase() ?? 'U',
                          style: TextStyle(fontSize: 40.0, color: Colors.teal[600]),
                        )
                      : null,
                ),
                decoration: BoxDecoration(color: Colors.teal[600]),
              ),
              const Divider(),
              SwitchListTile(
                title: const Text('Dark Mode'),
                value: themeProvider.themeMode == ThemeMode.dark,
                onChanged: (value) {
                  // This is the definitive fix.
                  Provider.of<ThemeProvider>(context, listen: false).toggleTheme();
                },
                secondary: Icon(
                  themeProvider.themeMode == ThemeMode.dark ? Icons.dark_mode : Icons.light_mode,
                ),
              ),
              const Divider(),
              ListTile(
                leading: const Icon(Icons.logout),
                title: const Text('Logout'),
                onTap: () async {
                  await _auth.signOut();
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (Route<dynamic> route) => false,
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
