import 'package:flutter/material.dart';
import '../services/translation_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _translationService = TranslationService.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Langue / Language / اللغة / ⵜⵓⵜⵍⴰⵢⵜ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 16),
          ...TranslationService.supportedLanguages.map((lang) => _languageTile(lang)),
          const SizedBox(height: 32),
          const Text(
            'À propos',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF2C3E50)),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8, offset: const Offset(0, 2)),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tourism Dz', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                SizedBox(height: 8),
                Text(
                  'Tourism Dz est une application communautaire dédiée à la découverte des trésors cachés de l\'Algérie. '
                  'Des oasis du Sahara aux villages kabyles, en passant par l\'art rupestre du Tassili, '
                  'explorez l\'Algérie autrement.',
                  style: TextStyle(color: Color(0xFF555555), height: 1.5, fontSize: 13),
                ),
                SizedBox(height: 12),
                Text('Version 1.0.0', style: TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _languageTile(String langCode) {
    final isSelected = _translationService.currentLang == langCode;
    final name = TranslationService.languageNames[langCode] ?? langCode;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFD48037).withOpacity(0.1) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFFD48037) : Colors.grey.shade200,
          width: isSelected ? 2 : 1,
        ),
      ),
      child: ListTile(
        title: Text(name),
        trailing: isSelected
            ? const Icon(Icons.check_circle, color: Color(0xFFD48037))
            : null,
        onTap: () async {
          await _translationService.setLanguage(langCode);
          setState(() {});
        },
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
