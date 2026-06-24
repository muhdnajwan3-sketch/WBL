import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../models/user_model.dart';

enum PortalSection { dashboard, createBooking, myBookings, complaints, profile }

class PortalShell extends StatelessWidget {
  final AppUser user;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final Widget child;

  const PortalShell({
    super.key,
    required this.user,
    required this.selectedIndex,
    required this.onSelect,
    required this.child,
  });

  String get _initial {
    final value = user.fullName.trim().isNotEmpty ? user.fullName : user.email;
    return value.isEmpty ? 'U' : value[0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final safeSelectedIndex =
        selectedIndex >= 0 && selectedIndex < PortalSection.values.length
        ? selectedIndex
        : PortalSection.dashboard.index;
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: Column(
        children: [
          Material(
            color: Colors.white,
            elevation: 0,
            child: SafeArea(
              bottom: false,
              child: SizedBox(
                height: wide ? 92 : 68,
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: wide ? 32 : 14),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1476),
                      child: Row(
                        children: [
                          Image.asset(
                            'assets/images/kuo-logo.png',
                            width: wide ? 94 : 62,
                          ),
                          if (wide) ...[
                            const SizedBox(width: 80),
                            _nav(
                              'Utama',
                              PortalSection.dashboard,
                              safeSelectedIndex,
                            ),
                            _nav(
                              'Buat tempahan',
                              PortalSection.createBooking,
                              safeSelectedIndex,
                            ),
                            _nav(
                              'Tempahan saya',
                              PortalSection.myBookings,
                              safeSelectedIndex,
                            ),
                            _nav(
                              'Aduan',
                              PortalSection.complaints,
                              safeSelectedIndex,
                            ),
                          ],
                          const Spacer(),
                          InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => onSelect(PortalSection.profile.index),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppTheme.lightRed,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(
                                      _initial,
                                      style: const TextStyle(
                                        color: AppTheme.primaryRed,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  if (wide) ...[
                                    const SizedBox(width: 12),
                                    ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 330,
                                      ),
                                      child: Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            user.fullName.toUpperCase(),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w800,
                                              color: AppTheme.textDark,
                                            ),
                                          ),
                                          const Text(
                                            'Pelajar',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppTheme.textMuted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  'assets/images/kuo-background.png',
                  fit: BoxFit.cover,
                ),
                Container(color: Colors.white.withValues(alpha: .82)),
                child,
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: safeSelectedIndex,
              onDestinationSelected: onSelect,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Utama',
                ),
                NavigationDestination(
                  icon: Icon(Icons.add_circle_outline),
                  selectedIcon: Icon(Icons.add_circle),
                  label: 'Buat tempahan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.event_note_outlined),
                  selectedIcon: Icon(Icons.event_note),
                  label: 'Tempahan saya',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline),
                  selectedIcon: Icon(Icons.chat_bubble),
                  label: 'Aduan',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profil',
                ),
              ],
            ),
    );
  }

  Widget _nav(String label, PortalSection section, int safeSelectedIndex) {
    final active = safeSelectedIndex == section.index;
    return InkWell(
      onTap: () => onSelect(section.index),
      child: Container(
        height: double.infinity,
        alignment: Alignment.center,
        margin: const EdgeInsets.symmetric(horizontal: 10),
        padding: const EdgeInsets.symmetric(horizontal: 18),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: active ? AppTheme.accentRed : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? AppTheme.darkRed : AppTheme.textMuted,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}

class PortalCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const PortalCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(26),
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .96),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: AppTheme.border),
    ),
    child: child,
  );
}
