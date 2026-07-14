import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/tourist_spot.dart';
import '../models/review.dart';
import '../services/database_service.dart';
import '../services/weather_service.dart';
import '../widgets/rating_widget.dart';

class SpotDetailScreen extends StatefulWidget {
  final TouristSpot spot;

  const SpotDetailScreen({super.key, required this.spot});

  @override
  State<SpotDetailScreen> createState() => _SpotDetailScreenState();
}

class _SpotDetailScreenState extends State<SpotDetailScreen> {
  List<Review> _reviews = [];
  bool _loadingReviews = true;
  bool _showAllReviews = false;
  Map<String, dynamic>? _weather;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final db = DatabaseService.instance;
    final reviews = await db.getReviews(widget.spot.id ?? '');

    final weather = await WeatherService.instance.getWeather(
      widget.spot.latitude,
      widget.spot.longitude,
    );

    if (mounted) {
      setState(() {
        _reviews = reviews;
        _weather = weather;
        _loadingReviews = false;
      });
    }
  }

  void _showAddReviewDialog() {
    final nameController = TextEditingController();
    double rating = 4;
    final commentController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Ajouter un avis'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: 'Votre nom'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (i) {
                    return IconButton(
                      icon: Icon(
                        i < rating ? Icons.star : Icons.star_border,
                        color: Colors.amber,
                        size: 32,
                      ),
                      onPressed: () => setDialogState(() => rating = (i + 1).toDouble()),
                    );
                  }),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: commentController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Commentaire'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Annuler')),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.trim().isEmpty) return;
                final review = Review(
                  targetId: widget.spot.id ?? '',
                  userName: nameController.text.trim(),
                  rating: rating,
                  comment: commentController.text.trim(),
                );
                await DatabaseService.instance.addReview(review);
                if (ctx.mounted) Navigator.pop(ctx);
                _loadData();
              },
              child: const Text('Publier'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.spot.name)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImageGallery(),
            _buildInfo(),
            if (_weather != null) _buildWeather(),
            _buildReviews(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageGallery() {
    if (widget.spot.imageUrls.isEmpty) {
      return Container(
        height: 250,
        width: double.infinity,
        color: const Color(0xFFD48037).withOpacity(0.1),
        child: const Center(
          child: Icon(Icons.image, size: 64, color: Color(0xFFD48037)),
        ),
      );
    }

    return SizedBox(
      height: 250,
      width: double.infinity,
      child: PageView.builder(
        itemCount: widget.spot.imageUrls.length,
        itemBuilder: (context, index) {
          return CachedNetworkImage(
            imageUrl: widget.spot.imageUrls[index],
            fit: BoxFit.cover,
            placeholder: (_, __) => Container(color: Colors.grey.shade200),
            errorWidget: (_, __, ___) => Container(
              color: Colors.grey.shade200,
              child: const Icon(Icons.broken_image, size: 64, color: Colors.grey),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfo() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.spot.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.location_on, size: 16, color: Colors.grey),
              const SizedBox(width: 4),
              Text(
                '${widget.spot.wilaya}${widget.spot.commune != null ? ', ${widget.spot.commune}' : ''}',
                style: const TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFFD48037).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              widget.spot.category,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFD48037)),
            ),
          ),
          if (widget.spot.rating > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                RatingWidget(rating: widget.spot.rating, size: 20),
                const SizedBox(width: 8),
                Text(
                  '${widget.spot.rating.toStringAsFixed(1)} (${widget.spot.ratingCount} avis)',
                  style: const TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          const Text(
            'Description',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 8),
          Text(
            widget.spot.description,
            style: const TextStyle(fontSize: 14, color: Color(0xFF555555), height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildWeather() {
    if (_weather == null) return const SizedBox.shrink();

    final main = _weather!['main'] as Map<String, dynamic>?;
    final weatherList = _weather!['weather'] as List<dynamic>? ?? [];
    final temp = main?['temp']?.toStringAsFixed(1) ?? '--';
    final condition = weatherList.isNotEmpty ? weatherList[0]['description'] : '--';
    final iconCode = weatherList.isNotEmpty ? weatherList[0]['icon'] : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1A6B5C), Color(0xFF157C6B)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            if (iconCode != null)
              Image.network(
                'https://openweathermap.org/img/wn/$iconCode@2x.png',
                width: 48,
                height: 48,
              ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Météo actuelle', style: TextStyle(color: Colors.white70, fontSize: 12)),
                  const SizedBox(height: 4),
                  Text('$temp°C', style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                  Text(condition.toString(), style: const TextStyle(color: Colors.white70, fontSize: 13)),
                ],
              ),
            ),
            if (WeatherService.instance.hasWeatherAlert(_weather!))
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.warning, color: Colors.red, size: 28),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviews() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Avis',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
              ),
              TextButton.icon(
                onPressed: _showAddReviewDialog,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Ajouter'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loadingReviews)
            const Center(child: CircularProgressIndicator(color: Color(0xFFD48037)))
          else if (_reviews.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Aucun avis pour le moment.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey),
              ),
            )
          else
            ...(_showAllReviews
                ? _reviews
                : _reviews.take(3)
            ).map((review) => _reviewCard(review)),
          if (_reviews.length > 3)
            TextButton(
              onPressed: () => setState(() => _showAllReviews = !_showAllReviews),
              child: Text(
                _showAllReviews ? 'Voir moins' : 'Voir tous les avis (${_reviews.length})',
                style: const TextStyle(color: Color(0xFFD48037)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _reviewCard(Review review) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: const Color(0xFFD48037).withOpacity(0.2),
                  child: Text(
                    review.userName[0].toUpperCase(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFFD48037)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(review.userName, style: const TextStyle(fontWeight: FontWeight.bold))),
                RatingWidget(rating: review.rating, size: 14),
              ],
            ),
            if (review.comment.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(review.comment, style: const TextStyle(color: Color(0xFF555555), fontSize: 13, height: 1.4)),
            ],
          ],
        ),
      ),
    );
  }
}
