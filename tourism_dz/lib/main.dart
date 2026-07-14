import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'models/user.dart';
import 'services/auth_service.dart';
import 'services/translation_service.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/spots_screen.dart';
import 'screens/add_spot_screen.dart';
import 'screens/guides_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await TranslationService.instance.loadLanguage();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tourism Dz',
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('fr', ''),
        Locale('ar', ''),
        Locale('en', ''),
        Locale('ber', ''),
      ],
      locale: const Locale('fr', ''),
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFD48037),
          primary: const Color(0xFFD48037),
          secondary: const Color(0xFF1A6B5C),
          surface: Colors.white,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        fontFamily: 'Roboto',
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFD48037),
          foregroundColor: Colors.white,
          elevation: 0,
          centerTitle: true,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD48037),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFD48037), width: 2),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
        cardTheme: CardThemeData(
          elevation: 3,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
      ),
      home: const MainNavigation(),
    );
  }
}

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  User? _currentUser;

  final List<Widget> _screens = [];

  @override
  void initState() {
    super.initState();
    _buildScreens();
  }

  void _buildScreens() {
    _screens.clear();
    _screens.addAll([
      HomeScreen(currentUser: _currentUser, onLogin: _goToLogin),
      SpotsScreen(currentUser: _currentUser, onLogin: _goToLogin),
      GuidesScreen(currentUser: _currentUser),
      ProfileScreen(currentUser: _currentUser, onLogin: _goToLogin, onLogout: _logout),
    ]);
  }

  void _goToLogin() async {
    final user = await Navigator.push<User>(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
    if (user != null) {
      setState(() {
        _currentUser = user;
        _buildScreens();
      });
    }
  }

  void _logout() {
    AuthService.instance.logout();
    setState(() {
      _currentUser = null;
      _currentIndex = 0;
      _buildScreens();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      drawer: _buildDrawer(),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
          },
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFD48037).withOpacity(0.15),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: Color(0xFFD48037)),
              label: 'Accueil',
            ),
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore, color: Color(0xFFD48037)),
              label: 'Explorer',
            ),
            NavigationDestination(
              icon: Icon(Icons.people_outlined),
              selectedIcon: Icon(Icons.people, color: Color(0xFFD48037)),
              label: 'Guides',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outlined),
              selectedIcon: Icon(Icons.person, color: Color(0xFFD48037)),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFFD48037), Color(0xFFB86C2A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundColor: Colors.white24,
                  child: Icon(Icons.explore, size: 30, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  _currentUser?.nomComplet ?? 'Tourism Dz',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text(
                  _currentUser?.email ?? 'Connectez-vous pour explorer',
                  style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13),
                ),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home, color: Color(0xFFD48037)),
            title: const Text('Accueil'),
            onTap: () {
              Navigator.pop(context);
              setState(() => _currentIndex = 0);
            },
          ),
          if (_currentUser != null) ...[
            ListTile(
              leading: const Icon(Icons.add_location, color: Color(0xFFD48037)),
              title: const Text('Ajouter un lieu'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => AddSpotScreen(currentUser: _currentUser!),
                ));
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings, color: Color(0xFFD48037)),
              title: const Text('Paramètres'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(
                  builder: (_) => const SettingsScreen(),
                ));
              },
            ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline, color: Color(0xFFD48037)),
            title: const Text('À propos'),
            onTap: () {
              Navigator.pop(context);
              showAboutDialog(
                context: context,
                applicationName: 'Tourism Dz',
                applicationVersion: '1.0.0',
                applicationLegalese: 'Explorez les trésors cachés de l\'Algérie',
              );
            },
          ),
          const Divider(),
          if (_currentUser == null)
            ListTile(
              leading: const Icon(Icons.login, color: Color(0xFFD48037)),
              title: const Text('Se Connecter'),
              onTap: () {
                Navigator.pop(context);
                _goToLogin();
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.logout, color: Colors.grey),
              title: const Text('Déconnexion'),
              onTap: () {
                Navigator.pop(context);
                _logout();
              },
            ),
        ],
      ),
    );
  }
}
