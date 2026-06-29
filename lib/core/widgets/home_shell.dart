import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/players/presentation/pages/player_management_page.dart';
import '../providers/theme_provider.dart';

/// Bottom-nav shell. Tabs 0,2,3 are placeholders that Modules 5/4 will
/// replace with the real Dashboard / History / Profile pages - kept here so
/// the navigation skeleton (and therefore the whole app) is testable today.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  int _index = 1; // start on Players tab since that's what Module 1 delivers

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _PlaceholderTab(
        icon: Icons.dashboard_customize_outlined,
        label: 'Dashboard',
        note: 'Arrives in Module 5 - today\'s match, quick stats, top players.',
      ),
      const PlayerManagementPage(),
      const _PlaceholderTab(
        icon: Icons.history,
        label: 'Match History',
        note: 'Arrives in Module 4 - every completed match, searchable.',
      ),
      const _PlaceholderTab(
        icon: Icons.emoji_events_outlined,
        label: 'Leaderboards',
        note: 'Arrives in Module 5 - Orange Cap, Purple Cap, MVP rankings.',
      ),
    ];

    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_customize_outlined), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.groups_outlined), label: 'Players'),
          NavigationDestination(icon: Icon(Icons.history), label: 'History'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Ranks'),
        ],
      ),
      floatingActionButton: _index == 1
          ? null // PlayerManagementPage supplies its own FAB
          : FloatingActionButton.small(
              tooltip: 'Toggle dark/light mode',
              onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
              child: const Icon(Icons.brightness_6_outlined),
            ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String label;
  final String note;
  const _PlaceholderTab({required this.icon, required this.label, required this.note});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 56, color: scheme.primary.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text(label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            Text(note, textAlign: TextAlign.center, style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}
