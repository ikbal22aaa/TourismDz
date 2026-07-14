import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/tourist_spot.dart';
import '../services/database_service.dart';
import 'add_spot_screen.dart';

class HomeScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;

  const HomeScreen({super.key, this.currentUser, required this.onLogin});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _spotsCount = 0;
  int _guidesCount = 0;
  List<TouristSpot> _recentSpots = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseService.instance;
    final spots = await db.getSpotsCount();
    final guides = await db.getGuidesCount();
    final recent = await db.getSpots();

    if (mounted) {
      setState(() {
        _spotsCount = spots;
        _guidesCount = guides;
        _recentSpots = recent.take(5).toList();
        _loading = false;
      });
    }
  }

  final List<Map<String, dynamic>> _categories = [
    {'icon': Icons.landscape, 'name': 'Oasis', 'desc': 'Oasis du désert', 'color': const Color(0xFFD48037)},
    {'icon': Icons.terrain, 'name': 'Montagnes', 'desc': 'Villages montagnards', 'color': const Color(0xFF1A6B5C)},
    {'icon': Icons.museum, 'name': 'Art rupestre', 'desc': 'Peintures anciennes', 'color': const Color(0xFF8B4513)},
    {'icon': Icons.temple_buddhist, 'name': 'Ruines', 'desc': 'Sites historiques', 'color': const Color(0xFF6B4226)},
    {'icon': Icons.hiking, 'name': 'Randonnées', 'desc': 'Sentiers et pistes', 'color': const Color(0xFF2E7D32)},
    {'icon': Icons.home, 'name': 'Hébergement', 'desc': 'Chez l\'habitant', 'color': const Color(0xFF1565C0)},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tourism Dz', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          if (widget.currentUser == null)
            TextButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, color: Colors.white, size: 20),
              label: const Text('Connexion', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
          : RefreshIndicator(
              onRefresh: _loadData,
              color: const Color(0xFFD48037),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    _buildHero(),
                    _buildStats(),
                    _buildCategories(),
                    _buildRecentSpots(),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFD48037), Color(0xFFB86C2A), Color(0xFF9A5A23)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.explore, size: 48, color: Colors.white),
          ),
          const SizedBox(height: 20),
          const Text(
            'Découvrez les\nmerveilles cachées',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Explorez les trésors méconnus de l\'Algérie, des oasis du Sahara aux villages kabyles.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.white.withOpacity(0.9), height: 1.5),
          ),
          const SizedBox(height: 24),
          if (widget.currentUser != null)
            ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddSpotScreen(currentUser: widget.currentUser!))),
              icon: const Icon(Icons.add_location, size: 18),
              label: const Text('Ajouter un lieu'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFD48037),
              ),
            )
          else
            ElevatedButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, size: 18),
              label: const Text('Se connecter'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFFD48037),
                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 14),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return Transform.translate(
      offset: const Offset(0, -20),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Expanded(child: _statCard('$_spotsCount', 'Lieux\ndécouverts', Icons.place, const Color(0xFFD48037))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('$_guidesCount', 'Guides\ndisponibles', Icons.people, const Color(0xFF1A6B5C))),
            const SizedBox(width: 12),
            Expanded(child: _statCard('48', 'Wilayas\ncouvertes', Icons.map, const Color(0xFF1565C0))),
          ],
        ),
      ),
    );
  }

  Widget _statCard(String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
          const SizedBox(height: 4),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, color: Colors.grey, height: 1.3)),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          const Text(
            'Catégories',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 4),
          const Text('Explorez par type de lieu', style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.9,
            ),
            itemCount: _categories.length,
            itemBuilder: (context, index) {
              final f = _categories[index];
              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3)),
                  ],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: (f['color'] as Color).withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(f['icon'] as IconData, color: f['color'] as Color, size: 26),
                    ),
                    const SizedBox(height: 8),
                    Text(f['name'] as String, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center),
                    const SizedBox(height: 2),
                    Text(f['desc'] as String, style: const TextStyle(fontSize: 10, color: Colors.grey), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRecentSpots() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          const Text(
            'Lieux récents',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 12),
          if (_recentSpots.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Aucun lieu ajouté pour le moment.\nSoyez le premier à découvrir !',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            )
          else
            ...(_recentSpots.map((spot) => _spotCard(spot))),
        ],
      ),
    );
  }

  Widget _spotCard(TouristSpot spot) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border(left: BorderSide(color: const Color(0xFFD48037), width: 4)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10, offset: const Offset(0, 3)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFD48037).withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(Icons.place, color: Color(0xFFD48037), size: 24),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spot.name,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(spot.wilaya, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                  Row(
                    children: [
                      const Icon(Icons.category, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(spot.category, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ],
              ),
            ),
            if (spot.rating > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6B5C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, size: 12, color: Color(0xFF1A6B5C)),
                    const SizedBox(width: 2),
                    Text(spot.rating.toStringAsFixed(1), style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1A6B5C))),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
