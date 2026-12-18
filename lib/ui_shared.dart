import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'app_config.dart';
import 'l10n/app_localizations.dart';

final prefsProvider = Provider<SharedPreferencesAsync>(
  (ref) => SharedPreferencesAsync(),
);
final languageProvider = NotifierProvider<AppLanguage, String>(AppLanguage.new);

class AppLanguage extends Notifier<String> {
  @override
  String build() =>
      WidgetsBinding.instance.platformDispatcher.locale.languageCode == 'en'
      ? 'en'
      : 'ar';

  Future<void> restore() async {
    try {
      final code = await ref.read(prefsProvider).getString(AppConfig.localeKey);
      if (ref.mounted && (code == 'ar' || code == 'en')) state = code!;
    } catch (_) {
      // The current session remains usable without persistent settings.
    }
  }

  Future<void> select(String code) async {
    state = code;
    try {
      await ref.read(prefsProvider).setString(AppConfig.localeKey, code);
    } catch (_) {
      // Keep the user's language for this session.
    }
  }
}

final appearanceProvider = NotifierProvider<AppAppearance, String>(
  AppAppearance.new,
);

/// System, light or dark. Free for everyone, and remembered between launches.
class AppAppearance extends Notifier<String> {
  @override
  String build() => 'system';

  Future<void> restore() async {
    try {
      final saved = await ref
          .read(prefsProvider)
          .getString(AppConfig.appearanceKey);
      if (ref.mounted && (saved == 'light' || saved == 'dark')) state = saved!;
    } catch (_) {
      // The current session remains usable without persistent settings.
    }
  }

  Future<void> select(String mode) async {
    state = mode;
    try {
      await ref.read(prefsProvider).setString(AppConfig.appearanceKey, mode);
    } catch (_) {
      // Keep the choice for this session.
    }
  }
}

/// Latin digits (0-9) in every language, Arabic included: Muhammad's rule
/// for all apps. Store-formatted prices can arrive with Arabic-Indic or
/// Extended Arabic-Indic digits depending on the store locale, so every
/// price string is normalised through [latinDigits] before it is shown.
String latinDigits(String text) => text.replaceAllMapped(
  RegExp('[\u0660-\u0669\u06f0-\u06f9]'),
  (m) => '${m[0]!.codeUnitAt(0) % 16}',
);

extension Digits on BuildContext {
  bool get isArabic => Localizations.localeOf(this).languageCode == 'ar';

  /// Always Latin digits, whatever the UI language.
  String num(int value) => '$value';
}

extension L10n on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this)!;
}

/// The status bar sits on the app's own surface, so its icons must be chosen
/// from that colour rather than from the app bar's. Guessing from a transparent
/// or theme-default bar colour is how light icons end up on a cream background.
SystemUiOverlayStyle overlayStyleFor(Color surface) {
  final dark = surface.computeLuminance() > 0.5;
  final icons = dark ? Brightness.dark : Brightness.light;
  return SystemUiOverlayStyle(
    statusBarColor: surface,
    statusBarIconBrightness: icons,
    // iOS reports the opposite: the brightness of the bar itself.
    statusBarBrightness: dark ? Brightness.light : Brightness.dark,
    systemNavigationBarColor: surface,
    systemNavigationBarIconBrightness: icons,
  );
}

ThemeData buildTheme(Brightness brightness, {bool arabic = false}) {
  final dark = brightness == Brightness.dark;
  final colors =
      ColorScheme.fromSeed(
        seedColor: AppConfig.seed,
        brightness: brightness,
      ).copyWith(
        primary: dark ? AppConfig.primaryDark : AppConfig.primaryLight,
        onPrimary: dark ? AppConfig.onPrimaryDark : AppConfig.onPrimaryLight,
        surface: dark ? AppConfig.surfaceDark : AppConfig.surfaceLight,
        onSurface: dark ? AppConfig.onSurfaceDark : AppConfig.onSurfaceLight,
        surfaceContainerHigh: dark
            ? AppConfig.containerHighDark
            : AppConfig.containerHighLight,
        secondaryContainer: dark
            ? AppConfig.secondaryContainerDark
            : AppConfig.secondaryContainerLight,
        onSecondaryContainer: dark
            ? AppConfig.onSecondaryContainerDark
            : AppConfig.onSecondaryContainerLight,
        tertiaryContainer: dark
            ? AppConfig.tertiaryContainerDark
            : AppConfig.tertiaryContainerLight,
        onTertiaryContainer: dark
            ? AppConfig.onTertiaryContainerDark
            : AppConfig.onTertiaryContainerLight,
        outlineVariant: dark
            ? AppConfig.outlineVariantDark
            : AppConfig.outlineVariantLight,
      );
  final base = ThemeData(
    useMaterial3: true,
    // English is named too, not left to the device. A null family means the
    // platform picks, so a capture (or a phone) would stand in a system face
    // and hide whatever the app actually draws.
    fontFamily: arabic ? 'Almarai' : 'NotoLatin',
    fontFamilyFallback: arabic ? const ['NotoLatin'] : const ['Almarai'],
    colorScheme: colors,
  );
  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(24));
  return base.copyWith(
    textTheme: base.textTheme.copyWith(
      headlineMedium: base.textTheme.headlineMedium?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.25,
      ),
      titleMedium: base.textTheme.titleMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
      ),
      bodyMedium: base.textTheme.bodyMedium?.copyWith(
        fontSize: 18,
        height: 1.5,
      ),
    ),
    scaffoldBackgroundColor: colors.surface,
    cardTheme: CardThemeData(shape: shape, elevation: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
      systemOverlayStyle: overlayStyleFor(colors.surface),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 60),
        shape: shape,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 60),
        shape: shape,
      ),
    ),
    // Slim bottom bar: 64dp instead of the default 80dp, smaller icons
    // and labels, still a comfortable touch target. The banner sits
    // fully above it, so the pair takes far less of the screen.
    navigationBarTheme: NavigationBarThemeData(
      height: 64,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(
          fontFamily: arabic ? 'Almarai' : 'NotoLatin',
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      iconTheme: const WidgetStatePropertyAll(IconThemeData(size: 22)),
    ),
  );
}

class FocusPage extends StatelessWidget {
  const FocusPage({
    super.key,
    required this.title,
    required this.children,
    this.eyebrow,
    this.description,
    this.actions,
    this.headerActions,
    this.icon,
    this.back,
  });
  final String title;
  final String? eyebrow, description;
  final IconData? icon;
  final List<Widget> children;
  final List<Widget>? actions, headerActions;
  final VoidCallback? back;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: back == null ? null : BackButton(onPressed: back),
        title: Text(title, style: theme.textTheme.titleLarge),
        actions: headerActions,
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: AppConfig.pageWidthFor(context),
            ),
            child: Column(
              children: [
                // The content takes the height it needs and no more, so a
                // short page does not leave a dead band between its last line
                // and the action bar. When the content is taller than the
                // screen the list fills it and scrolls, and the bar stays put.
                Flexible(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppConfig.pagePadding,
                        16,
                        AppConfig.pagePadding,
                        24,
                      ),
                      child: ConstrainedBox(
                        // Short pages (paywall, policy) sit centred instead of
                        // leaving a dead empty band above the pinned actions;
                        // long pages grow past the viewport and scroll.
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight - 40,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (icon != null)
                              Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: IconBadge(icon!),
                              ),
                            if (eyebrow != null) ...[
                              const SizedBox(height: 16),
                              Text(
                                eyebrow!,
                                style: theme.textTheme.labelLarge!.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Text(
                              title,
                              style: theme.textTheme.headlineMedium!.copyWith(
                                fontWeight: FontWeight.w800,
                                height: 1.22,
                              ),
                            ),
                            if (description != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                description!,
                                style: theme.textTheme.bodyLarge!.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  height: 1.48,
                                ),
                              ),
                            ],
                            const SizedBox(height: 24),
                            ...children,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                if (actions != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppConfig.pagePadding,
                      8,
                      AppConfig.pagePadding,
                      12,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: actions!,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A "goes somewhere" chevron that points the way the language reads: left in
/// Arabic, right in English. A hardcoded one is wrong in exactly one language.
Widget forwardChevron(BuildContext context) => Icon(
  Directionality.of(context) == TextDirection.rtl
      ? Icons.chevron_left
      : Icons.chevron_right,
);

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.icon,
    required this.title,
    required this.hint,
    required this.onTap,
  });
  final IconData icon;
  final String title, hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Row(
            children: [
              IconBadge(icon),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hint,
                      style: theme.textTheme.bodyMedium!.copyWith(
                        color: colors.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Icon(
                Directionality.of(context) == TextDirection.rtl
                    ? Icons.chevron_left
                    : Icons.chevron_right,
                color: colors.onSurfaceVariant,
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class IconBadge extends StatelessWidget {
  const IconBadge(this.icon, {super.key});
  final IconData icon;
  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.primaryContainer,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Icon(icon, color: colors.onPrimaryContainer, size: 26),
    );
  }
}

class PolicyPage extends StatelessWidget {
  const PolicyPage({super.key, required this.terms});
  final bool terms;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FocusPage(
      title: terms ? l.terms : l.privacy,
      icon: terms ? Icons.description_outlined : Icons.lock_outline,
      children: [
        Text(
          terms ? l.termsBody : l.privacyBody,
          style: Theme.of(context).textTheme.bodyLarge!.copyWith(height: 1.58),
        ),
        const SizedBox(height: 20),
        OutlinedButton.icon(
          onPressed: () async {
            final uri = terms ? AppConfig.terms : AppConfig.portfolioPrivacy;
            bool opened = false;
            try {
              opened = await launchUrl(
                uri,
                mode: LaunchMode.externalApplication,
              );
            } catch (_) {
              /* Leave the in-app copy available. */
            }
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l.cannotOpen)));
            }
          },
          icon: const Icon(Icons.open_in_new),
          label: Text(terms ? l.fullTerms : l.portfolioPrivacy),
        ),
      ],
    );
  }
}

/// The day's real numbers, counted from what was actually marked done.

/// Parent gate (2026-12-18): children view the boards, so purchases and
/// external links sit behind a simple sum only an adult answers quickly.
/// Returns true when the adult solved it. Latin digits in both languages.
Future<bool> showParentGate(BuildContext context) async {
  final ar = Localizations.localeOf(context).languageCode == 'ar';
  final now = DateTime.now();
  final a = 6 + now.minute % 7;
  final b = 5 + now.second % 8;
  final controller = TextEditingController();
  final ok = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(ar ? 'للكبار فقط' : 'For grown-ups'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            ar
                ? 'اسأل ولي الأمر أن يحل هذا: $a + $b = ؟'
                : 'Ask a parent to solve this: $a + $b = ?',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: InputDecoration(labelText: ar ? 'الجواب' : 'Answer'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: Text(ar ? 'إلغاء' : 'Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(
            dialogContext,
          ).pop(int.tryParse(controller.text.trim()) == a + b),
          child: Text(ar ? 'تأكيد' : 'Confirm'),
        ),
      ],
    ),
  );
  controller.dispose();
  return ok ?? false;
}
