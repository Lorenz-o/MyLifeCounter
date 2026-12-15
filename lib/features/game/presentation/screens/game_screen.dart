import 'package:material_ui/material_ui.dart';
import '../../domain/game.dart';
import '../../domain/game_format.dart';
import '../../domain/game_player.dart';
import '../controllers/game_session_controller.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text('MyLifeCounter'),
      ),
    );
  }
}