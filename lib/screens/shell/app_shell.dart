import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_info.dart';
import '../../core/theme.dart';
import '../../models/user_profile.dart';
import '../../state/app_scope.dart';
import '../../widgets/brand.dart';
import '../../widgets/page.dart';
import '../../widgets/profile_avatar.dart';
import '../../widgets/warm_background.dart';
import '../companion/companion_screen.dart';
import '../crisis/crisis_screen.dart';
import '../home/home_screen.dart';
import '../journal/journal_screen.dart';
import '../path/path_screen.dart';
import '../you/you_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  static const _destinations = [
    _Destination('Home', Icons.home_outlined, Icons.home_rounded),
    _Destination('Path', Icons.alt_route_outlined, Icons.alt_route_rounded),
    _Destination(
      'Companion',
      Icons.chat_bubble_outline_rounded,
      Icons.chat_bubble_rounded,
    ),
    _Destination('Journal', Icons.menu_book_outlined, Icons.menu_book_rounded),
    _Destination('You', Icons.person_outline_rounded, Icons.person_rounded),
  ];

  int _index = 0;
  final Set<int> _visited = {0};

  void _select(int index) {
    if (index == _index) return;
    HapticFeedback.selectionClick();
    setState(() {
      _index = index;
      _visited.add(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final profile = AppScope.of(context).profile;

    final screens = <Widget>[
      HomeScreen(
        onOpenPath: () => _select(1),
        onOpenYou: () => _select(4),
        onOpenJournal: () => _select(3),
      ),
      const PathScreen(),
      CompanionScreen(
        onOpenPath: () => _select(1),
        onOpenHome: () => _select(0),
      ),
      const JournalScreen(),
      const YouScreen(),
    ];

    final content = IndexedStack(
      index: _index,
      children: [
        for (var i = 0; i < screens.length; i++)
          _TabStage(
            active: i == _index,
            child: _visited.contains(i) ? screens[i] : const SizedBox.expand(),
          ),
      ],
    );
    final ambient = _ambientFor(_index);

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 980;
        if (wide) {
          return Scaffold(
            backgroundColor: AppColors.cream,
            body: Row(
              children: [
                _Sidebar(index: _index, onSelect: _select, profile: profile),
                Expanded(
                  child: WarmBackground(
                    topColor: ambient.top,
                    bottomColor: ambient.bottom,
                    child: SafeArea(child: content),
                  ),
                ),
              ],
            ),
          );
        }

        return Scaffold(
          backgroundColor: AppColors.cream,
          body: WarmBackground(
            topColor: ambient.top,
            bottomColor: ambient.bottom,
            child: SafeArea(bottom: false, child: content),
          ),
          bottomNavigationBar: _BottomBar(index: _index, onSelect: _select),
        );
      },
    );
  }

  ({Color top, Color bottom}) _ambientFor(int index) {
    return switch (index) {
      0 => (top: AppColors.glowGold, bottom: AppColors.glowSage),
      1 => (top: AppColors.glowClay, bottom: AppColors.glowGold),
      2 => (top: AppColors.glowSage, bottom: AppColors.glowClay),
      3 => (top: AppColors.glowClay, bottom: AppColors.glowSage),
      _ => (top: AppColors.glowGold, bottom: AppColors.glowClay),
    };
  }
}

/// Keeps every tab mounted so its state survives, while the newly selected tab
/// fades and rises into place.
class _TabStage extends StatelessWidget {
  const _TabStage({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, AppMotion.standard);
    return IgnorePointer(
      ignoring: !active,
      child: AnimatedOpacity(
        opacity: active ? 1 : 0,
        duration: duration,
        curve: AppMotion.ease,
        child: AnimatedSlide(
          offset: active ? Offset.zero : const Offset(0, 0.008),
          duration: duration,
          curve: AppMotion.ease,
          child: child,
        ),
      ),
    );
  }
}

class _Destination {
  const _Destination(this.label, this.icon, this.activeIcon);

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.index,
    required this.onSelect,
    required this.profile,
  });

  final int index;
  final ValueChanged<int> onSelect;
  final UserProfile? profile;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final width = 252.0 + (textScale.clamp(1, 2) - 1) * 70;
    return Container(
      width: width,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.paper, AppColors.sageSoft],
        ),
        border: Border(right: BorderSide(color: AppColors.line)),
      ),
      child: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverFillRemaining(
              hasScrollBody: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(24, 24, 24, 0),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: BrandLockup(markSize: 38, wordmarkSize: 22),
                    ),
                  ),
                  const SizedBox(height: 38),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    child: SectionLabel('Your space'),
                  ),
                  const SizedBox(height: 10),
                  for (var i = 0; i < _AppShellState._destinations.length; i++)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: _SidebarItem(
                        destination: _AppShellState._destinations[i],
                        selected: index == i,
                        onTap: () => onSelect(i),
                      ),
                    ),
                  const Spacer(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _SidebarSupport(),
                  ),
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: _SidebarProfile(
                      profile: profile,
                      onTap: () => onSelect(4),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      'v${AppInfo.version} · private demo',
                      style: AppTheme.sans(9.5, color: AppColors.muted),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 3),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: onTap,
            hoverColor: AppColors.forestSoft.withValues(alpha: 0.55),
            focusColor: AppColors.forestSoft.withValues(alpha: 0.7),
            child: AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.standard),
              curve: AppMotion.ease,
              decoration: BoxDecoration(
                color: selected ? AppColors.forestSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(13),
              ),
              child: Stack(
                children: [
                  Positioned(
                    left: 0,
                    top: 9,
                    bottom: 9,
                    child: AnimatedOpacity(
                      opacity: selected ? 1 : 0,
                      duration: AppMotion.of(context, AppMotion.quick),
                      child: Container(
                        width: 2,
                        decoration: BoxDecoration(
                          color: AppColors.forest,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        AnimatedScale(
                          scale: selected ? 1.07 : 1,
                          duration: AppMotion.of(context, AppMotion.quick),
                          curve: AppMotion.emphasize,
                          child: Icon(
                            selected
                                ? destination.activeIcon
                                : destination.icon,
                            size: 19,
                            color: selected ? AppColors.forest : AppColors.body,
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: Text(
                            destination.label,
                            softWrap: true,
                            style: AppTheme.sans(
                              13,
                              weight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: selected
                                  ? AppColors.forest
                                  : AppColors.body,
                            ),
                          ),
                        ),
                      ],
                    ),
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

class _SidebarSupport extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 13, 14, 10),
      decoration: BoxDecoration(
        color: AppColors.claySoft,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.favorite_border_rounded,
                size: 15,
                color: AppColors.clay,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Need support now?',
                  style: AppTheme.sans(
                    11.5,
                    weight: FontWeight.w700,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Free, confidential helplines. Always available.',
            style: AppTheme.sans(10.5, color: AppColors.body, height: 1.4),
          ),
          const SizedBox(height: 4),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const CrisisScreen()),
              );
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.clay,
              minimumSize: const Size(0, 32),
              padding: EdgeInsets.zero,
            ),
            child: const Text('Open support'),
          ),
        ],
      ),
    );
  }
}

class _SidebarProfile extends StatelessWidget {
  const _SidebarProfile({required this.profile, required this.onTap});

  final UserProfile? profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = profile?.pseudonym ?? 'Friend';
    final initial = profile?.initial ?? 'Y';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 6, 8),
          child: Row(
            children: [
              ProfileAvatar(initial: initial, size: 36),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTheme.sans(
                        12.5,
                        weight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                    Text(
                      'Anonymous profile',
                      style: AppTheme.sans(10, color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                size: 17,
                color: AppColors.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    final showLabels =
        textScale < 1.4 || MediaQuery.sizeOf(context).width >= 400;
    final double barHeight = showLabels
        ? 66.0 + (textScale.clamp(1, 2) - 1) * 12
        : 62.0;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
      child: Container(
        height: barHeight,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.glass,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.line),
          boxShadow: [
            BoxShadow(
              color: AppColors.forestDeep.withValues(alpha: 0.10),
              blurRadius: 26,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < _AppShellState._destinations.length; i++)
              Expanded(
                child: _BottomItem(
                  destination: _AppShellState._destinations[i],
                  selected: index == i,
                  showLabel: showLabels,
                  onTap: () => onSelect(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BottomItem extends StatelessWidget {
  const _BottomItem({
    required this.destination,
    required this.selected,
    required this.showLabel,
    required this.onTap,
  });

  final _Destination destination;
  final bool selected;
  final bool showLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppMotion.of(context, AppMotion.quick),
              curve: AppMotion.ease,
              width: 42,
              height: 28,
              decoration: BoxDecoration(
                color: selected ? AppColors.forestSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: AnimatedScale(
                scale: selected ? 1.09 : 1,
                duration: AppMotion.of(context, AppMotion.quick),
                curve: AppMotion.emphasize,
                child: Icon(
                  selected ? destination.activeIcon : destination.icon,
                  size: 19,
                  color: selected ? AppColors.forest : AppColors.muted,
                ),
              ),
            ),
            if (showLabel) ...[
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: AppMotion.of(context, AppMotion.quick),
                curve: AppMotion.ease,
                style: AppTheme.sans(
                  9.3,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? AppColors.forest : AppColors.muted,
                ),
                child: Text(destination.label, textAlign: TextAlign.center),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
