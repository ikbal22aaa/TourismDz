import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/guide.dart';
import '../services/database_service.dart';
import 'booking_screen.dart';

class GuidesScreen extends StatefulWidget {
  final User? currentUser;

  const GuidesScreen({super.key, this.currentUser});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  List<Guide> _guides = [];
  bool _loading = true;
  final _wilayaController = TextEditingController();
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadGuides();
  }

  @override
  void dispose() {
    _wilayaController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadGuides() async {
    setState(() => _loading = true);
    final guides = await DatabaseService.instance.getGuides(
      wilaya: _wilayaController.text.trim(),
      search: _searchController.text.trim(),
    );
    if (mounted) {
      setState(() {
        _guides = guides;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guides Locaux')),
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
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _wilayaController,
                    decoration: const InputDecoration(
                      labelText: 'Wilaya',
                      prefixIcon: Icon(Icons.location_on, color: Color(0xFFD48037), size: 20),
                      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    ),
                    onSubmitted: (_) => _loadGuides(),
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
                    onSubmitted: (_) => _loadGuides(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _loadGuides,
                  icon: const Icon(Icons.search, color: Color(0xFFD48037)),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFFD48037).withOpacity(0.1),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
                : _guides.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.people_outline, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            const Text(
                              'Aucun guide trouvé',
                              style: TextStyle(color: Colors.grey, fontSize: 16),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadGuides,
                        color: const Color(0xFFD48037),
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          itemCount: _guides.length,
                          itemBuilder: (context, index) => _guideCard(_guides[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _guideCard(Guide guide) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          Navigator.push(context, MaterialPageRoute(
            builder: (_) => BookingScreen(guide: guide, currentUser: widget.currentUser),
          ));
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 28,
                backgroundColor: const Color(0xFFD48037).withOpacity(0.2),
                backgroundImage: guide.photoUrl != null ? NetworkImage(guide.photoUrl!) : null,
                child: guide.photoUrl == null
                    ? Text(
                        guide.nomComplet[0].toUpperCase(),
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFFD48037)),
                      )
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.nomComplet,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.location_on, size: 14, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(guide.wilaya, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: guide.specialties.take(3).map((s) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFD48037).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(s, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFFD48037))),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  if (guide.rating > 0)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.star, size: 16, color: Colors.amber.shade700),
                        const SizedBox(width: 2),
                        Text(guide.rating.toStringAsFixed(1), style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                  const SizedBox(height: 4),
                  if (guide.pricePerDay > 0)
                    Text(
                      '${guide.pricePerDay.toStringAsFixed(0)} DA/j',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1A6B5C)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
