import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_apps/data/pokemon_data.dart';
import 'package:flutter_apps/models/pokemon.dart';
import 'package:flutter_apps/pages/detail_page.dart';
import 'package:flutter_apps/pages/pokedex_page.dart';
import 'package:flutter_apps/widgets/pokemon_card.dart';
import 'package:flutter_apps/widgets/pokemon_list.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final List<Pokemon> pokemon = dataPokemon;
  final TextEditingController _searchController = TextEditingController();
  final Set<String> _favoritePokemon = {};

  String _searchQuery = '';
  bool _showFavoriteOnly = false;
  String _selectedType = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleFavorite(String name) {
    setState(() {
      if (_favoritePokemon.contains(name)) {
        _favoritePokemon.remove(name);
      } else {
        _favoritePokemon.add(name);
      }
    });
  }

  Future<void> _openDetail(Pokemon pokemon, bool isFavorite) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          pokemon: pokemon,
          type: pokemon.type,
          isFavorite: isFavorite,
        ),
      ),
    );

    if (result != null) {
      setState(() {
        if (result) {
          _favoritePokemon.add(pokemon.name);
        } else {
          _favoritePokemon.remove(pokemon.name);
        }
      });
    }
  }

  List<Pokemon> get _filteredPokemon {
    final query = _searchQuery.toLowerCase();
    return pokemon.where((item) {
      final matchesSearch = item.name.toLowerCase().contains(query);
      final matchesFavorite =
          !_showFavoriteOnly || _favoritePokemon.contains(item.name);
      final matchesType =
          _selectedType == 'All' ||
          item.type.toLowerCase().contains(_selectedType.toLowerCase());
      return matchesSearch && matchesFavorite && matchesType;
    }).toList();
  }

  Future<void> _surpriseMe(List<Pokemon> candidates) async {
    if (candidates.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Plot twist: tidak ada Pokemon yang cocok!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final randomItem = candidates[Random().nextInt(candidates.length)];
    await _openDetail(randomItem, _favoritePokemon.contains(randomItem.name));
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPokemon;
    final compact = MediaQuery.sizeOf(context).width < 380;

    return Scaffold(
      backgroundColor: const Color(0xFFB82025),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1480),
            child: Container(
              margin: EdgeInsets.all(compact ? 5 : 10),
              decoration: BoxDecoration(
                color: const Color(0xFFE53935),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(color: const Color(0xFF171717), width: 3),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 16,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _PokedexHeader(
                    compact: compact,
                    onOpenPokedex: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PokedexPage()),
                      );
                    },
                    onSurprise: () => _surpriseMe(filtered),
                  ),
                  Container(height: 6, color: const Color(0xFF171717)),
                  Expanded(
                    child: Container(
                      margin: EdgeInsets.all(compact ? 9 : 15),
                      decoration: BoxDecoration(
                        color: const Color(0xFF171717),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF171717),
                          width: 3,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33000000),
                            blurRadius: 7,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        margin: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F5F7),
                          borderRadius: BorderRadius.circular(11),
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: Column(
                          children: [
                            _SearchAndFilters(
                              compact: compact,
                              controller: _searchController,
                              searchQuery: _searchQuery,
                              onSearchChanged: (value) {
                                setState(() => _searchQuery = value);
                              },
                              onClearSearch: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              selectedType: _selectedType,
                              onTypeSelected: (type) {
                                setState(() => _selectedType = type);
                              },
                              filteredCount: filtered.length,
                              showFavoriteOnly: _showFavoriteOnly,
                              onFavoriteFilterChanged: (value) {
                                setState(() => _showFavoriteOnly = value);
                              },
                            ),
                            Expanded(
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  if (filtered.isEmpty) {
                                    return _EmptyDex(
                                      onClear: () {
                                        _searchController.clear();
                                        setState(() {
                                          _searchQuery = '';
                                          _selectedType = 'All';
                                          _showFavoriteOnly = false;
                                        });
                                      },
                                    );
                                  }

                                  if (constraints.maxWidth <= 425) {
                                    return ListView.builder(
                                      padding: const EdgeInsets.fromLTRB(
                                        12,
                                        4,
                                        12,
                                        18,
                                      ),
                                      itemCount: filtered.length,
                                      itemBuilder: (context, index) {
                                        final item = filtered[index];
                                        final isFavorite = _favoritePokemon
                                            .contains(item.name);
                                        return PokemonList(
                                          pokemon: item,
                                          isFavorite: isFavorite,
                                          onTap: () =>
                                              _openDetail(item, isFavorite),
                                          onFavoriteTap: () =>
                                              _toggleFavorite(item.name),
                                          type: item.type,
                                        );
                                      },
                                    );
                                  }

                                  final columns = constraints.maxWidth >= 1200
                                      ? 4
                                      : constraints.maxWidth >= 900
                                      ? 3
                                      : 2;
                                  return GridView.builder(
                                    padding: const EdgeInsets.fromLTRB(
                                      14,
                                      4,
                                      14,
                                      20,
                                    ),
                                    gridDelegate:
                                        SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: columns,
                                          crossAxisSpacing: 14,
                                          mainAxisSpacing: 14,
                                          childAspectRatio: 0.72,
                                        ),
                                    itemCount: filtered.length,
                                    itemBuilder: (context, index) {
                                      final item = filtered[index];
                                      final isFavorite = _favoritePokemon
                                          .contains(item.name);
                                      return PokemonCard(
                                        pokemon: item,
                                        type: item.type,
                                        isFavorite: isFavorite,
                                        onTap: () =>
                                            _openDetail(item, isFavorite),
                                        onFavoriteTap: () =>
                                            _toggleFavorite(item.name),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _PokedexStatusBar(
                    visibleCount: filtered.length,
                    totalCount: pokemon.length,
                    favoriteCount: _favoritePokemon.length,
                    compact: compact,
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

class _PokedexHeader extends StatelessWidget {
  final bool compact;
  final VoidCallback onOpenPokedex;
  final VoidCallback onSurprise;

  const _PokedexHeader({
    required this.compact,
    required this.onOpenPokedex,
    required this.onSurprise,
  });

  @override
  Widget build(BuildContext context) {
    final buttonSize = compact ? 40.0 : 48.0;
    return SizedBox(
      height: compact ? 76 : 94,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 18),
        child: Row(
          children: [
            Container(
              width: compact ? 48 : 62,
              height: compact ? 48 : 62,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFFB9F2FF),
                    Color(0xFF29B6F6),
                    Color(0xFF0288D1),
                  ],
                ),
                border: Border.all(color: const Color(0xFF171717), width: 5),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0xFF8DE4FF),
                    blurRadius: 9,
                    spreadRadius: -4,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Icon(
                Icons.radar_rounded,
                color: Colors.white,
                size: compact ? 22 : 29,
              ),
            ),
            SizedBox(width: compact ? 8 : 13),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PokeDex',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 18 : 23,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.6,
                      shadows: const [
                        Shadow(color: Colors.black26, blurRadius: 4),
                      ],
                    ),
                  ),
                  if (!compact)
                    const Text(
                      'TRAINER FIELD DATABASE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.4,
                      ),
                    ),
                ],
              ),
            ),
            _HardwareButton(
              size: buttonSize,
              color: const Color(0xFFFFC928),
              icon: Icons.auto_awesome,
              tooltip: 'Surprise me',
              onPressed: onSurprise,
            ),
            SizedBox(width: compact ? 6 : 10),
            _HardwareButton(
              size: buttonSize,
              color: const Color(0xFF69C64A),
              icon: Icons.sports_esports_rounded,
              tooltip: 'Open handheld Pokedex',
              onPressed: onOpenPokedex,
            ),
          ],
        ),
      ),
    );
  }
}

class _HardwareButton extends StatelessWidget {
  final double size;
  final Color color;
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const _HardwareButton({
    required this.size,
    required this.color,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: color,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF171717), width: 3),
            ),
            child: Icon(
              icon,
              color: const Color(0xFF20232B),
              size: size * 0.48,
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchAndFilters extends StatelessWidget {
  static const _types = [
    'All',
    'Water',
    'Fire',
    'Grass',
    'Electric',
    'Dragon',
    'Normal',
    'Poison',
    'Fighting',
  ];

  final bool compact;
  final TextEditingController controller;
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onClearSearch;
  final String selectedType;
  final ValueChanged<String> onTypeSelected;
  final int filteredCount;
  final bool showFavoriteOnly;
  final ValueChanged<bool> onFavoriteFilterChanged;

  const _SearchAndFilters({
    required this.compact,
    required this.controller,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.onClearSearch,
    required this.selectedType,
    required this.onTypeSelected,
    required this.filteredCount,
    required this.showFavoriteOnly,
    required this.onFavoriteFilterChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        compact ? 10 : 18,
        compact ? 10 : 16,
        compact ? 10 : 18,
        8,
      ),
      child: Column(
        children: [
          TextField(
            controller: controller,
            onChanged: onSearchChanged,
            decoration: InputDecoration(
              hintText: 'Search Pokemon',
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: searchQuery.isEmpty
                  ? null
                  : IconButton(
                      tooltip: 'Clear search',
                      onPressed: onClearSearch,
                      icon: const Icon(Icons.close_rounded),
                    ),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: const BorderSide(color: Color(0xFFD9DEE8)),
              ),
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          SizedBox(
            height: compact ? 36 : 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: _types.map((type) {
                final selected = selectedType == type;
                return Padding(
                  padding: const EdgeInsets.only(right: 7),
                  child: ChoiceChip(
                    selected: selected,
                    label: Text(type),
                    showCheckmark: false,
                    selectedColor: const Color(0xFF91C94D),
                    backgroundColor: Colors.white,
                    side: BorderSide(
                      color: selected
                          ? const Color(0xFF20232B)
                          : const Color(0xFFD9DEE8),
                      width: selected ? 1.5 : 1,
                    ),
                    labelStyle: TextStyle(
                      color: const Color(0xFF20232B),
                      fontWeight: FontWeight.w800,
                      fontSize: compact ? 11 : 12,
                    ),
                    onSelected: (_) => onTypeSelected(type),
                  ),
                );
              }).toList(),
            ),
          ),
          SizedBox(height: compact ? 2 : 6),
          LayoutBuilder(
            builder: (context, constraints) {
              final compactFilters = constraints.maxWidth < 340;
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      '${filteredCount.toString().padLeft(2, '0')} ENTRIES',
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF596477),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.7,
                        fontSize: 11,
                      ),
                    ),
                  ),
                  if (compactFilters)
                    IconButton(
                      tooltip: showFavoriteOnly
                          ? 'Show all Pokemon'
                          : 'Show favorites only',
                      visualDensity: VisualDensity.compact,
                      onPressed: () =>
                          onFavoriteFilterChanged(!showFavoriteOnly),
                      icon: Icon(
                        showFavoriteOnly
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: showFavoriteOnly
                            ? const Color(0xFFE53935)
                            : const Color(0xFF596477),
                      ),
                    )
                  else
                    FilterChip(
                      selected: showFavoriteOnly,
                      avatar: Icon(
                        showFavoriteOnly
                            ? Icons.favorite
                            : Icons.favorite_border,
                        size: 17,
                        color: showFavoriteOnly
                            ? Colors.white
                            : const Color(0xFF596477),
                      ),
                      label: const Text('Favorites'),
                      labelStyle: TextStyle(
                        color: showFavoriteOnly
                            ? Colors.white
                            : const Color(0xFF596477),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                      selectedColor: const Color(0xFFE53935),
                      backgroundColor: Colors.white,
                      side: BorderSide.none,
                      showCheckmark: false,
                      onSelected: onFavoriteFilterChanged,
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _PokedexStatusBar extends StatelessWidget {
  final int visibleCount;
  final int totalCount;
  final int favoriteCount;
  final bool compact;

  const _PokedexStatusBar({
    required this.visibleCount,
    required this.totalCount,
    required this.favoriteCount,
    required this.compact,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: compact ? 62 : 76,
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 22, vertical: 9),
      decoration: const BoxDecoration(
        color: Color(0xFF737789),
        border: Border(top: BorderSide(color: Color(0xFF171717), width: 3)),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(22)),
      ),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 12 : 18),
        decoration: BoxDecoration(
          color: const Color(0xFF91C94D),
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: const Color(0xFF171717), width: 3),
          boxShadow: const [
            BoxShadow(
              color: Color(0xFFB9E27A),
              blurRadius: 5,
              spreadRadius: -3,
              offset: Offset(0, -3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(
              Icons.memory_rounded,
              size: compact ? 18 : 22,
              color: const Color(0xFF20232B),
            ),
            SizedBox(width: compact ? 7 : 10),
            Expanded(
              child: Text(
                '$visibleCount / $totalCount SPECIES DISPLAYED',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: const Color(0xFF20232B),
                  fontSize: compact ? 10 : 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: compact ? 0.2 : 0.8,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.favorite_rounded,
              size: 16,
              color: favoriteCount > 0
                  ? const Color(0xFFE53935)
                  : const Color(0xFF596477),
            ),
            const SizedBox(width: 4),
            Text(
              '$favoriteCount',
              style: const TextStyle(
                color: Color(0xFF20232B),
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyDex extends StatelessWidget {
  final VoidCallback onClear;

  const _EmptyDex({required this.onClear});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.travel_explore_rounded,
              size: 54,
              color: Color(0xFF8993A5),
            ),
            const SizedBox(height: 10),
            const Text(
              'No signal found',
              style: TextStyle(
                color: Color(0xFF20283A),
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Try another name or type filter.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xFF69758A)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: onClear,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Reset filters'),
            ),
          ],
        ),
      ),
    );
  }
}
