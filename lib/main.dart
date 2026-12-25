import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'ads/ads_init.dart';
import 'ads/banner_ad_bar.dart';
import 'ads/fullscreen_ads.dart';
import 'ads/native_ad_card.dart';
import 'app_config.dart';
import 'core/clock.dart';
import 'art.dart';
import 'l10n/app_localizations.dart';
import 'pro.dart';
import 'schedule.dart';
import 'services/reminder.dart';
import 'ui_shared.dart';
import 'upgrade/pro_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  unawaited(AdsInit.start().then((_) => FullScreenAds.preloadAll()));
  unawaited(ProStore.instance.start());
  unawaited(Reminder.init());
  runApp(
    ProviderScope(
      overrides: [
        proLibraryCountsProvider.overrideWith((ref) {
          final library = ref.watch(libraryProvider).asData?.value;
          return library == null
              ? null
              : (
                routines: library.routines.length,
                cards: library.cards.length,
                firstThen: library.firstThen.length,
              );
        }),
      ],
      child: const ScheduleApp(),
    ),
  );
}

final libraryProvider = FutureProvider<Library>(
  (ref) => Library.load(rootBundle),
);

final boardProvider = NotifierProvider<BoardNotifier, BoardState>(
  BoardNotifier.new,
);

class BoardNotifier extends Notifier<BoardState> {
  static const storageKey = 'roidnet.schedule.v1';

  @override
  BoardState build() => const BoardState();

  Future<void> restore() async {
    try {
      final raw = await SharedPreferencesAsync().getString(storageKey);
      if (raw == null || !ref.mounted) return;
      state = BoardState.decode(raw);
    } catch (_) {
      // A corrupt record must not lock the parent out of the app.
    }
  }

  void _save(BoardState next) {
    state = next;
    unawaited(
      SharedPreferencesAsync().setString(storageKey, next.encode()).catchError(
        (_) {},
      ),
    );
  }

  void toggle(String cardId, DateTime now) => _save(
    state.isDone(cardId, now)
        ? state.withUndone(cardId, now)
        : state.withDone(cardId, now),
  );

  void useRoutine(String id) => _save(state.withRoutine(id));

  void setName(String name) => _save(
    state.copyWith(childName: name.trim(), onboarded: true),
  );

  void skipOnboarding() => _save(state.copyWith(onboarded: true));

  void toggleFavourite(String id) => _save(state.withFavourite(id));

  void addBoard(FirstThen board) => _save(state.withBoard(board));

  void removeBoard(String id) => _save(state.withoutBoard(id));

  void resetDay() => _save(state.resetDay(AppClock.now()));
}

Future<bool> watchRewardedForPro(BuildContext context, WidgetRef ref) async {
  if (!context.mounted) return false;
  final l = context.l;
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(ctx.l.rewardedConfirmTitle),
      content: Text(ctx.l.rewardedConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(ctx.l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(ctx.l.watchNow),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return false;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(l.adLoading), duration: const Duration(seconds: 2)),
  );
  final outcome = await FullScreenAds.showRewarded();
  if (!context.mounted) return false;
  switch (outcome) {
    case RewardedOutcome.earned:
      await ref.read(rewardedUnlocksProvider.notifier).unlock(
        ProZones.library,
      );
      return true;
    case RewardedOutcome.dismissed:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.rewardedDismissed)));
      return false;
    case RewardedOutcome.failed:
    case RewardedOutcome.unavailable:
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l.adFailed)));
      return false;
  }
}

/// The rewarded entry, visible on the main tabs before the free content
/// runs out (not only on the paywall): watch one ad, everything opens for
/// 24 hours. Hidden for Pro and while a rewarded unlock is active.
class RewardedEntry extends ConsumerWidget {
  const RewardedEntry({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (libraryOpen(ref)) return const SizedBox.shrink();
    final l = context.l;
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.tertiaryContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l.watchAdUnlock,
              style: theme.textTheme.titleMedium!.copyWith(
                color: theme.colorScheme.onTertiaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l.rewardedConfirmBody,
              style: TextStyle(
                color: theme.colorScheme.onTertiaryContainer,
              ),
            ),
            const SizedBox(height: 10),
            FilledButton.icon(
              onPressed: () => watchRewardedForPro(context, ref),
              icon: const Icon(Icons.play_circle_outline),
              label: Text(l.watchAd),
            ),
          ],
        ),
      ),
    );
  }
}

class ScheduleApp extends ConsumerStatefulWidget {
  const ScheduleApp({super.key});
  @override
  ConsumerState<ScheduleApp> createState() => _AppState();
}

class _AppState extends ConsumerState<ScheduleApp>
    with WidgetsBindingObserver {
  late final GoRouter router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => const Shell()),
      GoRoute(path: '/settings', builder: (_, _) => const Shell(tab: 4)),
      GoRoute(
        path: '/privacy',
        builder: (_, _) => const PolicyPage(terms: false),
      ),
      GoRoute(path: '/terms', builder: (_, _) => const PolicyPage(terms: true)),
      GoRoute(
        path: '/routine/:id',
        builder: (_, state) => RoutinePage(id: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/play/:id',
        builder: (_, state) => RoutinePlayer(id: state.pathParameters['id']!),
      ),
    ],
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.read(languageProvider.notifier).restore();
      ref.read(appearanceProvider.notifier).restore();
      ref.read(boardProvider.notifier).restore();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// App-open ad wiring: preload when the app goes to the background, show
  /// on a warm return (never cold launch, never during onboarding, capped
  /// inside FullScreenAds). This observer was missing, so the app-open ad
  /// loaded but could never show.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
        FullScreenAds.onPaused();
      case AppLifecycleState.resumed:
        unawaited(
          FullScreenAds.onResumed(
            onboardingDone: ref.read(boardProvider).onboarded,
          ),
        );
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    debugShowCheckedModeBanner: false,
    locale: Locale(ref.watch(languageProvider)),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    theme: buildTheme(
      Brightness.light,
      arabic: ref.watch(languageProvider) == 'ar',
    ),
    darkTheme: buildTheme(
      Brightness.dark,
      arabic: ref.watch(languageProvider) == 'ar',
    ),
    themeMode: switch (ref.watch(appearanceProvider)) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    },
    routerConfig: router,
  );
}

/// The picture for a card. One map, so a new card in the content picks an
/// existing picture and never a blank box.
IconData cardIcon(String name) => switch (name) {
  'wake' => Icons.alarm,
  'sun' => Icons.wb_sunny_outlined,
  'moon' => Icons.bedtime_outlined,
  'bed' => Icons.bed_outlined,
  'water' => Icons.water_drop_outlined,
  'shirt' => Icons.checkroom,
  'dress' => Icons.woman_outlined,
  'trousers' => Icons.accessibility_new,
  'coat' => Icons.dry_cleaning_outlined,
  'sock' => Icons.shopping_bag_outlined,
  'shoe' => Icons.directions_walk,
  'hat' => Icons.face_retouching_natural,
  'scarf' => Icons.air,
  'glove' => Icons.back_hand_outlined,
  'belt' => Icons.horizontal_rule,
  'glasses' => Icons.visibility_outlined,
  'teeth' => Icons.sentiment_satisfied_outlined,
  'brush' => Icons.brush_outlined,
  'hands' => Icons.wash_outlined,
  'soap' => Icons.bubble_chart_outlined,
  'towel' => Icons.dry_outlined,
  'bath' => Icons.bathtub_outlined,
  'toilet' => Icons.wc_outlined,
  'tissue' => Icons.medical_services_outlined,
  'lotion' => Icons.spa_outlined,
  'nail' => Icons.content_cut,
  'spray' => Icons.blur_on,
  'ear' => Icons.hearing_outlined,
  'food' => Icons.restaurant_outlined,
  'spoon' => Icons.restaurant_menu,
  'plate' => Icons.local_dining_outlined,
  'cup' => Icons.local_cafe_outlined,
  'table' => Icons.table_restaurant_outlined,
  'bag' => Icons.backpack_outlined,
  'school' => Icons.school_outlined,
  'book' => Icons.menu_book_outlined,
  'paper' => Icons.description_outlined,
  'clock' => Icons.schedule,
  'calendar' => Icons.calendar_month_outlined,
  'blocks' => Icons.view_module_outlined,
  'toy' => Icons.toys_outlined,
  'puzzle' => Icons.extension_outlined,
  'ball' => Icons.sports_soccer,
  'bike' => Icons.pedal_bike,
  'car' => Icons.directions_car_outlined,
  'bus' => Icons.directions_bus_outlined,
  'art' => Icons.palette_outlined,
  'music' => Icons.music_note_outlined,
  'tidy' => Icons.cleaning_services_outlined,
  'basket' => Icons.shopping_basket_outlined,
  'bin' => Icons.delete_outline,
  'broom' => Icons.cleaning_services,
  'plant' => Icons.local_florist_outlined,
  'pet' => Icons.pets_outlined,
  'home' => Icons.home_outlined,
  'door' => Icons.door_front_door_outlined,
  'key' => Icons.vpn_key_outlined,
  'park' => Icons.park_outlined,
  'shop' => Icons.storefront_outlined,
  'ticket' => Icons.confirmation_number_outlined,
  'money' => Icons.payments_outlined,
  'doctor' => Icons.medical_information_outlined,
  'thermometer' => Icons.thermostat,
  'pill' => Icons.medication_outlined,
  'bandage' => Icons.healing_outlined,
  'mask' => Icons.masks_outlined,
  'walk' => Icons.directions_walk_outlined,
  'wind' => Icons.air_outlined,
  'happy' => Icons.sentiment_very_satisfied_outlined,
  'sad' => Icons.sentiment_dissatisfied_outlined,
  'angry' => Icons.sentiment_very_dissatisfied_outlined,
  'scared' => Icons.sentiment_neutral_outlined,
  'tired' => Icons.nightlight_outlined,
  'quiet' => Icons.volume_off_outlined,
  'rest' => Icons.self_improvement_outlined,
  'talk' => Icons.chat_bubble_outline,
  'hand' => Icons.pan_tool_outlined,
  'star' => Icons.star_outline,
  'family' => Icons.family_restroom,
  'tv' => Icons.tv_outlined,
  'tablet' => Icons.tablet_mac_outlined,
  'scissors' => Icons.content_cut,
  'mirror' => Icons.crop_portrait,
  'bubble' => Icons.bubble_chart,
  'eye' => Icons.visibility,
  'alarm' => Icons.alarm,
  'apple' => Icons.apple,
  'bag-out' => Icons.shopping_bag,
  'balloon' => Icons.celebration,
  'bed-tidy' => Icons.bed,
  'biscuit' => Icons.cookie,
  'books' => Icons.auto_stories,
  'bowl' => Icons.ramen_dining,
  'buttons' => Icons.checkroom,
  'cake' => Icons.cake,
  'calm' => Icons.spa,
  'camera' => Icons.camera,
  'car-seat' => Icons.child_friendly,
  'cart' => Icons.shopping_cart,
  'cat' => Icons.pets,
  'chair' => Icons.chair,
  'change-plan' => Icons.published_with_changes,
  'check' => Icons.check,
  'chew' => Icons.restaurant,
  'chicken' => Icons.set_meal,
  'clear' => Icons.clear,
  'cloud' => Icons.cloud,
  'coat-hook' => Icons.checkroom,
  'comb' => Icons.brush,
  'corner' => Icons.crop_square,
  'crayon' => Icons.draw,
  'cuddle' => Icons.child_care,
  'curtains' => Icons.curtains,
  'dentist' => Icons.medical_services,
  'desk' => Icons.desk,
  'desk-tidy' => Icons.desk,
  'dishes' => Icons.countertops,
  'draw' => Icons.draw,
  'drink' => Icons.local_drink,
  'dua' => Icons.front_hand,
  'egg' => Icons.egg,
  'face' => Icons.face,
  'face-calm' => Icons.sentiment_satisfied,
  'face-sad' => Icons.sentiment_dissatisfied,
  'floor' => Icons.cleaning_services,
  'floss' => Icons.health_and_safety,
  'folder-open' => Icons.folder_open,
  'fork' => Icons.restaurant,
  'fruit' => Icons.apple,
  'gate' => Icons.fence,
  'get-up' => Icons.wb_sunny,
  'gift' => Icons.card_giftcard,
  'glue' => Icons.push_pin,
  'greet' => Icons.waving_hand,
  'guest' => Icons.person,
  'haircut' => Icons.content_cut,
  'heart' => Icons.favorite,
  'help' => Icons.help,
  'home-again' => Icons.home,
  'homework' => Icons.assignment,
  'homework-folder' => Icons.folder,
  'hospital' => Icons.local_hospital,
  'hug' => Icons.volunteer_activism,
  'jacket' => Icons.checkroom,
  'laces' => Icons.link,
  'laundry' => Icons.local_laundry_service,
  'library-return' => Icons.local_library,
  'list' => Icons.list,
  'listen' => Icons.hearing,
  'lunch' => Icons.lunch_dining,
  'map' => Icons.map,
  'medicine' => Icons.medication,
  'milk' => Icons.emoji_food_beverage,
  'nails' => Icons.content_cut,
  'napkin' => Icons.table_restaurant,
  'outings' => Icons.directions_walk,
  'pack-away' => Icons.inventory_2,
  'paint' => Icons.palette,
  'pay' => Icons.payments,
  'pencil' => Icons.edit,
  'phone' => Icons.phone,
  'plane' => Icons.flight,
  'plaster' => Icons.healing,
  'play' => Icons.toys,
  'pool' => Icons.pool,
  'pray' => Icons.self_improvement,
  'prayer' => Icons.mosque,
  'quran' => Icons.menu_book,
  'read-story' => Icons.auto_stories,
  'rice' => Icons.rice_bowl,
  'sandwich' => Icons.lunch_dining,
  'say-feeling' => Icons.record_voice_over,
  'seat' => Icons.chair,
  'share' => Icons.share,
  'shoes' => Icons.directions_walk,
  'shoes-away' => Icons.shelves,
  'shower' => Icons.shower,
  'sleep' => Icons.bedtime,
  'snack' => Icons.cookie,
  'sponge' => Icons.soap,
  'start' => Icons.start,
  'story' => Icons.auto_stories,
  'syringe' => Icons.vaccines,
  'table-talk' => Icons.table_restaurant,
  'tap' => Icons.touch_app,
  'teddy' => Icons.toys,
  'thank' => Icons.favorite,
  'tooth' => Icons.health_and_safety,
  'toys' => Icons.toys,
  'trash' => Icons.delete,
  'tree' => Icons.park,
  'umbrella' => Icons.umbrella,
  'underwear' => Icons.checkroom,
  'uniform' => Icons.badge,
  'vegetable' => Icons.eco,
  'washer' => Icons.local_laundry_service,
  'window' => Icons.window,
  _ => Icons.check_circle_outline,
};

String categoryLabel(BuildContext c, String cat) => switch (cat) {
  'morning' => c.l.catMorning,
  'hygiene' => c.l.catHygiene,
  'dressing' => c.l.catDressing,
  'meals' => c.l.catMeals,
  'school' => c.l.catSchool,
  'homework' => c.l.catHomework,
  'play' => c.l.catPlay,
  'tidy' => c.l.catTidy,
  'bedtime' => c.l.catBedtime,
  'outings' => c.l.catOutings,
  'health' => c.l.catHealth,
  'feelings' => c.l.catFeelings,
  'family' => c.l.catFamily,
  _ => c.l.catSpecial,
};

/// Each group of cards has its own tint, so a screen of pictures still has
/// order to it. Four tints, used in rotation, keep the hand consistent.
Color categoryTint(ThemeData theme, String cat) => switch (cat) {
  'morning' || 'school' || 'homework' => AppConfig.artMarigoldLight,
  'hygiene' || 'dressing' || 'health' => AppConfig.artTealLight,
  'meals' || 'play' || 'family' => AppConfig.artCoralLight,
  'tidy' || 'outings' => AppConfig.artTealLight,
  'bedtime' || 'feelings' => AppConfig.artCoralLight,
  _ => AppConfig.artMarigoldLight,
}.withValues(alpha: 0.22);

class Shell extends ConsumerStatefulWidget {
  const Shell({super.key, this.tab = 0});
  final int tab;
  @override
  ConsumerState<Shell> createState() => _ShellState();
}

class _ShellState extends ConsumerState<Shell> {
  late int _tab = widget.tab;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final board = ref.watch(boardProvider);
    final library = ref.watch(libraryProvider);
    if (!board.onboarded) return const Onboarding();
    return Scaffold(
      appBar: AppBar(
        // The bar carries the app's own name, in the language the phone is
        // reading, not the studio wordmark: this is the name a parent sees
        // while they use the app and the name they will look for in the store.
        title: Text(
          Localizations.localeOf(context).languageCode == 'ar'
              ? AppConfig.nameAr
              : AppConfig.nameEn,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.titleMedium!.copyWith(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
        actions: [
          IconButton(
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => setState(() => _tab = 4),
          ),
        ],
      ),
      body: library.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(child: Text(l.tryAgain)),
        data: (data) => IndexedStack(
          index: _tab,
          children: [
            TodayTab(
              library: data,
              onChooseRoutine: () => setState(() => _tab = 1),
            ),
            RoutinesTab(library: data),
            FirstThenTab(library: data),
            CardsTab(library: data),
            const SettingsTab(),
          ],
        ),
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const BannerAdBar(),
          NavigationBar(
            // Settings is opened from the app bar and has no destination of
            // its own, so the bar keeps a valid index while it is showing.
            selectedIndex: _tab < 4 ? _tab : 0,
            onDestinationSelected: (i) => setState(() => _tab = i),
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.today_outlined),
                label: l.homeTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.list_alt_outlined),
                label: l.routinesTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.swap_horiz),
                label: l.firstThenTab,
              ),
              NavigationDestination(
                icon: const Icon(Icons.grid_view_outlined),
                label: l.cardsTab,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class Onboarding extends ConsumerStatefulWidget {
  const Onboarding({super.key});
  @override
  ConsumerState<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<Onboarding> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppConfig.pageWidth),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppConfig.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 32),
                  const Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: IconBadge(Icons.view_timeline_outlined),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    l.welcomeTitle,
                    style: theme.textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    l.welcomeBody(
                      ref.watch(libraryProvider).asData?.value.routines.length ??
                          0,
                      ref.watch(libraryProvider).asData?.value.cards.length ?? 0,
                    ),
                    style: theme.textTheme.bodyLarge!.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: InputDecoration(
                      labelText: l.childNameLabel,
                      hintText: l.childNameHint,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => ref
                        .read(boardProvider.notifier)
                        .setName(_name.text),
                    child: Text(l.startButton),
                  ),
                  TextButton(
                    onPressed: () =>
                        ref.read(boardProvider.notifier).skipOnboarding(),
                    child: Text(l.skipForNow),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TodayTab extends ConsumerWidget {
  const TodayTab({super.key, required this.library, required this.onChooseRoutine});
  final Library library;
  final VoidCallback onChooseRoutine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final board = ref.watch(boardProvider);
    final now = AppClock.now();
    final routine = library.routine(board.routineId);
    final steps = library.stepsOf(routine);
    final done = board.doneCount(now, steps);
    final current = board.nowCard(now, steps);
    final next = board.nextCard(now, steps);
    final name = board.childName.isEmpty ? l.childNameLabel : board.childName;

    if (routine != null && !libraryOpen(ref) && !library.routineIsFree(routine)) {
      // The today board is free, but a locked routine stays locked here too:
      // choosing it during a rewarded unlock does not keep it open after.
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConfig.pagePadding,
          8,
          AppConfig.pagePadding,
          24,
        ),
        children: [
          const Icon(Icons.lock_outline, size: 56),
          const SizedBox(height: 12),
          Text(
            l.lockedTitle,
            style: theme.textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(l.proLockedNote),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: onChooseRoutine,
            child: Text(l.chooseRoutine),
          ),
          const SizedBox(height: 16),
          const RewardedEntry(),
        ],
      );
    }

    if (routine == null) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(
          AppConfig.pagePadding,
          8,
          AppConfig.pagePadding,
          24,
        ),
        children: [
          const PictureBadge(name: 'change-plan', size: 112),
          const SizedBox(height: 12),
          Text(
            l.noRoutineTitle,
            style: theme.textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(l.noRoutineBody),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: onChooseRoutine,
            child: Text(l.chooseRoutine),
          ),
          const SizedBox(height: 16),
          const RewardedEntry(),
        ],
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(
          l.todayEyebrow(name),
          style: theme.textTheme.labelLarge!.copyWith(
            color: theme.colorScheme.primary,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          routine.title(locale),
          style: theme.textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l.progress('$done', '${steps.length}'),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        LinearProgressIndicator(
          value: steps.isEmpty ? 0 : done / steps.length,
          minHeight: 8,
        ),
        const SizedBox(height: 16),
        if (current != null)
          _NowNextBoard(
            current: current,
            next: next,
            locale: locale,
            onDone: () => ref.read(boardProvider.notifier).toggle(current.id, now),
          ),
        const SizedBox(height: 12),
        for (final card in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: board.isDone(card.id, now)
                  ? theme.colorScheme.surfaceContainerHigh
                  : theme.colorScheme.surfaceContainerHigh.withValues(
                      alpha: 0.45,
                    ),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () =>
                    ref.read(boardProvider.notifier).toggle(card.id, now),
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      PictureBadge(
                        name: card.icon,
                        size: 62,
                        tint: categoryTint(theme, card.cat),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          card.label(locale),
                          style: theme.textTheme.titleMedium!.copyWith(
                            fontSize: 22,
                            decoration: board.isDone(card.id, now)
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                      ),
                      Icon(
                        board.isDone(card.id, now)
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        size: 28,
                        color: board.isDone(card.id, now)
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (steps.isNotEmpty && done == steps.length)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Card(
              color: theme.colorScheme.tertiaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  l.allDone,
                  style: TextStyle(
                    color: theme.colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: done == 0 ? null : () async {
                final reset = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: Text(l.resetDay),
                    content: Text(l.resetDayConfirm),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(dialogContext, false),
                          child: Text(MaterialLocalizations.of(dialogContext).cancelButtonLabel)),
                      FilledButton(onPressed: () => Navigator.pop(dialogContext, true),
                          child: Text(l.resetDay)),
                    ],
                  ),
                );
                if (context.mounted && reset == true) {
                  ref.read(boardProvider.notifier).resetDay();
                }
              },
              child: Text(l.resetDay),
            ),
            Builder(builder: (buttonContext) => OutlinedButton.icon(
              onPressed: steps.isEmpty ? null : () async {
                final box = buttonContext.findRenderObject();
                if (box is! RenderBox || !box.hasSize) return;
                final text = [routine.title(locale),
                  for (final (i, card) in steps.indexed) '${i + 1}. ${card.label(locale)}',
                ].join('\n');
                await SharePlus.instance.share(ShareParams(
                  text: text,
                  sharePositionOrigin: box.localToGlobal(Offset.zero) & box.size,
                ));
              },
              icon: const Icon(Icons.share_outlined),
              label: Text(l.shareList),
            )),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          l.streak('${board.streak}'),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),
        const NativeAdCard(),
      ],
    );
  }
}

/// The two pictures are the board; the text confirms what each picture means.
/// Directional reading order puts Now on the right in Arabic.
class _NowNextBoard extends StatelessWidget {
  const _NowNextBoard({required this.current, required this.next,
    required this.locale, required this.onDone});
  final PictureCard current;
  final PictureCard? next;
  final String locale;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final l = context.l;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _BoardPicture(
              label: l.nowLabel, card: current, locale: locale,
              fill: colors.secondaryContainer, ink: colors.onSecondaryContainer,
            )),
            if (next != null) ...[
              const SizedBox(width: 8),
              Expanded(child: _BoardPicture(
                label: l.nextLabel, card: next!, locale: locale,
                fill: colors.surfaceContainerHigh, ink: colors.onSurface,
              )),
            ],
          ],
        ),
        const SizedBox(height: 8),
        FilledButton.icon(onPressed: onDone, icon: const Icon(Icons.check),
            label: Text(l.doneLabel)),
      ],
    );
  }
}

class _BoardPicture extends StatelessWidget {
  const _BoardPicture({required this.label, required this.card,
    required this.locale, required this.fill, required this.ink});
  final String label, locale;
  final PictureCard card;
  final Color fill, ink;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(label, style: theme.textTheme.labelLarge?.copyWith(color: ink)),
            const SizedBox(height: 8),
            Center(child: LayoutBuilder(builder: (context, limits) => PictureBadge(
              name: card.icon, size: limits.maxWidth.clamp(0.0, 112.0),
              emphasis: 1, tint: categoryTint(theme, card.cat),
            ))),
            const SizedBox(height: 8),
            Text(card.label(locale), style: theme.textTheme.titleMedium?.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}

class RoutinesTab extends ConsumerWidget {
  const RoutinesTab({super.key, required this.library});
  final Library library;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final board = ref.watch(boardProvider);
    final open = libraryOpen(ref);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(
          l.routinesTitle,
          style: theme.textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.routinesIntro,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        const RewardedEntry(),
        for (final (index, routine) in library.routines.indexed) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: theme.colorScheme.surfaceContainerHigh.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  if (open || library.routineIsFree(routine)) {
                    context.push('/routine/${routine.id}');
                  } else {
                    openProOffer(context, ref);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      PictureBadge(
                        name: routine.icon,
                        size: 64,
                        tint: categoryTint(theme, routine.id),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              routine.title(locale),
                              style: theme.textTheme.titleMedium!.copyWith(
                                fontSize: 21,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            Text(
                              '${l.stepsCount('${routine.steps.length}')} · '
                              '${routine.note(locale)}',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall!.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (board.routineId == routine.id)
                        Icon(
                          Icons.check_circle,
                          color: theme.colorScheme.primary,
                        )
                      else if (open || library.routineIsFree(routine))
                        forwardChevron(context)
                      else
                        const Icon(Icons.lock_outline),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Native ad inside the routines list, early enough to be seen
          // while scrolling the free routines: labelled, removed for Pro.
          // No padding wrapper: a collapsed (no-fill) native must leave
          // zero space, not a 10px gap in the list.
          if (index == 2) const NativeAdCard(),
        ],
        if (!open)
          Card(
            color: theme.colorScheme.tertiaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.lockedTitle,
                    style: theme.textTheme.titleMedium!.copyWith(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    l.proLockedNote,
                    style: TextStyle(
                      color: theme.colorScheme.onTertiaryContainer,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class RoutinePage extends ConsumerWidget {
  const RoutinePage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final library = ref.watch(libraryProvider).asData?.value;
    final routine = library?.routine(id);
    if (library == null || routine == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.tryAgain)));
    }
    if (!libraryOpen(ref) && !library.routineIsFree(routine)) {
      // Deep link / restored route into a locked routine: fail closed.
      return Scaffold(
        appBar: AppBar(),
        body: ListView(
          padding: const EdgeInsets.all(AppConfig.pagePadding),
          children: [
            const Icon(Icons.lock_outline, size: 56),
            const SizedBox(height: 12),
            Text(
              l.lockedTitle,
              style: theme.textTheme.headlineMedium!.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(l.proLockedNote),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => openProOffer(context, ref),
              child: Text(l.unlockPro),
            ),
            const SizedBox(height: 16),
            const RewardedEntry(),
          ],
        ),
      );
    }
    final steps = library.stepsOf(routine);
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(AppConfig.pagePadding),
        children: [
          Text(
            routine.title(locale),
            style: theme.textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(routine.note(locale), style: theme.textTheme.bodyLarge),
          const SizedBox(height: 16),
          for (final (i, card) in steps.indexed)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  PictureBadge(
                    name: card.icon,
                    size: 58,
                    tint: categoryTint(theme, card.cat),
                  ),
                  const SizedBox(width: 12),
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: theme.colorScheme.surfaceContainerHigh,
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelLarge!.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      card.label(locale),
                      style: theme.textTheme.titleMedium!.copyWith(
                        fontSize: 21,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: () {
              ref.read(boardProvider.notifier).useRoutine(routine.id);
              context.push('/play/${routine.id}');
            },
            icon: const Icon(Icons.play_arrow),
            label: Text(l.startRoutine),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () {
              ref.read(boardProvider.notifier).useRoutine(routine.id);
              Navigator.of(context).maybePop();
            },
            child: Text(l.useRoutine),
          ),
        ],
      ),
    );
  }
}

/// One card at a time, full screen, for the child to look at while you do the
/// step. This is the screen a parent holds up; the list page is for planning.
class RoutinePlayer extends ConsumerStatefulWidget {
  const RoutinePlayer({super.key, required this.id});
  final String id;

  @override
  ConsumerState<RoutinePlayer> createState() => _RoutinePlayerState();
}

class _RoutinePlayerState extends ConsumerState<RoutinePlayer> {
  int _step = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final library = ref.watch(libraryProvider).asData?.value;
    final routine = library?.routine(widget.id);
    if (library == null || routine == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.tryAgain)));
    }
    if (!libraryOpen(ref) && !library.routineIsFree(routine)) {
      // Deep link / restored route into the player: fail closed.
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppConfig.pagePadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.lock_outline, size: 56),
                const SizedBox(height: 12),
                Text(l.lockedTitle, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 8),
                Text(l.proLockedNote, textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => openProOffer(context, ref),
                  child: Text(l.unlockPro),
                ),
              ],
            ),
          ),
        ),
      );
    }
    final steps = library.stepsOf(routine);
    if (steps.isEmpty) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l.tryAgain)));
    }
    final card = steps[_step.clamp(0, steps.length - 1)];
    final last = _step >= steps.length - 1;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppConfig.pagePadding),
          child: Column(
            children: [
              LinearProgressIndicator(
                value: (_step + 1) / steps.length,
                minHeight: 10,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text(
                l.stepOf('${_step + 1}', '${steps.length}'),
                style: theme.textTheme.labelLarge,
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    // This screen exists to be held up across a room: one
                    // picture, as large as the panel allows, and the words a
                    // parent says under it.
                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: categoryTint(theme, card.cat),
                        borderRadius: BorderRadius.circular(36),
                      ),
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 22),
                      child: Column(
                        children: [
                          Expanded(
                            child: LayoutBuilder(
                              builder: (context, inner) {
                                // The panel gives the picture every pixel it
                                // has: no band above it, no band below it.
                                final fit = inner.maxWidth < inner.maxHeight
                                    ? inner.maxWidth
                                    : inner.maxHeight;
                                return Center(
                                  child: PictureBadge(
                                    name: card.icon,
                                    size: fit,
                                    emphasis: 1,
                                    tint: theme.colorScheme.surface,
                                  ),
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            card.label(locale),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.displaySmall!.copyWith(
                              fontSize: 40,
                              fontWeight: FontWeight.w800,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _step == 0
                          ? null
                          : () => setState(() => _step--),
                      child: Text(l.back),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: FilledButton(
                      onPressed: () {
                        ref.read(boardProvider.notifier).toggle(
                          card.id,
                          DateTime.now(),
                        );
                        if (last) {
                          Navigator.of(context).maybePop();
                          // Natural break: the routine is finished.
                          // Capped inside (3 minutes / 3 a day, Pro off).
                          unawaited(FullScreenAds.maybeShowInterstitial());
                        } else {
                          setState(() => _step++);
                        }
                      },
                      child: Text(last ? l.done : l.nextLabel),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FirstThenTab extends ConsumerStatefulWidget {
  const FirstThenTab({super.key, required this.library});
  final Library library;
  @override
  ConsumerState<FirstThenTab> createState() => _FirstThenTabState();
}

class _FirstThenTabState extends ConsumerState<FirstThenTab> {
  String? _first;
  String? _then;

  Future<void> _pick(bool first) async {
    final locale = Localizations.localeOf(context).languageCode;
    final open = libraryOpen(ref);
    final picked = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.8,
        builder: (ctx, controller) => ListView.builder(
          controller: controller,
          itemCount: widget.library.cards.length,
          itemBuilder: (ctx, i) {
            final card = widget.library.cards[i];
            final locked = !open && !widget.library.cardIsFree(card);
            return ListTile(
              leading: Icon(cardIcon(card.icon)),
              title: Text(card.label(locale)),
              trailing: locked ? const Icon(Icons.lock_outline) : null,
              onTap: () => Navigator.pop(ctx, locked ? 'locked:${card.id}' : card.id),
            );
          },
        ),
      ),
    );
    if (picked == null) return;
    if (picked.startsWith('locked:')) {
      if (mounted) openProOffer(context, ref);
      return;
    }
    setState(() {
      if (first) {
        _first = picked;
      } else {
        _then = picked;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final board = ref.watch(boardProvider);
    final open = libraryOpen(ref);
    final firstCard = widget.library.card(_first);
    final thenCard = widget.library.card(_then);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(
          l.firstThenTitle,
          style: theme.textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.firstThenIntro,
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        const RewardedEntry(),
        _BoardSlot(
          label: l.firstCard,
          card: firstCard,
          locale: locale,
          onTap: () => _pick(true),
        ),
        const SizedBox(height: 12),
        _BoardSlot(
          label: l.thenCard,
          card: thenCard,
          locale: locale,
          onTap: () => _pick(false),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton(
                onPressed: firstCard == null || thenCard == null
                    ? null
                    : () {
                        ref.read(boardProvider.notifier).addBoard(
                          FirstThen(
                            id: 'b${DateTime.now().millisecondsSinceEpoch}',
                            first: firstCard.id,
                            then: thenCard.id,
                          ),
                        );
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(l.boardSaved)),
                        );
                      },
                child: Text(l.save),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton(
              onPressed: () => setState(() {
                _first = null;
                _then = null;
              }),
              child: Text(l.clearBoard),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (final saved in board.boards)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: theme.colorScheme.surfaceContainerHigh.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                // Tap a saved board to load it back into the slots (edit).
                onTap: () => setState(() {
                  _first = saved.first;
                  _then = saved.then;
                }),
                child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                child: Row(
                  children: [
                    PictureBadge(
                      name: widget.library.card(saved.first)?.icon ?? 'star',
                      size: 54,
                      tint: categoryTint(theme, 'outings'),
                    ),
                    const SizedBox(width: 8),
                    PictureBadge(
                      name: widget.library.card(saved.then)?.icon ?? 'star',
                      size: 54,
                      tint: categoryTint(theme, 'play'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _SavedBoardLabel(
                        first: widget.library.card(saved.first)?.label(locale),
                        then: widget.library.card(saved.then)?.label(locale),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref
                          .read(boardProvider.notifier)
                          .removeBoard(saved.id),
                      child: Text(l.remove),
                    ),
                  ],
                ),
                ),
              ),
            ),
          ),
        const SizedBox(height: 20),
        Text(
          l.readyPairs,
          style: theme.textTheme.titleMedium!.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l.freeOfTotal(
            '${widget.library.freeFirstThen}',
            '${widget.library.firstThen.length}',
          ),
          style: theme.textTheme.bodyMedium!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        // The 133 ready pairs: the first 47 (35%) are free, the rest stay
        // locked until Pro or a rewarded unlock. Tapping a free pair loads
        // it into the two slots above, ready to save.
        for (final pair in widget.library.firstThen)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: theme.colorScheme.surfaceContainerHigh.withValues(
                alpha: 0.5,
              ),
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () {
                  if (open || widget.library.firstThenIsFree(pair)) {
                    setState(() {
                      _first = pair.first;
                      _then = pair.then;
                    });
                  } else {
                    openProOffer(context, ref);
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      PictureBadge(
                        name: widget.library.card(pair.first)?.icon ?? 'star',
                        size: 54,
                        tint: categoryTint(theme, 'outings'),
                      ),
                      const SizedBox(width: 8),
                      PictureBadge(
                        name: widget.library.card(pair.then)?.icon ?? 'star',
                        size: 54,
                        tint: categoryTint(theme, 'play'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _SavedBoardLabel(
                          first: widget.library.card(pair.first)?.label(locale),
                          then: widget.library.card(pair.then)?.label(locale),
                        ),
                      ),
                      if (!open && !widget.library.firstThenIsFree(pair))
                        const Icon(Icons.lock_outline),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (!open) ...[
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () => openProOffer(context, ref),
            child: Text(l.unlockPro),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// "First, then second" on one line, in the reading direction of the language.
class _SavedBoardLabel extends StatelessWidget {
  const _SavedBoardLabel({required this.first, required this.then});
  final String? first;
  final String? then;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleSmall!.copyWith(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    );
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: first ?? ''),
          // Drawn, not typed: the bundled font has no arrow glyph, so a
          // character here reaches the screen as an empty box. The icon comes
          // from MaterialIcons, which ships with the app, and it follows the
          // reading direction.
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Icon(
                Icons.arrow_forward,
                size: 18,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
          TextSpan(text: then ?? ''),
        ],
      ),
      style: style,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _BoardSlot extends StatelessWidget {
  const _BoardSlot({
    required this.label,
    required this.card,
    required this.locale,
    required this.onTap,
  });
  final String label;
  final PictureCard? card;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      color: theme.colorScheme.secondaryContainer,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelLarge!.copyWith(
                  color: theme.colorScheme.onSecondaryContainer,
                  letterSpacing: 0.6,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  if (card == null)
                    Icon(
                      Icons.add_circle_outline,
                      size: 42,
                      color: theme.colorScheme.onSecondaryContainer,
                    )
                  else
                    PictureBadge(
                      name: card!.icon,
                      size: 84,
                      tint: theme.colorScheme.surface,
                    ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      card?.label(locale) ?? label,
                      style: theme.textTheme.headlineSmall!.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CardsTab extends ConsumerStatefulWidget {
  const CardsTab({super.key, required this.library});
  final Library library;
  @override
  ConsumerState<CardsTab> createState() => _CardsTabState();
}

class _CardsTabState extends ConsumerState<CardsTab> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final board = ref.watch(boardProvider);
    final open = libraryOpen(ref);
    final matches = [
      for (final card in widget.library.cards)
        if (_query.isEmpty ||
            card.label(locale).toLowerCase().contains(_query.toLowerCase()))
          card,
    ];
    final categories = <String>{for (final card in matches) card.cat};
    // Favourites are cards too: while a query is active they are filtered by
    // it like everything else, or a search for teeth opens on a card about
    // waking up.
    final favouriteCards = [
      for (final card in matches)
        if (board.favourites.contains(card.id)) card,
    ];
    // What each group is about to show, so a header cannot say 17 of 48 free
    // over a single matching card.
    final shownByCategory = <String, int>{};
    for (final card in matches) {
      shownByCategory[card.cat] = (shownByCategory[card.cat] ?? 0) + 1;
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(
          l.cardsTitle,
          style: theme.textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l.cardsIntro(
            widget.library.cards.length,
            widget.library.cards.map((c) => c.cat).toSet().length,
          ),
          style: theme.textTheme.bodyLarge!.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            hintText: l.searchHint,
            border: const OutlineInputBorder(),
          ),
          onChanged: (v) => setState(() => _query = v.trim()),
        ),
        const SizedBox(height: 16),
        const RewardedEntry(),
        if (favouriteCards.isNotEmpty) ...[
          Text(
            l.favourites,
            style: theme.textTheme.titleMedium!.copyWith(
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          _CardGrid(
            cards: favouriteCards,
            tile: (card, width) => _CardChip(
              card: card,
              locale: locale,
              favourite: true,
              width: width,
              locked: !open && !widget.library.cardIsFree(card),
              onTap: () {
                if (!open && !widget.library.cardIsFree(card)) {
                  openProOffer(context, ref);
                  return;
                }
                ref.read(boardProvider.notifier).toggleFavourite(card.id);
              },
            ),
          ),
          const SizedBox(height: 20),
        ],
        if (matches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(l.noResults),
          ),
        for (final cat in categories) ...[
          Padding(
            padding: const EdgeInsets.only(top: 22, bottom: 10),
            child: Row(
              children: [
                Container(
                  width: 6,
                  height: 22,
                  decoration: BoxDecoration(
                    color: categoryTint(theme, cat),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  categoryLabel(context, cat),
                  style: theme.textTheme.titleMedium!.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _query.isEmpty
                      ? l.freeOfTotal(
                          '${widget.library.freeCardsByCategory[cat] ?? 0}',
                          '${widget.library.inCategory(cat).length}',
                        )
                      : l.matchesCount(shownByCategory[cat] ?? 0),
                  style: theme.textTheme.bodySmall!.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          _CardGrid(
            cards: [
              for (final card in matches)
                if (card.cat == cat) card,
            ],
            tile: (card, width) => _CardChip(
              card: card,
              locale: locale,
              favourite: board.favourites.contains(card.id),
              width: width,
              locked: !open && !widget.library.cardIsFree(card),
              onTap: () {
                if (!open && !widget.library.cardIsFree(card)) {
                  openProOffer(context, ref);
                  return;
                }
                ref.read(boardProvider.notifier).toggleFavourite(card.id);
              },
            ),
          ),
        ],
        if (!open) ...[
          const SizedBox(height: 20),
          FilledButton(
            onPressed: () => openProOffer(context, ref),
            child: Text(l.unlockPro),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// A three-column grid of picture tiles that fills the width it is given.
///
/// The tiles are measured from the width available rather than fixed, so the
/// left and right gutters are equal in both languages and no column is the
/// only one touching an edge.
class _CardGrid extends StatelessWidget {
  const _CardGrid({required this.cards, required this.tile});
  final List<PictureCard> cards;
  final Widget Function(PictureCard card, double width) tile;

  static const double _gap = 10;

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, box) {
        final width = (box.maxWidth - _gap * 2) / 3;
        return Wrap(
          spacing: _gap,
          runSpacing: _gap,
          children: [for (final card in cards) tile(card, width)],
        );
      },
    );
  }
}

class _CardChip extends StatelessWidget {
  const _CardChip({
    required this.card,
    required this.locale,
    required this.favourite,
    required this.onTap,
    required this.width,
    this.locked = false,
  });
  final PictureCard card;
  final String locale;
  final bool favourite, locked;
  final double width;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: width,
      child: Material(
        color: favourite
            ? theme.colorScheme.secondaryContainer
            : theme.colorScheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    PictureBadge(
                      name: card.icon,
                      size: 62,
                      tint: categoryTint(theme, card.cat),
                    ),
                    if (locked)
                      Icon(
                        Icons.lock_outline,
                        size: 24,
                        color: theme.colorScheme.onSurface,
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  card.label(locale),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall!.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.onSurface,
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

class SettingsTab extends ConsumerStatefulWidget {
  const SettingsTab({super.key});
  @override
  ConsumerState<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends ConsumerState<SettingsTab> {
  bool _reminder = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final board = ref.watch(boardProvider);
    final language = ref.watch(languageProvider);
    final appearance = ref.watch(appearanceProvider);
    final pro = ref.watch(proActiveProvider);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppConfig.pagePadding,
        8,
        AppConfig.pagePadding,
        24,
      ),
      children: [
        Text(
          l.settings,
          style: theme.textTheme.headlineMedium!.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.child_care_outlined),
                title: Text(l.childProfile),
                subtitle: Text(
                  board.childName.isEmpty ? l.childNameLabel : board.childName,
                ),
                trailing: forwardChevron(context),
                onTap: _editChild,
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: Text(l.reminderTitle),
                subtitle: Text(
                  _reminder ? l.reminderOn('07:00') : l.reminderOff,
                ),
                trailing: Switch(value: _reminder, onChanged: _toggleReminder),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.translate),
                title: Text(l.language),
                trailing: Text(language == 'ar' ? l.arabic : l.english),
                onTap: () => ref
                    .read(languageProvider.notifier)
                    .select(language == 'ar' ? 'en' : 'ar'),
              ),
              ListTile(
                leading: const Icon(Icons.brightness_6_outlined),
                title: Text(l.appearance),
                trailing: Text(switch (appearance) {
                  'light' => l.light,
                  'dark' => l.dark,
                  _ => l.system,
                }),
                onTap: () => ref
                    .read(appearanceProvider.notifier)
                    .select(switch (appearance) {
                      'system' => 'light',
                      'light' => 'dark',
                      _ => 'system',
                    }),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(pro ? l.proActive : l.proTitle),
            subtitle: Text(l.proBody),
            trailing: forwardChevron(context),
            onTap: () => openProOffer(context, ref),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.restore_outlined),
            title: Text(l.restorePurchases),
            onTap: () async {
              final messenger = ScaffoldMessenger.of(context);
              final ok = await ProStore.instance.restore();
              if (!context.mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text(ok ? l.restoreDone : l.restoreNone)),
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              FutureBuilder<bool>(
                future: AdsInit.privacyOptionsRequired(),
                builder: (context, snapshot) => snapshot.data == true
                    ? ListTile(
                        leading: const Icon(Icons.ads_click_outlined),
                        title: Text(l.adPrivacyOptions),
                        onTap: () => AdsInit.showPrivacyOptions(),
                      )
                    : const SizedBox.shrink(),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: Text(l.aboutApp),
                subtitle: Text(l.website),
                trailing: const Icon(Icons.open_in_new),
                onTap: () => launchUrl(
                  AppConfig.website,
                  mode: LaunchMode.externalApplication,
                ),
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: Text(l.ourApps),
                onTap: () => SharePlus.instance.share(
                  ShareParams(
                    text: '${AppConfig.nameEn} ${AppConfig.playStore}',
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.star_outline),
                title: Text(l.rateApp),
                onTap: () async {
                  final review = InAppReview.instance;
                  if (await review.isAvailable()) {
                    await review.openStoreListing(
                      appStoreId: AppConfig.appStoreId,
                    );
                  }
                },
              ),
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l.privacy),
                onTap: () => context.push('/privacy'),
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l.terms),
                onTap: () => context.push('/terms'),
              ),
              if (language != 'ar')
                ListTile(
                  leading: const Icon(Icons.mail_outline),
                  title: Text(l.contact),
                  subtitle: Text(l.emailCta),
                  onTap: () async {
                    await launchUrl(
                      AppConfig.supportEmailUri,
                      mode: LaunchMode.externalApplication,
                    );
                  },
                ),
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: Text(l.contact),
                subtitle: Text(l.whatsappCta),
                onTap: () async {
                  await launchUrl(
                    AppConfig.getWhatsappUrl(language),
                    mode: LaunchMode.externalApplication,
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FutureBuilder<PackageInfo>(
          future: PackageInfo.fromPlatform(),
          builder: (context, snapshot) => Text(
            '${l.version(snapshot.data?.version ?? '')} · '
            '${AppConfig.developerName}',
            style: theme.textTheme.bodySmall,
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }

  Future<void> _toggleReminder(bool value) async {
    final l = context.l;
    final messenger = ScaffoldMessenger.of(context);
    if (!value) {
      await Reminder.cancel();
      if (mounted) setState(() => _reminder = false);
      return;
    }
    final allowed = await Reminder.requestPermission();
    if (!allowed) {
      messenger.showSnackBar(SnackBar(content: Text(l.reminderDenied)));
      return;
    }
    await Reminder.scheduleDaily(
      hour: 7,
      minute: 0,
      title: AppConfig.nameEn,
      body: l.reminderBody,
    );
    if (mounted) setState(() => _reminder = true);
  }

  Future<void> _editChild() async {
    final l = context.l;
    final controller = TextEditingController(
      text: ref.read(boardProvider).childName,
    );
    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.childProfile),
        content: TextField(
          controller: controller,
          decoration: InputDecoration(labelText: l.childName),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l.save),
          ),
        ],
      ),
    );
    if (saved == true) {
      ref.read(boardProvider.notifier).setName(controller.text);
    }
    controller.dispose();
  }
}
