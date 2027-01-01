
import 'package:material_ui/material_ui.dart';
import '../../../../generated/l10n/app_localizations.dart';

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

  AppLocalizations get strings => AppLocalizations.of(context)!;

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
        var showNameError = false;
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) => AlertDialog(
            title: Text(
              player == null
                  ? strings.newPlayerProfile
                  : strings.editPlayerProfile,
            ),
            content: TextField(
              controller: nameController,
              autofocus: true,
              maxLength: 30,
              textCapitalization: TextCapitalization.words,
              decoration: InputDecoration(
                labelText: strings.playerName,
                errorText: showNameError ? strings.playerNameRequired : null,
              ),
              onChanged: (value) {
                if (showNameError && value.trim().isNotEmpty) {
                  setDialogState(() => showNameError = false);
                }
              },
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  Navigator.pop(dialogContext, value.trim());
                } else {
                  setDialogState(() => showNameError = true);
                }
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () {
                  final value = nameController.text.trim();
                  if (value.isNotEmpty) {
                    Navigator.pop(dialogContext, value);
                  } else {
                    setDialogState(() => showNameError = true);
                  }
                },
                child: Text(strings.save),
              ),
            ],
          ),
        );
      },
    );

    // showDialog completes as soon as pop starts; the reverse transition can\n    // still have EditableText listeners attached for a short time.\n    await Future<void>.delayed(const Duration(milliseconds: 300));\n    nameController.dispose();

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
      _showError(
        strings.saveProfileError(
          error is DuplicatePlayerNameException
              ? strings.duplicateProfileNameError
              : strings.unexpectedError,
        ),
      );
    }
  }

  Future<void> _deletePlayer(Player player) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.deleteProfileQuestion),
          content: Text(
            strings.deleteProfileConfirmation(player.name),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(strings.delete),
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
      _showError(strings.deleteProfileError(strings.unexpectedError));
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
        title: Text(strings.playerProfiles.toUpperCase()),
        backgroundColor: const Color(0xFF080F18),
        foregroundColor: const Color(0xFF63D8F5),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _editPlayer(),
        backgroundColor: const Color(0xFF63D8F5),
        foregroundColor: const Color(0xFF080F18),
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(strings.newPlayerProfile),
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
                  Text(
                    strings.loadProfilesError,
                    style: TextStyle(color: Colors.white),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => setState(_reload),
                    child: Text(strings.retry),
                  ),
                ],
              ),
            );
          }

          final players = snapshot.data ?? [];

          if (players.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Text(
                  '${strings.noSavedProfiles}\n${strings.createProfileToStart}',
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
            separatorBuilder: (_, _) => const SizedBox(height: 8),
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
                    '${strings.createdOn} ${MaterialLocalizations.of(context).formatMediumDate(player.createdAt)}',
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
                    itemBuilder: (_) => [
                      PopupMenuItem(
                        value: 'edit',
                        child: Text(strings.rename),
                      ),
                      PopupMenuItem(
                        value: 'delete',
                        child: Text(strings.delete),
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

