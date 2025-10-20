import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/ocr_service.dart';
import '../services/translate_service.dart';

class ImageTranslateScreen extends StatefulWidget {
  const ImageTranslateScreen({super.key});
  @override
  State<ImageTranslateScreen> createState() => _ImageTranslateScreenState();
}

class _ImageTranslateScreenState extends State<ImageTranslateScreen> {
  File? _image;
  String _extractedText = '';
  String _translatedText = '';
  bool _loading = false;

  final OCRService _ocr = OCRService();
  final TranslateService _translator = TranslateService();

  Future<void> _pickImage(ImageSource source) async {
    final status = source == ImageSource.camera ? await Permission.camera.request() : await Permission.photos.request();
    if (!status.isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('الصلاحية مرفوضة')));
      return;
    }

    final XFile? picked = await ImagePicker().pickImage(source: source, imageQuality: 85);
    if (picked == null) return;

    setState(() {
      _image = File(picked.path);
      _extractedText = '';
      _translatedText = '';
    });
  }

  Future<void> _processImage() async {
    if (_image == null) return;
    setState(() { _loading = true; _extractedText = ''; _translatedText = ''; });
    try {
      final text = await _ocr.extractTextFromFile(_image!);
      setState(() { _extractedText = text; });

      if (text.trim().isNotEmpty) {
        final translated = await _translator.translate(text, from: 'en', to: 'de');
        setState(() { _translatedText = translated; });
      } else {
        setState(() { _translatedText = 'لم يتم استخراج نص من الصورة'; });
      }
    } catch (e) {
      setState(() { _translatedText = 'حدث خطأ: $e'; });
    } finally {
      setState(() { _loading = false; });
    }
  }

  @override
  void dispose() {
    _ocr.close();
    _translator.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(title: const Text('ترجمة من صورة')),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.photo_library),
                    label: const Text('اختيار صورة'),
                    onPressed: () => _pickImage(ImageSource.gallery),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('التقاط صورة'),
                    onPressed: () => _pickImage(ImageSource.camera),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _image == null
                ? const SizedBox(height: 200, child: Center(child: Text('لا توجد صورة')))
                : Image.file(_image!, height: 200),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _loading ? null : _processImage,
              icon: const Icon(Icons.text_snippet),
              label: Text(_loading ? 'جاري المعالجة...' : 'استخراج النص وترجمته'),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: SingleChildScrollView(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text('النص المستخرج:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  SelectableText(_extractedText.isEmpty ? 'لا شيء' : _extractedText),
                  const SizedBox(height: 12),
                  const Text('الترجمة:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  SelectableText(_translatedText.isEmpty ? 'لا شيء' : _translatedText),
                ]),
              ),
            ),
          ]),
        ));
  }
}
