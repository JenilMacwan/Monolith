import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:testapp/home/home_screen.dart';
import 'package:testapp/profile/profile_screen.dart';
import 'package:testapp/search/search_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = const [
    NewsScreen(),
    SearchScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          border: Border(
            top: BorderSide(color: colorScheme.outlineVariant),
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: GNav(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              haptic: true,
              selectedIndex: _selectedIndex,
              onTabChange: (index) => setState(() => _selectedIndex = index),
              gap: 8,
              curve: Curves.easeOutCubic,
              duration: const Duration(milliseconds: 280),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              tabBorderRadius: 30,
              tabBorder: Border.all(color: Colors.transparent, width: 2),
              tabActiveBorder: Border.all(color: colorScheme.onSurface, width: 2),
              tabBackgroundColor: colorScheme.onSurface.withValues(alpha: 0.06),
              activeColor: colorScheme.onSurface,
              color: colorScheme.onSurfaceVariant,
              rippleColor: colorScheme.onSurface.withValues(alpha: 0.06),
              hoverColor: colorScheme.onSurface.withValues(alpha: 0.04),
              tabs: const [
                GButton(icon: Icons.home_outlined, text: 'Home'),
                GButton(icon: Icons.search, text: 'Search'),
                GButton(icon: Icons.person_outline, text: 'Profile'),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
