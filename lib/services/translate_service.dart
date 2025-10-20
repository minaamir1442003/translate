import 'package:google_mlkit_translation/google_mlkit_translation.dart';

class TranslateService {
  OnDeviceTranslator? _translator;

  /// Helper: map a language code (eg 'en', 'de' or 'english', 'german')
  /// to the corresponding TranslateLanguage enum value.
  TranslateLanguage _langFromCode(String code) {
    final base = code.toLowerCase().split('-').first;
    try {
      return TranslateLanguage.values.firstWhere(
        (e) => e.bcpCode.toLowerCase() == base || e.name.toLowerCase() == base,
      );
    } catch (e) {
      throw ArgumentError('Unsupported language code: $code');
    }
  }

  /// Ensure both on-device models are downloaded (uses bcpCode strings).
  Future<void> ensureModelDownloaded({required String from, required String to}) async {
    final sourceLang = _langFromCode(from);
    final targetLang = _langFromCode(to);

    final manager = OnDeviceTranslatorModelManager();
    // manager methods expect the BCP code (e.g. "en", "de")
    if (!await manager.isModelDownloaded(sourceLang.bcpCode)) {
      await manager.downloadModel(sourceLang.bcpCode);
    }
    if (!await manager.isModelDownloaded(targetLang.bcpCode)) {
      await manager.downloadModel(targetLang.bcpCode);
    }
  }

  /// Translate text on-device
  Future<String> translate(String text, {required String from, required String to}) async {
    // close any previous translator
    await _translator?.close();

    final sourceLang = _langFromCode(from);
    final targetLang = _langFromCode(to);

    _translator = OnDeviceTranslator(
      sourceLanguage: sourceLang,
      targetLanguage: targetLang,
    );

    final result = await _translator!.translateText(text);
    return result;
  }

  void dispose() {
    _translator?.close();
  }
}
