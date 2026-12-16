
import 'package:material_ui/material_ui.dart';

import '../../data/player_repository.dart';
import '../../domain/player.dart';

class PlayersScreen extends StatefulWidget {
  final PlayerRepository repository;

  const PlayersScreen({
    super.key,
    required this.repository,
  });

  @override
  State<PlayersScreen> createState() => _PlayersScreenState();
}

class _PlayersScreenState extends State<PlayersScreen> {
  late Future<List<Player>> _playersFuture;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _playersFuture = widget.repository.loadAll();
  }

  Future<void> _editPlayer([Player? player]) async {
    final nameController = TextEditingController(
      text: player?.name ?? '',
    );

    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            player == null ? 'Nuovo profilo' : 'Modifica profilo',
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            maxLength: 30,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Nome giocatore',
            ),
            onSubmitted: (value) {
              if (value.trim().isNotEmpty) {
                Navigator.pop(dialogContext, value.trim());
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () {
                final value = nameController.text.trim();
                if (value.isNotEmpty) {
                  Navigator.pop(dialogContext, value);
                }
              },
              child: const Text('Salva'),
            ),
          ],
        );
      },
    );

    nameController.dispose();

    if (name == null || !mounted) return;

    try {
      final updated = player == null
          ? Player(
        id: 'player-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        createdAt: DateTime.now(),
      )
          : player.copyWith(name: name);

      await widget.repository.save(updated);

      if (!mounted) return;

      setState(_reload);
    } catch (error) {
      if (!mounted) return;
      _showError('Impossibile salvare il profilo: $error');
    }
  }

  Future<void> _deletePlayer(Player player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Eliminare il profilo?'),
          content: Text(
            'Vuoi eliminare il profilo "${player.name}"? '
                'Le partite già registrate manterranno i dati storici.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Annulla'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Elimina'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await widget.repository.delete(player.id);

      if (!mounted) return;

      setState(_reload);
    } catch (error) {
      if (!mounted) return;
      _showError('Impossibile eliminare il profilo: $error');
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF080F18),
      appBar: AppBar(
        title: const Text('PROFILI GIOCATORE'),
        backgroundColor: const Color(0xFF080F18),
        foregroundColor: const Color(0xFF63D8F5),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editPlayer(),
        backgroundColor: const Color(0xFF63D8F5),
        foregroundColor: const Color(0xFF080F18),
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Nuovo profilo'),
      ),
      body: FutureBuilder<List<Player>>(
        future: _playersFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF63D8F5),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Impossibile caricare i profili.',
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(_reload),
                    child: const Text('Riprova'),
                  ),
                ],
              ),
            );
          }

          final players = snapshot.data ?? [];

          if (players.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  'Non ci sono ancora profili salvati.\n'
                      'Crea un profilo per iniziare.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFB5D0E0),
                    fontSize: 16,
                  ),
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
            itemCount: players.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final player = players[index];

              return Card(
                color: const Color(0xFF142235),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: const Color(0xFF24445B),
                    child: Text(
                      player.name.characters.first.toUpperCase(),
                      style: const TextStyle(
                        color: Color(0xFF63D8F5),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  title: Text(
                    player.name,
                    style: const TextStyle(color: Colors.white),
                  ),
                  subtitle: Text(
                    'Creato il ${player.createdAt.day.toString().padLeft(2, '0')}/'
                        '${player.createdAt.month.toString().padLeft(2, '0')}/'
                        '${player.createdAt.year}',
                    style: const TextStyle(color: Color(0xFF8199AD)),
                  ),
                  trailing: PopupMenuButton<String>(
                    iconColor: const Color(0xFF80B8D0),
                    onSelected: (value) {
                      if (value == 'edit') {
                        _editPlayer(player);
                      } else if (value == 'delete') {
                        _deletePlayer(player);
                      }
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text('Rinomina'),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text('Elimina'),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

