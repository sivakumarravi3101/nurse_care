import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';

class TranslationService {
  static final _modelManager = OnDeviceTranslatorModelManager();

  // 1. Check/Download the model
  static Future<bool> ensureModelDownloaded() async {
    final isDownloaded = await _modelManager.isModelDownloaded(
      TranslateLanguage.tamil.bcpCode,
    );
    if (!isDownloaded) {
      // This downloads the ~30MB file
      return await _modelManager.downloadModel(TranslateLanguage.tamil.bcpCode);
    }
    return true;
  }

  // 2. The Transliteration Logic
  static Future<String> processText(String text) async {
    final translator = OnDeviceTranslator(
      sourceLanguage: TranslateLanguage.english,
      targetLanguage: TranslateLanguage.tamil,
    );

    try {
      final result = await translator.translateText(text);
      await translator.close();
      return result;
    } catch (e) {
      return text; // Fallback to English if it fails
    }
  }
}

final profileNameProvider = FutureProvider.family<String, String>((
  ref,
  name,
) async {
  final isTamil = ref.watch(languageProvider);

  if (!isTamil) return name; // Return English immediately

  // If Tamil is on, try to translate
  await TranslationService.ensureModelDownloaded();
  return await TranslationService.processText(name);
});
final profileTranslationProvider =
    FutureProvider.family<Map<String, String>, UserState>((
      ref,
      userState,
    ) async {
      final isTamil = ref.watch(languageProvider);

      // Extract data from your state
      final name = userState.updateUser?.name ?? "";
      final role = userState.updateUser?.role ?? "";
      final street = userState.updateUser?.addressLine1 ?? "";
      final city = userState.updateUser?.city ?? "";
      final landmark = userState.updateUser?.country ?? "";

      // If Tamil is OFF, return English Map immediately
      if (!isTamil) {
        return {
          'name': name,
          'role': role,
          'street': street,
          'city': city,
          'country': landmark,
        };
      }

      // Ensure ML Kit is ready
      await TranslationService.ensureModelDownloaded();

      // Parallel translation for speed
      final translatedValues = await Future.wait([
        TranslationService.processText(name),
        TranslationService.processText(role),
        TranslationService.processText(street),
        TranslationService.processText(city),
        TranslationService.processText(landmark),
      ]);

      return {
        'name': translatedValues[0],
        'role': translatedValues[1],
        'street': translatedValues[2],
        'city': translatedValues[3],
        'landmark': translatedValues[4],
      };
    });
