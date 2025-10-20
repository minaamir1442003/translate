import 'package:flutter/material.dart';
import 'image_translate_screen.dart';
import '../services/translate_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _textController = TextEditingController();
  final TranslateService _translateService = TranslateService();
  String _translated = '';
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _translateService.ensureModelDownloaded(from: 'en', to: 'de');
  }

  @override
  void dispose() {
    _textController.dispose();
    _translateService.dispose();
    super.dispose();
  }

  Future<void> _translateText() async {
    final text = _textController.text.trim();
    if (text.isEmpty) return;
    setState(() {
      _loading = true;
      _translated = '';
    });
    try {
      final res = await _translateService.translate(text, from: 'en', to: 'de');
      setState(() {
        _translated = res;
      });
    } catch (e) {
      setState(() {
        _translated = 'حدث خطأ: $e';
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EN → DE Translator'),
        actions: [
          IconButton(
            icon: const Icon(Icons.photo_camera),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ImageTranslateScreen()),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'أدخل نصاً بالإنجليزي لترجمته إلى الألماني:',
              style: TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _textController,
              maxLines: null,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'اكتب هنا...',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () => _textController.clear(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loading ? null : _translateText,
              icon: const Icon(Icons.translate),
              label: Text(_loading ? 'جار الترجمة...' : 'ترجمة'),
            ),
            const SizedBox(height: 20),
            const Text(
              'الترجمة:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: SingleChildScrollView(
                child: SelectableText(
                  _translated.isEmpty ? 'سيظهر هنا النص المترجم' : _translated,
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
