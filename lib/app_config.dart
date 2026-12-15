import 'package:material_ui/material_ui.dart';

/// Every value the app reads at run time. Nothing is spelled out in a screen.
abstract final class AppConfig {
  static const nameEn = 'Visual Schedule for Kids';
  static const nameAr = 'جدول طفلي المصور';
  static const packageName = 'com.roidnet.visualschedule';
  static const packageSuffix = 'visualschedule';
  static const developerName = 'RoidNet';
  static const seed = Color(0xFFB45309);
  static const pageWidth = 590.0;
  static const pagePadding = 22.0;
  static const localeKey = 'app.locale';
  static const appearanceKey = 'app.appearance';
  static const contactEmail = 'info@roidnet.com';
  // The owner's Syrian WhatsApp number. Never shown as text in the app.
  static const whatsappNumber = '+963933025098';
  static const appStoreId = '';

  static const primaryLight = Color(0xFFB45309);
  static const onPrimaryLight = Colors.white;
  static const surfaceLight = Color(0xFFFFFBF5);
  static const onSurfaceLight = Color(0xFF2A2118);
  static const containerHighLight = Color(0xFFFDEBD3);
  static const secondaryContainerLight = Color(0xFFFFE7C2);
  static const onSecondaryContainerLight = Color(0xFF5A3410);
  static const tertiaryContainerLight = Color(0xFFD8EFE6);
  static const onTertiaryContainerLight = Color(0xFF10403A);
  static const outlineVariantLight = Color(0xFFE7D3B8);

  static const primaryDark = Color(0xFFFBBF24);
  static const onPrimaryDark = Color(0xFF3A1D00);
  static const surfaceDark = Color(0xFF241B12);
  static const onSurfaceDark = Color(0xFFF7EADA);
  static const containerHighDark = Color(0xFF382A1C);
  static const secondaryContainerDark = Color(0xFF4A3418);
  static const onSecondaryContainerDark = Color(0xFFFFDFB0);
  static const tertiaryContainerDark = Color(0xFF1E4038);
  static const onTertiaryContainerDark = Color(0xFFC9F0E2);
  static const outlineVariantDark = Color(0xFF6B5334);

  static Uri _utm(String path) =>
      Uri.https('roidnet.com', path, {'utm_source': packageSuffix});
  static Uri get terms => _utm('/links/app-terms.html');
  static Uri get portfolioPrivacy => _utm('/links/app-privacy.html');
  static Uri get ourApps => _utm('/links/apps.html');
  static Uri get whatsappChannel => _utm('/l/wa-channel/');
  static Uri get website => _utm('/');
  static Uri get playStore =>
      Uri.https('play.google.com', '/store/apps/details', {
        'id': packageName,
        'utm_source': packageSuffix,
      });

  /// The ready WhatsApp message from the RoidNet skill, verbatim.
  static Uri getWhatsappUrl(String languageCode) {
    final isArabic = languageCode == 'ar';
    final appName = isArabic ? nameAr : nameEn;
    final message = isArabic
        ? 'السلام عليكم، أنا قادم من تطبيق ($appName) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.'
        : 'Hello, I am coming from ($appName) app and I want to inquire about custom app development services.';
    return Uri.https('wa.me', '/${whatsappNumber.replaceAll('+', '')}', {
      'text': message,
    });
  }
}
