import 'dart:ui' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'core/l10n/languages.dart';
import 'core/state/app_state.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/skeleton.dart';
import 'features/geo/geo_alerts.dart';
import 'features/geo/geo_ui.dart';
import 'features/language/language_screen.dart';
import 'features/hub/hub_screen.dart';
import 'features/tawaf/tawaf_tracker.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));
  // نعرض الواجهة فورًا بمربعات تحميل، ثم نحمّل الحالة في الخلفية
  runApp(const BootApp());
}

class BootApp extends StatefulWidget {
  const BootApp({super.key});
  @override
  State<BootApp> createState() => _BootAppState();
}

class _BootAppState extends State<BootApp> {
  AppState? _state;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    final s = AppState();
    await s.load();
    if (!mounted) return;
    setState(() => _state = s);
  }

  @override
  Widget build(BuildContext context) {
    final state = _state;
    if (state == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(const Locale('ar')),
        home: const BootSkeleton(),
      );
    }
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: state),
        ChangeNotifierProvider(create: (_) => TawafTracker(state)),
        ChangeNotifierProvider(
          lazy: false, // تبدأ المراقبة مع التطبيق
          create: (_) => GeoAlerts(onAlert: showGeoAlert)..init(),
        ),
      ],
      child: const UmrahApp(),
    );
  }
}

/// يسمح بالسحب بالماوس على اللابتوب كما باللمس على الجوال
class _AppScroll extends MaterialScrollBehavior {
  const _AppScroll();
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class UmrahApp extends StatelessWidget {
  const UmrahApp({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      navigatorKey: appNavigatorKey,
      title: 'Umrah Companion',
      scrollBehavior: const _AppScroll(),
      locale: state.materialLocale,
      supportedLocales: [
        for (final c in supportedLangs)
          if (!materialUnsupported.contains(c)) Locale(c),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(state.fontScale)),
        child: Directionality(
          textDirection: state.isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: child!,
        ),
      ),
      theme: AppTheme.build(state.locale),
      home: state.onboarded ? const HubScreen() : const LanguageScreen(),
    );
  }
}
