
import 'package:flutter/material.dart';

void main() {
  runApp(const MyLifeCounterApp());
}

class MyLifeCounterApp extends StatelessWidget {
  const MyLifeCounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'MyLifeCounter',
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF090F18),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF63D8F5),
          surface: Color(0xFF111D2B),
        ),
      ),
      home: const GameScreen(),
    );
  }
}

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  int playerCount = 4;
  int startingLife = 40;

  late List<int> lives;

  @override
  void initState() {
    super.initState();
    lives = List.filled(playerCount, startingLife);
  }

  void changePlayerCount(int count) {
    setState(() {
      playerCount = count;
      lives = List.generate(count, (index) {
        return index < lives.length ? lives[index] : startingLife;
      });
    });
  }

  void changeLife(int index, int amount) {
    setState(() {
      lives[index] += amount;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool landscape =
                constraints.maxWidth > constraints.maxHeight;

            final int columns = landscape
                ? (playerCount <= 2 ? 2 : 3)
                : (playerCount <= 2 ? 1 : 2);

            final int rows = (playerCount / columns).ceil();

            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'MY LIFE COUNTER',
                        style: TextStyle(
                          color: Color(0xFF63D8F5),
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      Row(
                        children: [
                          IconButton(
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: const Color(0xFF172536),
                                  title: const Text('Giocatori'),
                                  content: DropdownButton<int>(
                                    value: playerCount,
                                    isExpanded: true,
                                    items: List.generate(
                                      5,
                                          (i) => DropdownMenuItem(
                                        value: i + 2,
                                        child: Text('${i + 2} giocatori'),
                                      ),
                                    ),
                                    onChanged: (value) {
                                      if (value != null) {
                                        changePlayerCount(value);
                                        Navigator.pop(context);
                                      }
                                    },
                                  ),
                                ),
                              );
                            },
                            icon: const Icon(Icons.groups),
                          ),
                          IconButton(
                            onPressed: () {
                              setState(() {
                                lives = List.filled(
                                  playerCount,
                                  startingLife,
                                );
                              });
                            },
                            icon: const Icon(Icons.refresh),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                      childAspectRatio: landscape ? 1.15 : 0.9,
                    ),
                    itemCount: playerCount,
                    itemBuilder: (context, index) {
                      return PlayerPanel(
                        playerNumber: index + 1,
                        life: lives[index],
                        onChange: (amount) =>
                            changeLife(index, amount),
                      );
                    },
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class PlayerPanel extends StatelessWidget {
  final int playerNumber;
  final int life;
  final ValueChanged<int> onChange;

  const PlayerPanel({
    super.key,
    required this.playerNumber,
    required this.life,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF142235),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFF31536B),
          width: 1.5,
        ),
      ),
      padding: const EdgeInsets.all(10),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Text(
            'GIOCATORE $playerNumber',
            style: const TextStyle(
              color: Color(0xFF8DAFC4),
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$life',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 76,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: LifeButton(
                  symbol: '−',
                  onTap: () => onChange(-1),
                  onLongPress: () => onChange(-10),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: LifeButton(
                  symbol: '+',
                  onTap: () => onChange(1),
                  onLongPress: () => onChange(10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LifeButton extends StatelessWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const LifeButton({
    super.key,
    required this.symbol,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          color: const Color(0xFF203B52),
          borderRadius: BorderRadius.circular(14),
        ),
        alignment: Alignment.center,
        child: Text(
          symbol,
          style: const TextStyle(
            color: Color(0xFF63D8F5),
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
