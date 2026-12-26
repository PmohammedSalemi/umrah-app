import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/l10n/app_strings.dart';
import '../../core/responsive/responsive.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_background.dart';
import '../duas/duas_screen.dart';
import '../home/home_screen.dart';
import '../language/language_screen.dart';
import '../profile/profile_screen.dart';
import '../sai/sai_screen.dart';
import '../tawaf/tawaf_screen.dart';
import '../voice/voice_assistant.dart';

/// تطبيق المناسك: الرئيسية، الطواف، السعي، الأدعية، حسابي
/// الصفحات تُبنى عند أول زيارة فقط ثم تبقى محفوظة، فالتنقل بينها فوري
class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;
  final Set<int> _built = {0};

  static const _icons = [
    Icons.home_rounded,
    Icons.view_in_ar_rounded,
    Icons.directions_walk_rounded,
    Icons.menu_book_rounded,
    Icons.person_rounded,
  ];
  static const _keys = ['home', 'tawaf', 'sai', 'duas', 'profile'];

  void _go(int i) => setState(() {
        _index = i;
        _built.add(i);
      });

  void _goBack() {
    if (_index != 0) {
      _go(0);
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _openLanguage() => Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => const LanguageScreen(fromSettings: true),
      ));

  Widget _page(int i) {
    switch (i) {
      case 0:
        return HomeScreen(onNavigate: _go);
      case 1:
        return TawafScreen(onGoSai: () => _go(2));
      case 2:
        return SaiScreen(onDone: () => _go(0));
      case 3:
        return const DuasScreen();
      default:
        return const ProfileScreen();
    }
  }

  Widget _topBar() {
    final code = context.select<AppState, String>((a) => a.locale.languageCode).toUpperCase();
    return SizedBox(
      height: 56,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: AppColors.gold),
              onPressed: _goBack,
            ),
            const Spacer(),
            InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: _openLanguage,
              child: Container(
                height: 44,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.gold.withOpacity(0.6)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.public, size: 19, color: AppColors.gold),
                    const SizedBox(width: 6),
                    Text(code,
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    const Icon(Icons.keyboard_arrow_down, size: 18, color: AppColors.gold),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = Responsive.isWide(context);
    final extended = Responsive.of(context) == ScreenType.desktop;

    final pages = Stack(
      fit: StackFit.expand,
      children: [
        for (var i = 0; i < _keys.length; i++)
          if (_built.contains(i))
            KeyedSubtree(
              key: ValueKey('page$i'),
              child: Offstage(
                offstage: i != _index,
                // الصفحات المخفية لا تشغّل أي حركة فتبقى المعالجة خفيفة
                child: TickerMode(enabled: i == _index, child: _page(i)),
              ),
            ),
      ],
    );

    final mic = VoiceAssistant(tab: _index, onTab: _go);

    final page = AppBackground(
      child: SafeArea(
        child: Column(
          children: [
            _topBar(),
            Expanded(child: pages),
          ],
        ),
      ),
    );

    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _go(0);
      },
      child: wide
          ? Scaffold(
              floatingActionButton: mic,
              body: Row(
                children: [
                  NavigationRail(
                    backgroundColor: AppColors.bgDeep,
                    extended: extended,
                    selectedIndex: _index,
                    indicatorColor: AppColors.gold.withOpacity(0.18),
                    selectedIconTheme: const IconThemeData(color: AppColors.gold),
                    unselectedIconTheme: const IconThemeData(color: AppColors.muted),
                    onDestinationSelected: _go,
                    destinations: [
                      for (var i = 0; i < _keys.length; i++)
                        NavigationRailDestination(
                          icon: Icon(_icons[i]),
                          label: Text(context.t(_keys[i])),
                        ),
                    ],
                  ),
                  Expanded(child: page),
                ],
              ),
            )
          : Scaffold(
              floatingActionButton: mic,
              body: page,
              bottomNavigationBar: NavigationBar(
                selectedIndex: _index,
                onDestinationSelected: _go,
                destinations: [
                  for (var i = 0; i < _keys.length; i++)
                    NavigationDestination(
                      icon: Icon(_icons[i], color: AppColors.muted),
                      selectedIcon: Icon(_icons[i], color: AppColors.gold),
                      label: context.t(_keys[i]),
                    ),
                ],
              ),
            ),
    );
  }
}
