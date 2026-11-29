import 'package:flutter/material.dart';
import 'package:flutter_apps/data/pokemon_data.dart';
import 'package:flutter_apps/models/pokemon.dart';

class PokedexPage extends StatefulWidget {
  const PokedexPage({super.key});

  @override
  State<PokedexPage> createState() => _PokedexPageState();
}

class _PokedexPageState extends State<PokedexPage> {
  int _selectedIndex = 0;
  bool _isScanner = false;

  Pokemon get _selectedPokemon => dataPokemon[_selectedIndex];

  void _move(int direction) {
    setState(() {
      _selectedIndex = (_selectedIndex + direction).clamp(
        0,
        dataPokemon.length - 1,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final pokemon = _selectedPokemon;
    final size = MediaQuery.sizeOf(context);
    final compact = size.height < 560 || size.width < 380;
    final headerHeight = compact ? 88.0 : 112.0;
    final controlsHeight = compact ? 104.0 : 128.0;

    return Scaffold(
      backgroundColor: const Color(0xFFDB3434),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1100),
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFD94343),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFF171717), width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x4D000000),
                    blurRadius: 12,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    height: headerHeight,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 14,
                          top: 10,
                          child: GestureDetector(
                            onTap: () => Navigator.pop(context),
                            child: Container(
                              width: compact ? 62 : 78,
                              height: compact ? 62 : 78,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: const Color(0xFF29B6F6),
                                border: Border.all(
                                  color: const Color(0xFF171717),
                                  width: 8,
                                ),
                              ),
                              child: const Icon(
                                Icons.arrow_back,
                                color: Colors.white,
                                size: 26,
                              ),
                            ),
                          ),
                        ),
                        Positioned(
                          left: 108,
                          top: 37,
                          right: 115,
                          child: Container(
                            height: compact ? 9 : 12,
                            decoration: BoxDecoration(
                              color: const Color(0xFF171717),
                              borderRadius: BorderRadius.circular(20),
                            ),
                          ),
                        ),
                        Positioned(
                          right: 18,
                          top: 20,
                          child: Container(
                            width: compact ? 58 : 72,
                            height: compact ? 58 : 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFF171717),
                                width: 5,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Container(
                                  height: 6,
                                  width: double.infinity,
                                  color: const Color(0xFF171717),
                                ),
                                Container(
                                  width: compact ? 20 : 25,
                                  height: compact ? 20 : 25,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    border: Border.all(
                                      color: const Color(0xFF171717),
                                      width: 4,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.fromLTRB(14, 0, 14, 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF171717),
                          width: 4,
                        ),
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: _isScanner
                              ? const Color(0xFFB7F0D5)
                              : const Color(0xFFF4F4F4),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final content = Column(
                              children: [
                                Expanded(
                                  flex: 7,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Hero(
                                        tag: 'pokedex-${pokemon.name}',
                                        child: ClipRRect(
                                          borderRadius: BorderRadius.circular(
                                            3,
                                          ),
                                          child: Image.asset(
                                            pokemon.image,
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                      if (_isScanner)
                                        Positioned(
                                          left: 12,
                                          bottom: 12,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 7,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xE0161717),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              'HP ${pokemon.stats['HP']}  ATK ${pokemon.stats['Attack']}',
                                              style: const TextStyle(
                                                color: Color(0xFF69F0AE),
                                                fontFamily: 'monospace',
                                                fontWeight: FontWeight.w900,
                                              ),
                                            ),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: constraints.maxHeight * 0.18,
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF171717),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${pokemon.name.toUpperCase()}  •  ${pokemon.type}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w900,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                              ],
                            );

                            return ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: content,
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                  Container(
                    height: controlsHeight,
                    decoration: const BoxDecoration(
                      color: Color(0xFF7C7F93),
                      border: Border(
                        top: BorderSide(color: Color(0xFF171717), width: 3),
                      ),
                      borderRadius: BorderRadius.vertical(
                        bottom: Radius.circular(22),
                      ),
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 12 : 20,
                        vertical: compact ? 8 : 12,
                      ),
                      child: Row(
                        children: [
                          _DPad(
                            size: compact ? 72 : 96,
                            onLeft: () => _move(-1),
                            onRight: () => _move(1),
                          ),
                          SizedBox(width: compact ? 8 : 14),
                          Expanded(
                            child: Container(
                              height: 62,
                              decoration: BoxDecoration(
                                color: const Color(0xFF91C94D),
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: const Color(0xFF171717),
                                  width: 4,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  '${_selectedIndex + 1} / ${dataPokemon.length}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                    color: Color(0xFF171717),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: compact ? 8 : 14),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _CircleAction(
                                color: const Color(0xFFEF5350),
                                icon: Icons.close,
                                size: compact ? 36 : 44,
                                onTap: () => Navigator.pop(context),
                              ),
                              SizedBox(height: compact ? 4 : 8),
                              _CircleAction(
                                color: const Color(0xFF69C64A),
                                icon: Icons.check,
                                size: compact ? 36 : 44,
                                onTap: () =>
                                    setState(() => _isScanner = !_isScanner),
                              ),
                            ],
                          ),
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
    );
  }
}

class _DPad extends StatelessWidget {
  final double size;
  final VoidCallback onLeft;
  final VoidCallback onRight;

  const _DPad({
    required this.size,
    required this.onLeft,
    required this.onRight,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: const Color(0xFF2E3141),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF171717), width: 4),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: onLeft,
                  child: Center(
                    child: Icon(
                      Icons.arrow_back,
                      color: Colors.black54,
                      size: size * 0.28,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: GestureDetector(
                  onTap: onRight,
                  child: Center(
                    child: Icon(
                      Icons.arrow_forward,
                      color: Colors.black54,
                      size: size * 0.28,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(
                Icons.keyboard_arrow_up,
                color: Colors.black54,
                size: size * 0.28,
              ),
              Icon(
                Icons.keyboard_arrow_down,
                color: Colors.black54,
                size: size * 0.28,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CircleAction extends StatelessWidget {
  final Color color;
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  const _CircleAction({
    required this.color,
    required this.icon,
    this.size = 44,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          border: Border.all(color: const Color(0xFF171717), width: 4),
        ),
        child: Icon(icon, color: const Color(0xFF171717), size: 25),
      ),
    );
  }
}
