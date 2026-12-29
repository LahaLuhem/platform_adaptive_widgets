import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;

/// Material's OK, which cupertino_ui has no word for.
@internal
String okWord(BuildContext context) {
  final upstreamOkLabel = _materialWords(context).okButtonLabel;
  // Spanish and 7 more have it in capitals upstream, like ACEPTAR, which M3 and the HIG rule out:
  // https://github.com/flutter/flutter/issues/199514
  final isInCapitals =
      upstreamOkLabel.length > 'OK'.length && upstreamOkLabel == upstreamOkLabel.toUpperCase();

  return !isInCapitals
      ? upstreamOkLabel
      : upstreamOkLabel.toLowerCase().replaceRange(0, 1, upstreamOkLabel[0]);
}

/// Material's Close, until cupertino_ui has it
/// ([flutter/packages#13589](https://github.com/flutter/packages/pull/13589)).
@internal
String closeWord(BuildContext context) => _materialWords(context).closeButtonLabel;

/// iOS's own word for Done, or OK in a language iOS lacks.
@internal
String doneWord(BuildContext context) => _wordFor(context, _doneWords) ?? okWord(context);

/// M3's name for a field's error icon. material_ui has neither the icon nor the word
/// ([flutter/flutter#52746](https://github.com/flutter/flutter/issues/52746)).
@internal
String errorWord(BuildContext context) => _wordFor(context, _errorWords) ?? 'Error';

/// English on iOS, in an app without Material's translations.
MaterialLocalizations _materialWords(BuildContext context) =>
    Localizations.of<MaterialLocalizations>(context, MaterialLocalizations) ??
    const DefaultMaterialLocalizations();

/// The one in the app's language, by script or region first.
String? _wordFor(BuildContext context, Map<String, String> words) {
  final locale = Localizations.localeOf(context);

  return words['${locale.languageCode}_${locale.scriptCode ?? locale.countryCode}'] ??
      words[locale.languageCode];
}

/// From UIKit, without the languages that get OK either way.
const _doneWords = {
  'ar': 'تم',
  'bg': 'Готово',
  'bn': 'সম্পন্ন',
  'ca': 'Fet',
  'cs': 'Hotovo',
  'de': 'Fertig',
  'el': 'Τέλος',
  'en': 'Done',
  'es': 'OK',
  'fi': 'Valmis',
  'gu': 'પૂર્ણ',
  'he': 'סיום',
  'hi': 'पूर्ण',
  'hr': 'OK',
  'hu': 'Kész',
  'id': 'Selesai',
  'it': 'Fine',
  'ja': '完了',
  'kk': 'OK',
  'kn': 'ಮುಗಿದಿದೆ',
  'ko': '완료',
  'lt': 'Atlikta',
  'ml': 'ശരി',
  'mr': 'पूर्ण',
  'ms': 'Selesai',
  'nb': 'Ferdig',
  'nl': 'Gereed',
  'no': 'Ferdig',
  'or': 'ସମ୍ପୂର୍ଣ୍ଣ',
  'pa': 'ਹੋ ਗਿਆ',
  'ru': 'Готово',
  'sk': 'Hotovo',
  'sl': 'Dokončano',
  'sv': 'Klar',
  'ta': 'சரி',
  'te': 'పూర్తి',
  'th': 'เสร็จสิ้น',
  'tr': 'Bitti',
  'uk': 'Готово',
  'ur': 'ہو گیا',
  'vi': 'Xong',
  'zh': '完成',
};

/// From [Google's Android library](https://github.com/material-components/material-components-android/tree/master/lib/java/com/google/android/material/textfield/res),
/// its `error_icon_content_description`. Languages that say "Error" there are left out.
const _errorWords = {
  'af': 'Fout',
  'am': 'ስህተት',
  'ar': 'خطأ',
  'az': 'Xəta',
  'be': 'Памылка',
  'bg': 'Грешка',
  'bn': 'সমস্যা',
  'bs': 'Greška',
  'cs': 'Chyba',
  'da': 'Fejl',
  'de': 'Fehler',
  'el': 'Σφάλμα',
  'et': 'Viga',
  'eu': 'Errorea',
  'fa': 'خطا',
  'fi': 'Virhe',
  'fr': 'Erreur',
  'gl': 'Produciuse un erro',
  'gu': 'ભૂલ',
  'he': 'שגיאה',
  'hi': 'गड़बड़ी',
  'hr': 'Pogreška',
  'hu': 'Hiba',
  'hy': 'Սխալ',
  'is': 'Villa',
  'it': 'Errore',
  'ja': 'エラー',
  'ka': 'შეცდომა',
  'kk': 'Қате',
  'km': 'បញ្ហា',
  'kn': 'ದೋಷ',
  'ko': '오류',
  'ky': 'Ката',
  'lo': 'ຜິດພາດ',
  'lt': 'Klaida',
  'lv': 'Kļūda',
  'mk': 'Грешка',
  'ml': 'പിശക്',
  'mn': 'Алдаа',
  'mr': 'एरर',
  'ms': 'Ralat',
  'my': 'အမှား',
  'nb': 'Feil',
  'ne': 'त्रुटि',
  'nl': 'Fout',
  'no': 'Feil',
  'pa': 'ਗੜਬੜ',
  'pl': 'Błąd',
  'pt': 'Erro',
  'ro': 'Eroare',
  'ru': 'Ошибка',
  'si': 'දෝෂය',
  'sk': 'Chyba',
  'sl': 'Napaka',
  'sq': 'Gabim',
  'sr': 'Грешка',
  'sr_Latn': 'Greška',
  'sv': 'Fel',
  'sw': 'Hitilafu',
  'ta': 'பிழை',
  'te': 'ఎర్రర్',
  'th': 'ข้อผิดพลาด',
  'tr': 'Hata',
  'uk': 'Помилка',
  'ur': 'خرابی',
  'uz': 'Xato',
  'vi': 'Lỗi',
  'zh': '错误',
  'zh_Hant': '錯誤',
  'zh_HK': '錯誤',
  'zh_TW': '錯誤',
  'zu': 'Iphutha',
};
