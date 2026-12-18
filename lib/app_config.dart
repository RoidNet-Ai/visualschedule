import 'package:material_ui/material_ui.dart';

/// Every value the app reads at run time. Nothing is spelled out in a screen.
abstract final class AppConfig {
  static const nameEn = 'Visual Schedule for Kids';
  static const nameAr = 'جدول طفلي المصور';
  static const packageName = 'com.roidnet.visualschedule';
  static const packageSuffix = 'visualschedule';
  static const developerName = 'RoidNet';
  static const seed = Color(0xFF0E6F63);
  static const pageWidth = 590.0;
  /// A tablet is not a big phone: past this width the page takes a wider
  /// column and the grids take more columns, instead of one narrow phone
  /// column floating in the middle of the screen.
  static const wideBreakpoint = 700.0;
  static const pageWidthWide = 1000.0;
  static double pageWidthFor(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= wideBreakpoint
      ? pageWidthWide
      : pageWidth;
  static const pagePadding = 22.0;
  static const localeKey = 'app.locale';
  static const appearanceKey = 'app.appearance';
  static const contactEmail = 'info@roidnet.com';
  static Uri get supportEmailUri => Uri(scheme: 'mailto', path: contactEmail);
  // The owner's Syrian WhatsApp number. Never shown as text in the app.
  static const whatsappNumber = '+963933025098';
  static const appStoreId = '6848825482';

  // The app's own identity: deep morning teal on a cool paper, with coral and
  // marigold as the two drawing colours. Nothing here is shared with another
  // RoidNet app.
  static const primaryLight = Color(0xFF0E6F63);
  static const onPrimaryLight = Colors.white;
  static const surfaceLight = Color(0xFFF3F7F4);
  static const onSurfaceLight = Color(0xFF10201C);
  static const containerHighLight = Color(0xFFE1EDE7);
  static const secondaryContainerLight = Color(0xFFFFE2D6);
  static const onSecondaryContainerLight = Color(0xFF6E2A12);
  static const tertiaryContainerLight = Color(0xFFFFF0C8);
  static const onTertiaryContainerLight = Color(0xFF563900);
  static const outlineVariantLight = Color(0xFFC8DBD3);

  static const primaryDark = Color(0xFF6FD3C2);
  static const onPrimaryDark = Color(0xFF04322C);
  static const surfaceDark = Color(0xFF0D1A17);
  static const onSurfaceDark = Color(0xFFE4F1EC);
  static const containerHighDark = Color(0xFF1A2B26);
  static const secondaryContainerDark = Color(0xFF48241A);
  static const onSecondaryContainerDark = Color(0xFFFFD8C8);
  static const tertiaryContainerDark = Color(0xFF46380F);
  static const onTertiaryContainerDark = Color(0xFFFFE7B4);
  static const outlineVariantDark = Color(0xFF33504A);

  // The three colours the pictures are drawn in, so every screen carries the
  // same hand: teal for the thing, coral for the accent, marigold for warmth.
  static const artInkLight = Color(0xFF10201C);
  static const artCoralLight = Color(0xFFF2683C);
  static const artMarigoldLight = Color(0xFFF5B32B);
  static const artTealLight = Color(0xFF0E6F63);
  static const artPaperLight = Color(0xFFFFFDF9);

  static const artInkDark = Color(0xFFE4F1EC);
  static const artCoralDark = Color(0xFFFF8E68);
  static const artMarigoldDark = Color(0xFFFFC85C);
  static const artTealDark = Color(0xFF6FD3C2);
  static const artPaperDark = Color(0xFF16241F);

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
        : 'Hello, I need help with the ($appName) app.';
    return Uri.https('wa.me', '/${whatsappNumber.replaceAll('+', '')}', {
      'text': message,
    });
  }
}
