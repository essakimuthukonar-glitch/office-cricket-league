import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../providers/player_provider.dart';
import '../widgets/player_card.dart';
import 'player_form_page.dart';

class PlayerManagementPage extends ConsumerWidget {
  const PlayerManagementPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final players = ref.watch(filteredPlayersProvider);
    final asyncPlayers = ref.watch(playersStreamProvider);
    final isAdmin = ref.watch(authStateProvider).value?.isAdmin ?? false;
    final sort = ref.watch(playerSortProvider);
    final showInactive = ref.watch(showInactivePlayersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Players'),
        actions: [
          PopupMenuButton<PlayerSort>(
            icon: const Icon(Icons.sort),
            onSelected: (s) => ref.read(playerSortProvider.notifier).state = s,
            itemBuilder: (_) => const [
              PopupMenuItem(value: PlayerSort.jersey, child: Text('Sort by Jersey #')),
              PopupMenuItem(value: PlayerSort.name, child: Text('Sort by Name')),
              PopupMenuItem(value: PlayerSort.role, child: Text('Sort by Role')),
              PopupMenuItem(value: PlayerSort.matchesPlayed, child: Text('Sort by Matches Played')),
            ],
          ),
          IconButton(
            tooltip: showInactive ? 'Hide inactive players' : 'Show inactive players',
            icon: Icon(showInactive ? Icons.visibility : Icons.visibility_off),
            onPressed: () => ref.read(showInactivePlayersProvider.notifier).state = !showInactive,
          ),
        ],
      ),
      floatingActionButton: isAdmin
          ? FloatingActionButton.extended(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PlayerFormPage()),
              ),
              icon: const Icon(Icons.person_add),
              label: const Text('Add Player'),
            )
          : null,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search by name, nickname or jersey #',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) => ref.read(playerSearchQueryProvider.notifier).state = v,
            ),
          ),
          Expanded(
            child: asyncPlayers.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Could not load players: $e')),
              data: (_) {
                if (players.isEmpty) {
                  return const Center(child: Text('No players found.'));
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.78,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: players.length,
                  itemBuilder: (context, i) {
                    final player = players[i];
                    return PlayerCard(
                      player: player,
                      isAdmin: isAdmin,
                      onTap: () {
                        // Module 5 wires this to the full Player Profile page
                        // (career graph, batting/bowling charts, achievements).
                      },
                      onEdit: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => PlayerFormPage(existing: player)),
                      ),
                      onDelete: () => _confirmDelete(context, ref, player.id, player.name),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref, String id, String name) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove player?'),
        content: Text('This removes $name from the active roster. Their historical match '
            'stats and scorecards are kept.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(ctx).colorScheme.error),
            onPressed: () {
              ref.read(playerControllerProvider).delete(id);
              Navigator.pop(ctx);
            },
            child: const Text('Remove'),
          ),
        ],
      ),
    );
  }
}
