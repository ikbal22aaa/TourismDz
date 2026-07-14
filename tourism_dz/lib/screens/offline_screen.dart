import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import '../models/trail.dart';
import '../services/database_service.dart';

class OfflineScreen extends StatefulWidget {
  const OfflineScreen({super.key});

  @override
  State<OfflineScreen> createState() => _OfflineScreenState();
}

class _OfflineScreenState extends State<OfflineScreen> {
  List<Trail> _trails = [];
  List<String> _downloadedTrails = [];
  bool _loading = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final trails = await DatabaseService.instance.getTrailsForOffline();
    final downloaded = await _getDownloadedTrailIds();

    if (mounted) {
      setState(() {
        _trails = trails;
        _downloadedTrails = downloaded;
        _loading = false;
      });
    }
  }

  Future<List<String>> _getDownloadedTrailIds() async {
    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/offline_trails.json');
      if (await file.exists()) {
        final content = await file.readAsString();
        final data = json.decode(content) as List<dynamic>;
        return data.cast<String>();
      }
    } catch (_) {}
    return [];
  }

  Future<void> _downloadTrail(Trail trail) async {
    setState(() => _saving = true);

    final downloaded = [..._downloadedTrails];
    if (!downloaded.contains(trail.id)) {
      downloaded.add(trail.id!);
    }

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/offline_trails.json');
      await file.writeAsString(json.encode(downloaded));

      // Save trail data to local file
      final trailFile = File('${dir.path}/trail_${trail.id}.json');
      await trailFile.writeAsString(json.encode(trail.toMap()));

      if (mounted) {
        setState(() {
          _downloadedTrails = downloaded;
          _saving = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"${trail.name}" téléchargé'),
            backgroundColor: const Color(0xFF27AE60),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Erreur de téléchargement'), backgroundColor: Color(0xFFE74C3C)),
        );
      }
    }
  }

  Future<void> _deleteOfflineTrail(Trail trail) async {
    final downloaded = _downloadedTrails.where((id) => id != trail.id).toList();

    try {
      final dir = await getApplicationDocumentsDirectory();
      final file = File('${dir.path}/offline_trails.json');
      await file.writeAsString(json.encode(downloaded));

      final trailFile = File('${dir.path}/trail_${trail.id}.json');
      if (await trailFile.exists()) await trailFile.delete();

      if (mounted) {
        setState(() => _downloadedTrails = downloaded);
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cartes Hors-Ligne')),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A6B5C).withOpacity(0.1),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.wifi_off, color: Color(0xFF1A6B5C)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${_downloadedTrails.length} itinéraire(s) téléchargé(s)',
                          style: const TextStyle(color: Color(0xFF1A6B5C), fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _trails.length,
                    itemBuilder: (context, index) => _trailCard(_trails[index]),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _trailCard(Trail trail) {
    final isDownloaded = _downloadedTrails.contains(trail.id);
    final difficultyColors = {
      'Facile': const Color(0xFF27AE60),
      'Moyen': const Color(0xFFD48037),
      'Difficile': const Color(0xFFE74C3C),
    };
    final diffColor = difficultyColors[trail.difficulty] ?? const Color(0xFFD48037);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.hiking, color: Color(0xFFD48037)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(trail.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                IconButton(
                  icon: Icon(
                    isDownloaded ? Icons.cloud_done : (_saving ? Icons.hourglass_top : Icons.cloud_download),
                    color: isDownloaded ? const Color(0xFF27AE60) : const Color(0xFFD48037),
                  ),
                  onPressed: _saving ? null : () {
                    if (isDownloaded) {
                      _deleteOfflineTrail(trail);
                    } else {
                      _downloadTrail(trail);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: diffColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(trail.difficulty, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: diffColor)),
                ),
                const SizedBox(width: 12),
                const Icon(Icons.straighten, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${trail.distance.toStringAsFixed(1)} km', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(width: 12),
                const Icon(Icons.timer, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text('${trail.duration.toStringAsFixed(0)}h', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(width: 12),
                const Icon(Icons.location_on, size: 14, color: Colors.grey),
                const SizedBox(width: 4),
                Text(trail.wilaya, style: const TextStyle(color: Colors.grey, fontSize: 13)),
              ],
            ),
            if (trail.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(trail.description, style: const TextStyle(color: Color(0xFF555555), fontSize: 13, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
            ],
          ],
        ),
      ),
    );
  }
}
