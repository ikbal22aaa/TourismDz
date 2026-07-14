import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/tourist_spot.dart';
import '../services/database_service.dart';
import 'spot_detail_screen.dart';
import 'add_spot_screen.dart';
import 'map_screen.dart';

class SpotsScreen extends StatefulWidget {
  final User? currentUser;
  final VoidCallback onLogin;

  const SpotsScreen({super.key, this.currentUser, required this.onLogin});

  @override
  State<SpotsScreen> createState() => _SpotsScreenState();
}

class _SpotsScreenState extends State<SpotsScreen> {
  List<TouristSpot> _spots = [];
  bool _loading = true;
  String? _selectedCategory;
  final _wilayaController = TextEditingController();
  final _searchController = TextEditingController();

  final _categories = [
    'Toutes',
    'Oasis',
    'Montagne',
    'Art rupestre',
    'Ruines',
    'Randonnée',
    'Hébergement',
  ];

  @override
  void initState() {
    super.initState();
    _loadSpots();
  }

  @override
  void dispose() {
    _wilayaController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadSpots() async {
    setState(() => _loading = true);
    final spots = await DatabaseService.instance.getSpots(
      category: _selectedCategory != null && _selectedCategory != 'Toutes' ? _selectedCategory : null,
      wilaya: _wilayaController.text.trim(),
      search: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _spots = spots;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Explorer'),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MapScreen())),
            icon: const Icon(Icons.map),
          ),
          if (widget.currentUser != null)
            IconButton(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => AddSpotScreen(currentUser: widget.currentUser!))),
              icon: const Icon(Icons.add),
            )
          else
            TextButton.icon(
              onPressed: widget.onLogin,
              icon: const Icon(Icons.login, color: Colors.white, size: 18),
              label: const Text('Connexion', style: TextStyle(color: Colors.white)),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 2)),
              ],
            ),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Catégorie',
                    prefixIcon: Icon(Icons.category, color: Color(0xFFD48037)),
                    contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  ),
                  items: _categories.map((c) => DropdownMenuItem(
                    value: c == 'Toutes' ? null : c,
                    child: Text(c),
                  )).toList(),
                  onChanged: (v) {
                    setState(() => _selectedCategory = v);
                    _loadSpots();
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _wilayaController,
                        decoration: const InputDecoration(
                          labelText: 'Wilaya',
                          prefixIcon: Icon(Icons.location_on, color: Color(0xFFD48037), size: 20),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _loadSpots(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          labelText: 'Recherche',
                          prefixIcon: Icon(Icons.search, color: Color(0xFFD48037), size: 20),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                        onSubmitted: (_) => _loadSpots(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _loadSpots,
                      icon: const Icon(Icons.search, color: Color(0xFFD48037)),
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(0xFFD48037).withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
                : _spots.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.explore_outlined, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            const Text(
                              'Aucun lieu trouvé',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadSpots,
                        color: const Color(0xFFD48037),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _spots.length,
                          itemBuilder: (context, index) => _spotCard(_spots[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _spotCard(TouristSpot spot) {
    final categoryColors = {
      'Oasis': const Color(0xFFD48037),
      'Montagne': const Color(0xFF1A6B5C),
      'Art rupestre': const Color(0xFF8B4513),
      'Ruines': const Color(0xFF6B4226),
      'Randonnée': const Color(0xFF2E7D32),
      'Hébergement': const Color(0xFF1565C0),
    };
    final color = categoryColors[spot.category] ?? const Color(0xFFD48037);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => SpotDetailScreen(spot: spot),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.place, color: color, size: 28),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      spot.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(spot.wilaya, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        if (spot.commune != null) ...[
                          const SizedBox(width: 4),
                          Text('• ${spot.commune}', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            spot.category,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color),
                          ),
                        ),
                        if (spot.rating > 0) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.star, size: 14, color: Colors.amber.shade700),
                          const SizedBox(width: 2),
                          Text(
                            '${spot.rating.toStringAsFixed(1)} (${spot.ratingCount})',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
