import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/guide.dart';
import '../widgets/rating_widget.dart';

class BookingScreen extends StatefulWidget {
  final Guide guide;
  final User? currentUser;

  const BookingScreen({super.key, required this.guide, this.currentUser});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();
  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  int _duration = 1;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser != null) {
      _nameController.text = widget.currentUser!.nomComplet;
      _phoneController.text = widget.currentUser!.telephone ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDate = date);
  }

  void _submitBooking() {
    if (_nameController.text.trim().isEmpty || _phoneController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires'), backgroundColor: Color(0xFFE74C3C)),
      );
      return;
    }

    setState(() => _loading = true);

    final totalPrice = widget.guide.pricePerDay * _duration;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Réservation confirmée !'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, color: Color(0xFF27AE60), size: 48),
            const SizedBox(height: 12),
            Text('Guide: ${widget.guide.nomComplet}'),
            Text('Date: ${_selectedDate.toString().substring(0, 10)}'),
            Text('Durée: $_duration jour(s)'),
            if (totalPrice > 0) Text('Prix: ${totalPrice.toStringAsFixed(0)} DA'),
            const SizedBox(height: 12),
            const Text('Le guide vous contactera bientôt pour confirmer.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Fermer'),
          ),
        ],
      ),
    );

    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Réserver: ${widget.guide.nomComplet}')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildGuideInfo(),
            const SizedBox(height: 24),
            const Text('Informations de réservation', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50))),
            const SizedBox(height: 16),
            if (widget.currentUser == null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFD48037).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.info, color: Color(0xFFD48037)),
                    SizedBox(width: 12),
                    Expanded(child: Text('Connectez-vous pour réserver un guide.', style: TextStyle(color: Color(0xFF2C3E50)))),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom complet *',
                prefixIcon: Icon(Icons.person, color: Color(0xFFD48037)),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Téléphone *',
                prefixIcon: Icon(Icons.phone, color: Color(0xFFD48037)),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: _pickDate,
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Date souhaitée *',
                  prefixIcon: Icon(Icons.calendar_today, color: Color(0xFFD48037)),
                ),
                child: Text(_selectedDate.toString().substring(0, 10)),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const Text('Durée (jours): ', style: TextStyle(fontWeight: FontWeight.w500)),
                const Spacer(),
                IconButton(
                  onPressed: _duration > 1 ? () => setState(() => _duration--) : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_duration', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  onPressed: () => setState(() => _duration++),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
            if (widget.guide.pricePerDay > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A6B5C).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Text('Prix total: ', style: TextStyle(fontWeight: FontWeight.bold)),
                    Text(
                      '${(widget.guide.pricePerDay * _duration).toStringAsFixed(0)} DA',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A6B5C)),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            TextFormField(
              controller: _messageController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Message (optionnel)',
                hintText: 'Précisez vos besoins ou questions...',
                alignLabelWithHint: true,
                prefixIcon: Padding(
                  padding: EdgeInsets.only(bottom: 48),
                  child: Icon(Icons.message, color: Color(0xFFD48037)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                onPressed: widget.currentUser != null ? (_loading ? null : _submitBooking) : null,
                icon: const Icon(Icons.check, size: 20),
                label: Text(_loading ? 'Réservation...' : 'Confirmer la réservation'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGuideInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 15, offset: const Offset(0, 5)),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 32,
            backgroundColor: const Color(0xFFD48037).withOpacity(0.2),
            backgroundImage: widget.guide.photoUrl != null ? NetworkImage(widget.guide.photoUrl!) : null,
            child: widget.guide.photoUrl == null
                ? Text(
                    widget.guide.nomComplet[0].toUpperCase(),
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFFD48037)),
                  )
                : null,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.guide.nomComplet, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(widget.guide.wilaya, style: const TextStyle(color: Colors.grey)),
                if (widget.guide.rating > 0) ...[
                  const SizedBox(height: 4),
                  RatingWidget(rating: widget.guide.rating, size: 16),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
