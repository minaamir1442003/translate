import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OCRService {
  final TextRecognizer _recognizer = TextRecognizer();

  Future<String> extractTextFromFile(File file) async {
    final inputImage = InputImage.fromFile(file);
    final RecognizedText recognized = await _recognizer.processImage(inputImage);
    final buffer = StringBuffer();
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        buffer.writeln(line.text);
      }
    }
    return buffer.toString();
  }

  void close() {
    _recognizer.close();
  }
}
