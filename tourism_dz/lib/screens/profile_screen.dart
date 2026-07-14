import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/tourist_spot.dart';
import '../services/database_service.dart';
import 'add_spot_screen.dart';
import 'settings_screen.dart';
import 'offline_screen.dart';

class ProfileScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;
  final VoidCallback onLogout;

  const ProfileScreen({super.key, this.currentUser, required this.onLogin, required this.onLogout});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<TouristSpot> _mySpots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser != null) _loadProfile();
  }

  Future<void> _loadProfile() async {
    final db = DatabaseService.instance;
    final spots = await db.getSpotsByUser(widget.currentUser!.id!);

    if (mounted) {
      setState(() {
        _mySpots = spots;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.currentUser == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Profil')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline, size: 80, color: Colors.grey.shade300),
              const SizedBox(height: 16),
              const Text(
                'Connectez-vous pour voir votre profil',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: widget.onLogin,
                icon: const Icon(Icons.login, size: 18),
                label: const Text('Se connecter'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildUserHeader(),
                  _buildMenu(),
                  _buildMySpots(),
                ],
              ),
            ),
    );
  }

  Widget _buildUserHeader() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD48037), Color(0xFFB86C2A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Column(
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.white24,
            backgroundImage: widget.currentUser!.photoUrl != null
                ? NetworkImage(widget.currentUser!.photoUrl!)
                : null,
            child: widget.currentUser!.photoUrl == null
                ? Text(
                    widget.currentUser!.nomComplet[0].toUpperCase(),
                    style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            widget.currentUser!.nomComplet,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 4),
          Text(
            widget.currentUser!.email,
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9)),
          ),
          if (widget.currentUser!.telephone != null) ...[
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.phone, size: 14, color: Colors.white70),
                const SizedBox(width: 6),
                Text(
                  widget.currentUser!.telephone!,
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenu() {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          _menuItem(Icons.add_location, 'Ajouter un lieu', () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => AddSpotScreen(currentUser: widget.currentUser!),
            ));
          }),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _menuItem(Icons.map, 'Cartes hors-ligne', () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => const OfflineScreen(),
            ));
          }),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _menuItem(Icons.settings, 'Paramètres', () {
            Navigator.push(context, MaterialPageRoute(
              builder: (_) => const SettingsScreen(),
            ));
          }),
          const Divider(height: 1, indent: 16, endIndent: 16),
          _menuItem(Icons.logout, 'Déconnexion', widget.onLogout, color: Colors.red),
        ],
      ),
    );
  }

  Widget _menuItem(IconData icon, String title, VoidCallback onTap, {Color? color}) {
    return ListTile(
      leading: Icon(icon, color: color ?? const Color(0xFFD48037)),
      title: Text(title, style: TextStyle(color: color ?? const Color(0xFF2C3E50))),
      trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      onTap: onTap,
    );
  }

  Widget _buildMySpots() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mes Lieux Ajoutés',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 12),
          if (_mySpots.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Aucun lieu ajouté.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...(_mySpots.map((spot) => _mySpotCard(spot))),
        ],
      ),
    );
  }

  Widget _mySpotCard(TouristSpot spot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: const Color(0xFFD48037), width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFD48037).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.place, color: Color(0xFFD48037)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(spot.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  Text('${spot.wilaya} • ${spot.category}', style: const TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            if (spot.rating > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6B5C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  spot.rating.toStringAsFixed(1),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1A6B5C)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
